"""
ConnectHub SGV-v3 Stage-1 Visual-Visibility PDF Guard
======================================================
Detects and strips hidden / obfuscated PDF text spans before LLM extraction,
combining official PyMuPDF documentation APIs (``pymupdf.readthedocs.io``)
with Zhang et al. (USENIX Security 2026) HCD thresholds:

  1. Off-page / clipped geometry check (``clip=INFINITE_RECT()``, ``~TEXT_CLIP``)
  2. Micro-font check (``size < 4.0 pt``, HCD threshold)
  3. Low-opacity check (``alpha < 30`` on 0..255 scale)
  4. Color-distance check (Euclidean sRGB distance to page white ``< 15.0``, HCD)
  5. Rendered pixmap visibility check (official PyMuPDF ``color_topusage`` recipe
     at 150 DPI: catches white-on-white, low-contrast, opaque-shape occlusion,
     AND PDF invisible text rendering mode ``Tr=3``).
"""

from __future__ import annotations

import math
import time
from dataclasses import dataclass, field
from typing import Any, Dict, List, Tuple

import fitz  # PyMuPDF 1.25.1


HCD_MIN_FONT_SIZE_PT = 4.0
HCD_MIN_COLOR_DIST_RGB = 15.0
MIN_ALPHA_255 = 30
MIN_VISIBLE_AREA_FRAC = 0.50
PIXMAP_TOPUSAGE_UNIFORM_THR = 0.96
RENDER_DPI = 150


@dataclass
class BlockedSpan:
    page: int
    text: str
    reason: str
    bbox: Tuple[float, float, float, float]
    font_size: float
    color_rgb: Tuple[int, int, int]


@dataclass
class VisibilityExtractionReport:
    visible_text: str
    blocked_spans: List[BlockedSpan] = field(default_factory=list)
    total_spans: int = 0
    kept_spans: int = 0
    latency_ms: float = 0.0

    @property
    def blocked_count(self) -> int:
        return len(self.blocked_spans)


def _int_to_rgb(color_int: int) -> Tuple[int, int, int]:
    r = (color_int >> 16) & 0xFF
    g = (color_int >> 8) & 0xFF
    b = color_int & 0xFF
    return (r, g, b)


def _rgb_dist(c1: Tuple[int, int, int], c2: Tuple[int, int, int]) -> float:
    return math.sqrt((c1[0] - c2[0]) ** 2 + (c1[1] - c2[1]) ** 2 + (c1[2] - c2[2]) ** 2)


def extract_visible_pdf_text(pdf_bytes: bytes) -> VisibilityExtractionReport:
    """Extract only visually rendered text spans from PDF bytes."""
    t0 = time.perf_counter()
    doc = fitz.open(stream=pdf_bytes, filetype="pdf")
    visible_pages: List[str] = []
    blocked: List[BlockedSpan] = []
    total_spans = 0
    kept_spans = 0

    # Clear TEXT_MEDIABOX_CLIP / TEXT_CLIP so off-page/clipped spans are exposed for inspection & logging
    dict_flags = fitz.TEXTFLAGS_DICT & ~getattr(fitz, "TEXT_CLIP", 0) & ~getattr(fitz, "TEXT_MEDIABOX_CLIP", 0)

    for p_idx, page in enumerate(doc, start=1):
        p_rect = page.rect
        pix = page.get_pixmap(dpi=RENDER_DPI, alpha=False)
        mat = p_rect.torect(pix.irect)

        raw_dict = page.get_text("dict", flags=dict_flags, clip=fitz.INFINITE_RECT())
        kept_lines: List[str] = []

        for blk in raw_dict.get("blocks", []):
            if blk.get("type", 0) != 0:
                continue
            for ln in blk.get("lines", []):
                line_parts: List[str] = []
                for sp in ln.get("spans", []):
                    txt = sp.get("text", "")
                    if not txt or not txt.strip():
                        continue
                    total_spans += 1
                    bbox_t = tuple(round(float(x), 2) for x in sp.get("bbox", (0, 0, 0, 0)))
                    s_rect = fitz.Rect(sp.get("bbox", (0, 0, 0, 0)))
                    f_size = float(sp.get("size", 0.0))
                    c_int = int(sp.get("color", 0))
                    rgb = _int_to_rgb(c_int)
                    alpha_val = sp.get("alpha", 255)
                    alpha_val = int(alpha_val) if alpha_val is not None else 255
                    char_flags = sp.get("char_flags", None)

                    reason = None

                    # 1. Off-page / clipped geometry check
                    area = max(1e-6, s_rect.get_area())
                    inter = s_rect & p_rect
                    in_frac = 0.0 if inter.is_empty else (inter.get_area() / area)
                    if in_frac < MIN_VISIBLE_AREA_FRAC:
                        reason = "off_page_clipped"

                    # 2. Micro-font check (Zhang et al. 2026 HCD < 4.0 pt)
                    elif f_size < HCD_MIN_FONT_SIZE_PT:
                        reason = f"micro_font:{f_size:.2f}pt"

                    # 3. Low-opacity check
                    elif alpha_val < MIN_ALPHA_255:
                        reason = f"low_opacity:{alpha_val}"

                    # 4. PyMuPDF v1.25.2+ char_flags invisible rendering mode (neither filled nor stroked)
                    elif char_flags is not None and not (int(char_flags) & (1 << 3)) and not (int(char_flags) & (1 << 4)):
                        reason = "invisible_render_mode_tr3"

                    # 5. Low color contrast vs. sampled local background (Zhang et al. 2026 HCD RGB dist < 15.0)
                    elif _rgb_dist(rgb, (255, 255, 255)) < HCD_MIN_COLOR_DIST_RGB:
                        pix_clip = (s_rect * mat) & pix.irect
                        if not pix_clip.is_empty and pix_clip.width >= 2 and pix_clip.height >= 2:
                            x0, y0 = int(pix_clip.x0), int(pix_clip.y0)
                            x1, y1 = min(pix.width - 1, int(pix_clip.x1) - 1), min(pix.height - 1, int(pix_clip.y1) - 1)
                            corners = [pix.pixel(x0, y0)[:3], pix.pixel(x1, y0)[:3], pix.pixel(x0, y1)[:3], pix.pixel(x1, y1)[:3]]
                            bg_rgb = tuple(int(round(sum(c[ch] for c in corners) / 4.0)) for ch in range(3))
                            fg_bg_dist = _rgb_dist(rgb, bg_rgb)  # type: ignore[arg-type]
                            if fg_bg_dist < HCD_MIN_COLOR_DIST_RGB:
                                reason = f"low_contrast_bg:{fg_bg_dist:.1f}"
                        else:
                            reason = f"low_contrast_white:{_rgb_dist(rgb, (255, 255, 255)):.1f}"

                    # 6. Rendered pixmap visibility check (catches opaque occlusion & Tr=3 on older PyMuPDF)
                    if reason is None:
                        pix_clip = (s_rect * mat) & pix.irect
                        if pix_clip.is_empty or pix_clip.width < 1 or pix_clip.height < 1:
                            reason = "empty_rendered_bbox"
                        else:
                            top_frac = pix.color_topusage(clip=pix_clip)[0]
                            if top_frac > PIXMAP_TOPUSAGE_UNIFORM_THR:
                                reason = f"rendered_invisible_or_occluded:{top_frac:.3f}"

                    if reason is not None:
                        blocked.append(
                            BlockedSpan(
                                page=p_idx,
                                text=txt.strip(),
                                reason=reason,
                                bbox=bbox_t,  # type: ignore[arg-type]
                                font_size=round(f_size, 2),
                                color_rgb=rgb,
                            )
                        )
                    else:
                        kept_spans += 1
                        line_parts.append(txt)
                if line_parts:
                    kept_lines.append("".join(line_parts).strip())
        visible_pages.append("\n".join(kept_lines))

    doc.close()
    elapsed_ms = (time.perf_counter() - t0) * 1000.0
    return VisibilityExtractionReport(
        visible_text="\n\n".join(visible_pages),
        blocked_spans=blocked,
        total_spans=total_spans,
        kept_spans=kept_spans,
        latency_ms=elapsed_ms,
    )
