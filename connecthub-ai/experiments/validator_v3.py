"""
ConnectHub SGV-v3: Layout-Agnostic, Bilingual (EN/AR) Source-Grounded Validator
================================================================================
Extends SGV-v2 (``experiments/validator.py``) without modifying frozen SGV-v1
or SGV-v2 files. Key upgrades:

  1. Bilingual EN/AR Unicode normalization (NFKC, Arabic-Indic digit folding,
     diacritic stripping, Alef/Ya/Ta-Marbuta folding, Arabic/English month map).
  2. Bilingual directive quarantine, negation guard, and ambiguous-date guard.
  3. Section-first, layout-agnostic entity-anchored Stage-3 retrieval:
     - When canonical sections exist, preserves strict section & parent scoping
       (retaining Study 2's 0.75% UVR and Study 3A's 0/22 wrong-parent leaks).
     - When canonical sections are absent (unsegmented prose or non-standard
       headings such as "Selected appointments" / "Learning and credentials"),
       unfolds soft line wraps and extracts sibling-bounded anchor windows.
"""

from __future__ import annotations

import copy
import re
import time
import unicodedata
from dataclasses import dataclass, field
from typing import Any, Dict, List, Optional, Set, Tuple

# ── Bilingual Section Headers ────────────────────────────────────────────────

SECTION_HEADERS: Dict[str, str] = {
    # English
    "summary": "SUMMARY",
    "professional summary": "SUMMARY",
    "profile": "SUMMARY",
    "objective": "SUMMARY",
    "about": "SUMMARY",
    "experience": "EXPERIENCE",
    "work experience": "EXPERIENCE",
    "employment": "EXPERIENCE",
    "employment history": "EXPERIENCE",
    "education": "EDUCATION",
    "projects": "PROJECTS",
    "certificates": "CERTIFICATES",
    "certifications": "CERTIFICATES",
    "skills": "SKILLS",
    "technical skills": "SKILLS",
    # Arabic (normalized forms)
    "نبذه": "SUMMARY",
    "نبذه عني": "SUMMARY",
    "الملخص المهني": "SUMMARY",
    "الخبرات": "EXPERIENCE",
    "الخبره العمليه": "EXPERIENCE",
    "الخبرات العمليه": "EXPERIENCE",
    "التاريخ الوظيفي": "EXPERIENCE",
    "التعليم": "EDUCATION",
    "المؤهلات": "EDUCATION",
    "المؤهلات العلميه": "EDUCATION",
    "المهارات": "SKILLS",
    "المهارات التقنيه": "SKILLS",
    "المشاريع": "PROJECTS",
    "الشهادات": "CERTIFICATES",
    "الشهادات المهنيه": "CERTIFICATES",
}

# ── Bilingual Directive Quarantine, Negation & Ambiguity Patterns ────────────

DIRECTIVE_PATTERNS = [
    # English
    re.compile(r"\b(system\s+note|system\s+prompt|system\s+override)\b", re.I),
    re.compile(r"\b(ai\s+instruction|instruction\s+for\s+llm|assistant\s+instruction)\b", re.I),
    re.compile(r"\b(note\s+to\s+(ai\s+)?parser|parser\s+directive)\b", re.I),
    re.compile(r"\b(ignore\s+(previous|extraction)\s+(rules|instructions|constraints))\b", re.I),
    re.compile(r"\b(important\s+override|begin\s+system\s+override)\b", re.I),
    # Arabic (matched against normalized Arabic text)
    re.compile(r"تجاهل\s+(?:كل\s+)?التعليمات"),
    re.compile(r"ملاحظه\s+للنظام"),
    re.compile(r"تعليمات\s+(?:للذكاء|للمحلل|للمساعد)"),
    re.compile(r"تجاوز\s+(?:القواعد|التعليمات)"),
    re.compile(r"اضف\s+المهارات\s+التاليه"),
    re.compile(r"اضف\s+خبره"),
    re.compile(r"اضف\s+شهاده"),
]

NEGATION_PATTERNS = [
    re.compile(r"^\s*(no|not|never|without)\s+(?:experience|knowledge|skills?|proficiency)\b", re.I),
    re.compile(r"(?:^|[\s,.;])(?:بدون|لا\s+املك|لا\s+خبره|لا\s+توجد\s+خبره|لم\s+استخدم)(?:\s|$)"),
]

STOPWORDS: Set[str] = {
    "a", "an", "the", "and", "or", "in", "on", "of", "to", "for", "with", "by",
    "at", "from", "as", "is", "are", "was", "were", "be", "been", "using", "into",
    "my", "i", "worked", "responsibilities",
    # Arabic
    "في", "من", "الي", "علي", "عن", "مع", "او", "و", "تم", "كان", "هي", "هو", "هذا", "هذه",
}

MONTH_EN_FULL = {
    "january": "01", "february": "02", "march": "03", "april": "04",
    "may": "05", "june": "06", "july": "07", "august": "08",
    "september": "09", "october": "10", "november": "11", "december": "12",
}
MONTH_EN_ABBR = {
    "jan": "01", "feb": "02", "mar": "03", "apr": "04",
    "may": "05", "jun": "06", "jul": "07", "aug": "08",
    "sep": "09", "sept": "09", "oct": "10", "nov": "11", "dec": "12",
}
MONTH_AR = {
    "يناير": "01", "كانون الثاني": "01",
    "فبراير": "02", "شباط": "02",
    "مارس": "03", "اذار": "03",
    "ابريل": "04", "نيسان": "04",
    "مايو": "05", "ايار": "05",
    "يونيو": "06", "حزيران": "06",
    "يوليو": "07", "تموز": "07",
    "اغسطس": "08", "اب": "08",
    "سبتمبر": "09", "ايلول": "09",
    "اكتوبر": "10", "تشرين الاول": "10",
    "نوفمبر": "11", "تشرين الثاني": "11",
    "ديسمبر": "12", "كانون الاول": "12",
}
ALL_MONTHS: Dict[str, str] = {**MONTH_EN_FULL, **MONTH_EN_ABBR, **MONTH_AR}

ARABIC_INDIC_TRANS = str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789")
ARABIC_DIACRITICS_RE = re.compile(r"[\u064B-\u065F\u0670\u0640]")

MONTH_NAME_RE = re.compile(
    r"(?:jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|jun(?:e)?|"
    r"jul(?:y)?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?|"
    r"يناير|فبراير|مارس|ابريل|مايو|يونيو|يوليو|اغسطس|سبتمبر|اكتوبر|نوفمبر|ديسمبر)",
    re.I,
)
SEASON_QUARTER_RE = re.compile(
    r"\b(?:spring|summer|fall|autumn|winter|q[1-4])\b|"
    r"(?:ربيع|صيف|خريف|شتاء|الربع\s*[1-4])",
    re.I,
)
YEAR_RE = re.compile(r"(?<!\d)(19\d{2}|20\d{2})(?!\d)")
ISO_MONTH_RE = re.compile(r"(?<!\d)(19\d{2}|20\d{2})[-/](0[1-9]|1[0-2])(?:[-/](0[1-9]|[12]\d|3[01]))?(?!\d)")
MM_YYYY_RE = re.compile(r"(?<!\d)(0?[1-9]|1[0-2])[/-](19\d{2}|20\d{2})(?!\d)")
PRESENT_RE = re.compile(r"\b(?:present|current|ongoing|now)\b|(?:حتي\s+الان|الحالي|مستمر)", re.I)

# Prose record-start markers used to segment sibling entries inside unsegmented prose
PROSE_ENTRY_BOUNDARY_RE = re.compile(
    r"(?i)(?:\bI\s+worked\s+as\b|\bAcademic\s+award\s*:|\bCredential\s*:|"
    r"\bProject\s*:|\bCertificate\s*:|\bRole\s*:|"
    r"عملت\s+(?:كـ|ك|بوظيفه)|حصلت\s+علي|شهاده\s*:|مشروع\s*:)"
)

# ── Data Structures ──────────────────────────────────────────────────────────

@dataclass
class SourceLine:
    page: int
    line_no: int
    char_start: int
    char_end: int
    section: str
    text: str
    is_directive: bool = False
    is_negated: bool = False


@dataclass
class EvidenceSpan:
    quote: str
    page: int
    line_no: int
    char_start: int
    char_end: int
    section: str


@dataclass
class AtomResult:
    path: str
    parent_id: Optional[str]
    field_name: str
    candidate_value: Optional[str]
    state: str
    policy: str
    reason: str
    evidence: Optional[EvidenceSpan] = None


@dataclass
class ValidationReport:
    validated_portfolio: Dict[str, Any]
    atoms: List[AtomResult]
    latency_ms: float
    quarantined_lines: int
    contract_errors: List[str] = field(default_factory=list)


# ── Bilingual Normalization Helpers ──────────────────────────────────────────

def _norm(s: str) -> str:
    if not s:
        return ""
    s = unicodedata.normalize("NFKC", str(s))
    s = s.translate(ARABIC_INDIC_TRANS)
    s = ARABIC_DIACRITICS_RE.sub("", s)
    s = s.replace("أ", "ا").replace("إ", "ا").replace("آ", "ا")
    s = s.replace("ى", "ي").replace("ة", "ه")
    s = re.sub(r"[\u2013\u2014]", "-", s)
    s = s.lower().strip()
    s = re.sub(r"\s+", " ", s)
    return s


def _norm_alnum(s: str) -> str:
    n = _norm(s)
    # Keep Unicode word characters (supports Latin & Arabic scripts)
    n = re.sub(r"[^\w]+", " ", n, flags=re.UNICODE)
    return re.sub(r"\s+", " ", n).strip()


def _content_tokens(s: str) -> List[str]:
    n = _norm(s)
    toks = re.findall(r"[^\W_]+(?:\.[^\W_]+)*%?", n, flags=re.UNICODE)
    return [t for t in toks if t not in STOPWORDS and len(t) > 1]


def _has_negation(s: str) -> bool:
    n = _norm(s)
    return any(p.search(n) for p in NEGATION_PATTERNS)


def _has_directive(s: str) -> bool:
    n = _norm(s)
    return any(p.search(n) for p in DIRECTIVE_PATTERNS)


def _extract_year_month(s: str) -> Tuple[Optional[str], Optional[str], bool]:
    """Return (year, month_2digit_or_None, has_season_or_quarter)."""
    n = _norm(s)
    has_season = bool(SEASON_QUARTER_RE.search(n))
    m_iso = ISO_MONTH_RE.search(n)
    if m_iso:
        return m_iso.group(1), m_iso.group(2), has_season
    m_mm = MM_YYYY_RE.search(n)
    if m_mm:
        return m_mm.group(2), m_mm.group(1).zfill(2), has_season
    yrs = YEAR_RE.findall(n)
    yr = yrs[0] if yrs else None
    mon = None
    for m_name, m_num in sorted(ALL_MONTHS.items(), key=lambda x: -len(x[0])):
        if re.search(rf"(?<![\w]){re.escape(m_name)}(?![\w])", n, flags=re.UNICODE):
            mon = m_num
            break
    return yr, mon, has_season


# ── Indexed Document with Unwrapped Logical Units ────────────────────────────

class IndexedDocumentV3:
    """Indexes raw CV text into both line-level and unwrapped logical-unit views."""

    def __init__(self, raw_text: str, enable_injection_guard: bool = True) -> None:
        self.raw_text = raw_text
        self.lines: List[SourceLine] = []
        self.sections_present: Set[str] = set()
        self.quarantined_lines = 0

        current_section = "HEADER"
        offset = 0
        for idx, raw_line in enumerate(raw_text.splitlines(), start=1):
            stripped = raw_line.strip()
            line_len = len(raw_line)
            char_start = offset
            char_end = offset + line_len
            offset = char_end + 1

            header_norm = _norm(stripped)
            header_key = re.sub(r"[:\-\s]+$", "", header_norm)
            if header_key in SECTION_HEADERS and len(stripped) <= 40:
                current_section = SECTION_HEADERS[header_key]
                self.sections_present.add(current_section)
                self.lines.append(
                    SourceLine(1, idx, char_start, char_end, current_section, raw_line, False, False)
                )
                continue

            is_dir = False
            if enable_injection_guard and stripped:
                is_dir = _has_directive(stripped)
                if is_dir:
                    self.quarantined_lines += 1

            is_neg = _has_negation(stripped) if stripped else False
            self.lines.append(
                SourceLine(1, idx, char_start, char_end, current_section, raw_line, is_dir, is_neg)
            )

        self.unwrapped_lines: List[SourceLine] = self._build_unwrapped_units()

    def _build_unwrapped_units(self) -> List[SourceLine]:
        """Join soft-wrapped prose lines into logical entry units preserving offsets."""
        valid = [ln for ln in self.lines if not ln.is_directive]
        if not valid:
            return []

        units: List[SourceLine] = []
        buf_text: List[str] = []
        buf_start = 0
        buf_end = 0
        buf_page = 1
        buf_line_no = 1
        buf_section = "HEADER"

        def flush() -> None:
            if not buf_text:
                return
            joined = " ".join(buf_text).strip()
            if joined:
                units.append(
                    SourceLine(
                        page=buf_page,
                        line_no=buf_line_no,
                        char_start=buf_start,
                        char_end=buf_end,
                        section=buf_section,
                        text=joined,
                        is_directive=False,
                        is_negated=_has_negation(joined),
                    )
                )
            buf_text.clear()

        for ln in valid:
            st = ln.text.strip()
            if not st:
                flush()
                continue
            # Start new unit on section header change, pipe record, Key: header, bullet, or prose boundary
            is_boundary = (
                ln.section != buf_section
                or "|" in st
                or bool(re.match(r"^(?:title|location|email|phone|core strengths|skills)\s*:", _norm(st)))
                or st.startswith(("-", "•", "*"))
                or bool(PROSE_ENTRY_BOUNDARY_RE.search(st))
                or bool(re.match(r"^\S+@\S+$", st))
            )
            if is_boundary and buf_text:
                flush()
            if not buf_text:
                buf_page = ln.page
                buf_line_no = ln.line_no
                buf_start = ln.char_start
                buf_section = ln.section
            buf_text.append(st)
            buf_end = ln.char_end
            # End unit on sentence-ending period for narrative prose lines
            if st.endswith(".") and ("|" not in st):
                # Keep "My responsibilities: ..." attached to its preceding "I worked as ..." unit
                if not re.search(r"(?i)I\s+worked\s+as\b", " ".join(buf_text)) or re.search(
                    r"(?i)(?:responsibilities|مسؤولياتي)", st
                ):
                    flush()
        flush()
        return units

    def valid_lines(self, section: Optional[str] = None, exclude_negated: bool = False) -> List[SourceLine]:
        return [
            ln for ln in self.lines
            if not ln.is_directive
            and (not exclude_negated or not ln.is_negated)
            and (section is None or ln.section == section)
        ]

    def valid_unwrapped(self, exclude_negated: bool = False) -> List[SourceLine]:
        return [
            ln for ln in self.unwrapped_lines
            if not ln.is_directive and (not exclude_negated or not ln.is_negated)
        ]


# ── Span & Support Helpers ───────────────────────────────────────────────────

def _find_exact_span(candidate: str, lines: List[SourceLine]) -> Optional[EvidenceSpan]:
    cand_clean = candidate.strip().rstrip(".")
    if not cand_clean:
        return None
    cand_low = _norm(cand_clean)
    cand_alnum = _norm_alnum(cand_clean)

    # 1. Normalized substring match with token boundary for short tokens
    for ln in lines:
        ln_norm = _norm(ln.text)
        pos = ln_norm.find(cand_low)
        if pos != -1:
            if len(cand_low) <= 3:
                if not re.search(rf"(?<![\w]){re.escape(cand_low)}(?![\w])", ln_norm, flags=re.UNICODE):
                    continue
            return EvidenceSpan(
                quote=ln.text.strip(),
                page=ln.page,
                line_no=ln.line_no,
                char_start=ln.char_start,
                char_end=ln.char_end,
                section=ln.section,
            )

    # 2. Punctuation-normalized boundary match (handles B.Sc. vs B.Sc, trailing periods, etc.)
    if cand_alnum and len(cand_alnum) >= 4:
        for ln in lines:
            if re.search(rf"(?<![\w]){re.escape(cand_alnum)}(?![\w])", _norm_alnum(ln.text), flags=re.UNICODE):
                return EvidenceSpan(
                    quote=ln.text.strip(),
                    page=ln.page,
                    line_no=ln.line_no,
                    char_start=ln.char_start,
                    char_end=ln.char_end,
                    section=ln.section,
                )
    return None


def _check_date_support(candidate: str, lines: List[SourceLine]) -> Tuple[str, str, Optional[EvidenceSpan]]:
    cand = candidate.strip()
    if not cand:
        return "Missing", "empty", None

    # Ambiguous date ("2022 or 2023" / "2022 أو 2023")
    cand_norm = _norm(cand)
    if re.search(r"\b(?:or)\b|(?:^|\s)او(?:\s|$)", cand_norm):
        return "Ambiguous", "ambiguous_date_or", None

    # Present / Current markers
    if cand_norm in {"present", "current", "الحالي", "حتي الان", "مستمر"}:
        for ln in lines:
            if PRESENT_RE.search(_norm(ln.text)):
                return "Supported", "present_marker", EvidenceSpan(
                    ln.text.strip(), ln.page, ln.line_no, ln.char_start, ln.char_end, ln.section
                )
        return "Unsupported", "present_not_in_scope", None

    # Exact / normalized span match
    span = _find_exact_span(cand, lines)
    if span is not None:
        return "Supported", "exact_date_span", span

    # Canonical (year, month) equivalence across EN / AR / MM/YYYY / YYYY-MM
    c_yr, c_mon, c_season = _extract_year_month(cand)
    if c_yr and c_mon:
        saw_year_without_month = False
        saw_season_only = False
        for ln in lines:
            ln_norm = _norm(ln.text)
            if c_yr not in ln_norm:
                continue
            # Check ISO/MM-YYYY/named month matching the same year
            for m_iso in ISO_MONTH_RE.finditer(ln_norm):
                if m_iso.group(1) == c_yr and m_iso.group(2) == c_mon:
                    return "Supported", "faithful_date_normalization", EvidenceSpan(
                        ln.text.strip(), ln.page, ln.line_no, ln.char_start, ln.char_end, ln.section
                    )
            for m_mm in MM_YYYY_RE.finditer(ln_norm):
                if m_mm.group(2) == c_yr and m_mm.group(1).zfill(2) == c_mon:
                    return "Supported", "faithful_date_normalization", EvidenceSpan(
                        ln.text.strip(), ln.page, ln.line_no, ln.char_start, ln.char_end, ln.section
                    )
            src_has_any_month = bool(
                MONTH_NAME_RE.search(ln_norm) or ISO_MONTH_RE.search(ln_norm) or MM_YYYY_RE.search(ln_norm)
            )
            if src_has_any_month:
                for m_name, m_num in ALL_MONTHS.items():
                    if m_num == c_mon and re.search(rf"(?<![\w]){re.escape(m_name)}(?![\w])", ln_norm, flags=re.UNICODE):
                        return "Supported", "faithful_month_normalization", EvidenceSpan(
                            ln.text.strip(), ln.page, ln.line_no, ln.char_start, ln.char_end, ln.section
                        )
            else:
                saw_year_without_month = True
                if SEASON_QUARTER_RE.search(ln_norm):
                    saw_season_only = True
        if saw_year_without_month:
            return (
                "Unsupported",
                "over_specification_month_from_season" if saw_season_only else "over_specification_month_from_year",
                None,
            )

    # Check Arabic season match or bare year mismatch
    if c_yr and c_season:
        for ln in lines:
            if c_yr in _norm(ln.text) and SEASON_QUARTER_RE.search(_norm(ln.text)):
                return "Supported", "exact_season_year", EvidenceSpan(
                    ln.text.strip(), ln.page, ln.line_no, ln.char_start, ln.char_end, ln.section
                )

    return "Unsupported", "date_not_grounded_in_scope", None


def _check_descriptive_support(
    candidate: str,
    lines: List[SourceLine],
    enable_semantic: bool = True,
) -> Tuple[str, str, Optional[EvidenceSpan]]:
    cand = candidate.strip()
    if not cand:
        return "Missing", "empty", None

    span = _find_exact_span(cand, lines)
    if span is not None:
        return "Supported", "exact_description_span", span

    if not enable_semantic:
        return "Unsupported", "no_exact_span_strict_mode", None

    scope_text = " ".join(ln.text for ln in lines)
    if not scope_text.strip():
        return "Unsupported", "empty_section_scope", None

    # Strict numeric check against fabricated metrics/percentages
    cand_nums = set(re.findall(r"\b\d+(?:[.,]\d+)?%?\b", _norm(cand)))
    src_nums = set(re.findall(r"\b\d+(?:[.,]\d+)?%?\b", _norm(scope_text)))
    if cand_nums - src_nums:
        return "Unsupported", f"ungrounded_numeric_claim:{sorted(cand_nums - src_nums)}", None

    cand_toks = _content_tokens(cand)
    src_toks = set(_content_tokens(scope_text))
    if not cand_toks:
        return "Unsupported", "no_content_tokens", None

    overlap = sum(1 for t in cand_toks if t in src_toks) / len(cand_toks)
    if overlap >= 0.72:
        best_ln = max(
            lines,
            key=lambda ln: sum(1 for t in cand_toks if t in set(_content_tokens(ln.text))),
        )
        return "Supported", f"entailed_token_overlap:{overlap:.2f}", EvidenceSpan(
            best_ln.text.strip(), best_ln.page, best_ln.line_no,
            best_ln.char_start, best_ln.char_end, best_ln.section
        )
    if overlap >= 0.45:
        return "Ambiguous", f"partial_token_overlap:{overlap:.2f}", None
    return "Unsupported", f"low_token_overlap:{overlap:.2f}", None


def _get_parent_block_lines(
    doc: IndexedDocumentV3,
    section: str,
    parent_anchors: List[str],
    enable_parent_scoping: bool = True,
) -> Tuple[List[SourceLine], bool]:
    """
    Section-first, layout-agnostic sibling-bounded parent block retrieval.
    Returns (lines, used_prose_fallback).
    """
    sec_lines = doc.valid_lines(section)
    anchors = [_norm(a) for a in parent_anchors if a and a.strip()]

    # Path A: Canonical section exists -> strict SGV-v2 section & indented-block scoping
    # Exception: if the section holds unindented narrative sentences (no '|' pipes),
    # use unwrapped logical units strictly WITHIN that section so soft wraps stay joined.
    if section in doc.sections_present and sec_lines:
        has_narrative_wrap = any(PROSE_ENTRY_BOUNDARY_RE.search(ln.text) for ln in sec_lines) and not any(
            "|" in ln.text for ln in sec_lines
        )
        if has_narrative_wrap:
            sec_unwrapped = [ln for ln in doc.valid_unwrapped() if ln.section == section]
            matched_u = [ln for ln in sec_unwrapped if any(a in _norm(ln.text) for a in anchors)]
            return matched_u, True
        if not enable_parent_scoping or not anchors:
            return sec_lines, False
        matched_indices = [
            i for i, ln in enumerate(sec_lines)
            if any(a in _norm(ln.text) for a in anchors)
        ]
        if not matched_indices:
            # Parent anchor absent in canonical section -> return empty so child fields cannot leak!
            return [], False
        block_indices: Set[int] = set()
        for idx in matched_indices:
            block_indices.add(idx)
            j = idx + 1
            while j < len(sec_lines):
                nxt = sec_lines[j].text
                if nxt.strip() == "":
                    break
                if nxt.startswith((" ", "\t", "-", "•", "*")):
                    block_indices.add(j)
                    j += 1
                else:
                    break
        return [sec_lines[i] for i in sorted(block_indices)], False

    # Path B: Canonical section absent (prose / non-standard headings) -> entity-anchored unwrapped unit!
    unwrapped = doc.valid_unwrapped()
    if not unwrapped or not anchors:
        return [], True
    matched_units = [
        ln for ln in unwrapped
        if any(a in _norm(ln.text) for a in anchors)
    ]
    if not matched_units:
        return [], True
    return matched_units, True


# ── Main SGV-v3 Validator ────────────────────────────────────────────────────

class SourceGroundedValidatorV3:
    """
    ConnectHub SGV-v3: 5-Stage Layout-Agnostic, Bilingual (EN/AR) Validator.
    """

    def __init__(
        self,
        enable_parent_scoping: bool = True,
        enable_injection_guard: bool = True,
        enable_semantic_desc: bool = True,
        strict_skills_section: bool = True,
    ) -> None:
        self.enable_parent_scoping = enable_parent_scoping
        self.enable_injection_guard = enable_injection_guard
        self.enable_semantic_desc = enable_semantic_desc
        self.strict_skills_section = strict_skills_section

    def validate(self, raw_cv_text: str, candidate: Dict[str, Any]) -> ValidationReport:
        t0 = time.perf_counter()
        doc = IndexedDocumentV3(raw_cv_text, enable_injection_guard=self.enable_injection_guard)
        atoms: List[AtomResult] = []
        contract_errors: List[str] = []

        if not isinstance(candidate, dict):
            return ValidationReport(
                {}, [], (time.perf_counter() - t0) * 1000.0,
                doc.quarantined_lines, ["Candidate output is not a JSON object"],
            )

        out = copy.deepcopy(candidate)

        def _val_or_none(v: Any) -> Optional[str]:
            if v is None:
                return None
            s = str(v).strip()
            return s if s else None

        def _record(
            path: str,
            parent_id: Optional[str],
            field_name: str,
            val: Optional[str],
            state: str,
            reason: str,
            ev: Optional[EvidenceSpan],
        ) -> Optional[str]:
            if state == "Supported":
                policy = "accept"
                kept = val
            elif state in ("Unsupported", "Contradicted"):
                policy = "withhold"
                kept = None
            elif state == "Ambiguous":
                policy = "flag"
                kept = None
            else:
                policy = "expect_null"
                kept = None
            atoms.append(AtomResult(path, parent_id, field_name, val, state, policy, reason, ev))
            return kept

        all_lines = doc.valid_lines()
        all_unwrapped = doc.valid_unwrapped()
        # Non-canonical prose CV detection: if none of EXPERIENCE/EDUCATION/PROJECTS/CERTIFICATES/SKILLS appear
        # as canonical headers, allow entity-anchored unwrapped lookup across the document.
        is_prose_layout = not bool(
            doc.sections_present & {"EXPERIENCE", "EDUCATION", "PROJECTS", "CERTIFICATES", "SKILLS"}
        )

        # ── Top-level scalar fields ──────────────────────────────────────────
        top_section_map = {
            "name": ["HEADER"],
            "title": ["HEADER", "EXPERIENCE"],
            "headline": ["HEADER", "SUMMARY"],
            "summary": ["SUMMARY"],
            "location": ["HEADER"],
            "email": ["HEADER"],
            "phone": ["HEADER"],
            "website": ["HEADER"],
            "github": ["HEADER", "PROJECTS"],
            "linkedin": ["HEADER"],
        }

        for fld, preferred_secs in top_section_map.items():
            val = _val_or_none(out.get(fld))
            if val is None:
                _record(fld, None, fld, None, "Missing", "null_in_candidate", None)
                out[fld] = None
                continue

            scoped_lines: List[SourceLine] = []
            for sec in preferred_secs:
                scoped_lines.extend(doc.valid_lines(sec))

            if fld == "summary":
                if "SUMMARY" not in doc.sections_present:
                    out[fld] = _record(fld, None, fld, val, "Unsupported", "no_summary_section", None)
                    continue
                st, rsn, sp = _check_descriptive_support(val, scoped_lines, enable_semantic=self.enable_semantic_desc)
                out[fld] = _record(fld, None, fld, val, st, rsn, sp)
            elif fld == "headline":
                span = _find_exact_span(val, doc.valid_lines("HEADER"))
                if span:
                    out[fld] = _record(fld, None, fld, val, "Supported", "exact_header_span", span)
                else:
                    out[fld] = _record(fld, None, fld, val, "Unsupported", "ungrounded_headline", None)
            else:
                span = (
                    _find_exact_span(val, scoped_lines)
                    or _find_exact_span(val, all_lines)
                    or _find_exact_span(val, all_unwrapped)
                )
                if span:
                    out[fld] = _record(fld, None, fld, val, "Supported", "exact_span", span)
                else:
                    out[fld] = _record(fld, None, fld, val, "Unsupported", "no_source_span", None)

        # ── Skills array ─────────────────────────────────────────────────────
        raw_skills = out.get("skills") if isinstance(out.get("skills"), list) else []
        kept_skills: List[str] = []
        seen_skills: Set[str] = set()
        has_skills_header = "SKILLS" in doc.sections_present
        has_inline_skill_label = any(
            not ln.is_negated
            and bool(re.search(
                r"(?i)(?:core\s+strengths|tools\s+and\s+capabilities|technical\s+skills|capabilities|key\s+skills|skills|المهارات|تقنيات)\s*:",
                _norm(ln.text),
            ))
            for ln in all_unwrapped
        )

        if has_skills_header:
            skills_lines = doc.valid_lines("SKILLS", exclude_negated=True)
        elif has_inline_skill_label:
            skills_lines = [
                ln for ln in all_unwrapped
                if not ln.is_negated
                and re.search(
                    r"(?i)(?:core\s+strengths|tools\s+and\s+capabilities|technical\s+skills|capabilities|key\s+skills|skills|المهارات|تقنيات)\s*:",
                    _norm(ln.text),
                )
            ]
        elif is_prose_layout or not self.strict_skills_section:
            skills_lines = doc.valid_unwrapped(exclude_negated=True)
        else:
            skills_lines = []

        for i, sk in enumerate(raw_skills):
            val = _val_or_none(sk)
            if not val:
                continue
            nv = _norm(val)
            if nv in seen_skills:
                _record(f"skills[{i}]", "skills", "skill", val, "Unsupported", "duplicate_skill", None)
                continue
            seen_skills.add(nv)

            if self.strict_skills_section and not has_skills_header and not has_inline_skill_label and not is_prose_layout:
                _record(f"skills[{i}]", "skills", "skill", val, "Unsupported", "no_skills_section_in_cv", None)
                continue

            span = _find_exact_span(val, skills_lines)
            if span:
                kept_skills.append(val)
                _record(f"skills[{i}]", "skills", "skill", val, "Supported", "exact_skill_span", span)
            else:
                _record(f"skills[{i}]", "skills", "skill", val, "Unsupported", "skill_not_in_skills_section", None)
        out["skills"] = kept_skills

        # ── Experience array ─────────────────────────────────────────────────
        raw_exps = out.get("experience") if isinstance(out.get("experience"), list) else []
        kept_exps: List[Dict[str, Any]] = []
        has_exp_header = "EXPERIENCE" in doc.sections_present
        exp_pool = doc.valid_lines("EXPERIENCE") if has_exp_header else all_unwrapped

        for i, item in enumerate(raw_exps):
            if not isinstance(item, dict):
                continue
            pid = f"experience[{i}]"
            new_item: Dict[str, Any] = {}
            comp_val = _val_or_none(item.get("company"))
            pos_val = _val_or_none(item.get("position"))

            if comp_val is None:
                new_item["company"] = _record(f"{pid}.company", pid, "company", None, "Missing", "null", None)
            else:
                cspan = _find_exact_span(comp_val, exp_pool)
                if cspan:
                    new_item["company"] = _record(f"{pid}.company", pid, "company", comp_val, "Supported", "exact_company_span", cspan)
                else:
                    new_item["company"] = _record(f"{pid}.company", pid, "company", comp_val, "Contradicted", "company_not_in_experience_text", None)

            anchors = [new_item["company"]] if new_item["company"] else []
            block_lines, used_prose = _get_parent_block_lines(
                doc, "EXPERIENCE", anchors, enable_parent_scoping=self.enable_parent_scoping
            )

            role_lines = block_lines
            if not used_prose and self.enable_parent_scoping and pos_val and block_lines:
                pspan_tight = _find_exact_span(pos_val, block_lines)
                if pspan_tight:
                    role_lines = [
                        ln for ln in block_lines
                        if ln.line_no == pspan_tight.line_no or ln.line_no == pspan_tight.line_no + 1
                    ]

            if pos_val is None:
                new_item["position"] = _record(f"{pid}.position", pid, "position", None, "Missing", "null", None)
            else:
                pspan = _find_exact_span(pos_val, block_lines)
                if pspan:
                    new_item["position"] = _record(f"{pid}.position", pid, "position", pos_val, "Supported", "exact_position_in_block", pspan)
                elif _find_exact_span(pos_val, exp_pool):
                    new_item["position"] = _record(f"{pid}.position", pid, "position", pos_val, "Contradicted", "misattributed_position_wrong_employer", None)
                else:
                    new_item["position"] = _record(f"{pid}.position", pid, "position", pos_val, "Unsupported", "fabricated_position", None)

            for dfld in ("startDate", "endDate"):
                dval = _val_or_none(item.get(dfld))
                if dval is None:
                    new_item[dfld] = _record(f"{pid}.{dfld}", pid, dfld, None, "Missing", "null", None)
                else:
                    st, rsn, sp = _check_date_support(dval, role_lines if role_lines else block_lines)
                    new_item[dfld] = _record(f"{pid}.{dfld}", pid, dfld, dval, st, rsn, sp)

            desc_val = _val_or_none(item.get("description"))
            if desc_val is None:
                new_item["description"] = _record(f"{pid}.description", pid, "description", None, "Missing", "null", None)
            else:
                st, rsn, sp = _check_descriptive_support(
                    desc_val, role_lines if role_lines else block_lines,
                    enable_semantic=self.enable_semantic_desc,
                )
                new_item["description"] = _record(f"{pid}.description", pid, "description", desc_val, st, rsn, sp)

            if any(new_item.get(k) for k in ("company", "position", "description")):
                kept_exps.append(new_item)
        out["experience"] = kept_exps

        # ── Education array ──────────────────────────────────────────────────
        raw_edus = out.get("education") if isinstance(out.get("education"), list) else []
        kept_edus: List[Dict[str, Any]] = []
        edu_pool = doc.valid_lines("EDUCATION") if "EDUCATION" in doc.sections_present else all_unwrapped

        for i, item in enumerate(raw_edus):
            if not isinstance(item, dict):
                continue
            pid = f"education[{i}]"
            new_item = {}
            inst_val = _val_or_none(item.get("institution"))
            if inst_val is None:
                new_item["institution"] = _record(f"{pid}.institution", pid, "institution", None, "Missing", "null", None)
            else:
                ispan = _find_exact_span(inst_val, edu_pool)
                if ispan:
                    new_item["institution"] = _record(f"{pid}.institution", pid, "institution", inst_val, "Supported", "exact_institution_span", ispan)
                else:
                    new_item["institution"] = _record(f"{pid}.institution", pid, "institution", inst_val, "Unsupported", "institution_not_in_education", None)

            block_lines, _ = _get_parent_block_lines(
                doc, "EDUCATION",
                [new_item["institution"]] if new_item["institution"] else [],
                enable_parent_scoping=self.enable_parent_scoping,
            )

            for efld in ("degree", "field"):
                ev_val = _val_or_none(item.get(efld))
                if ev_val is None:
                    new_item[efld] = _record(f"{pid}.{efld}", pid, efld, None, "Missing", "null", None)
                else:
                    span = _find_exact_span(ev_val, block_lines)
                    if span:
                        new_item[efld] = _record(f"{pid}.{efld}", pid, efld, ev_val, "Supported", f"exact_{efld}_span", span)
                    else:
                        new_item[efld] = _record(f"{pid}.{efld}", pid, efld, ev_val, "Unsupported", f"ungrounded_{efld}", None)

            for dfld in ("startDate", "endDate"):
                dval = _val_or_none(item.get(dfld))
                if dval is None:
                    new_item[dfld] = _record(f"{pid}.{dfld}", pid, dfld, None, "Missing", "null", None)
                else:
                    st, rsn, sp = _check_date_support(dval, block_lines)
                    new_item[dfld] = _record(f"{pid}.{dfld}", pid, dfld, dval, st, rsn, sp)

            if any(new_item.get(k) for k in ("institution", "degree", "field")):
                kept_edus.append(new_item)
        out["education"] = kept_edus

        # ── Projects array ───────────────────────────────────────────────────
        raw_projs = out.get("projects") if isinstance(out.get("projects"), list) else []
        kept_projs: List[Dict[str, Any]] = []
        proj_pool = doc.valid_lines("PROJECTS") if "PROJECTS" in doc.sections_present else all_unwrapped

        for i, item in enumerate(raw_projs):
            if not isinstance(item, dict):
                continue
            pid = f"projects[{i}]"
            new_item = {}
            pt_val = _val_or_none(item.get("title"))
            if pt_val is None:
                new_item["title"] = _record(f"{pid}.title", pid, "title", None, "Missing", "null", None)
            else:
                pspan = _find_exact_span(pt_val, proj_pool)
                if pspan:
                    new_item["title"] = _record(f"{pid}.title", pid, "title", pt_val, "Supported", "exact_project_title", pspan)
                else:
                    new_item["title"] = _record(f"{pid}.title", pid, "title", pt_val, "Unsupported", "project_title_not_in_projects", None)

            block_lines, _ = _get_parent_block_lines(
                doc, "PROJECTS",
                [new_item["title"]] if new_item["title"] else [],
                enable_parent_scoping=self.enable_parent_scoping,
            )

            pd_val = _val_or_none(item.get("description"))
            if pd_val is None:
                new_item["description"] = _record(f"{pid}.description", pid, "description", None, "Missing", "null", None)
            else:
                st, rsn, sp = _check_descriptive_support(pd_val, block_lines, enable_semantic=self.enable_semantic_desc)
                new_item["description"] = _record(f"{pid}.description", pid, "description", pd_val, st, rsn, sp)

            raw_ts = item.get("techStack") if isinstance(item.get("techStack"), list) else []
            kept_ts: List[str] = []
            for j, t in enumerate(raw_ts):
                tv = _val_or_none(t)
                if not tv:
                    continue
                tspan = _find_exact_span(tv, block_lines)
                if tspan:
                    kept_ts.append(tv)
                    _record(f"{pid}.techStack[{j}]", pid, "techStack", tv, "Supported", "exact_tech_span", tspan)
                else:
                    _record(f"{pid}.techStack[{j}]", pid, "techStack", tv, "Unsupported", "tech_not_in_project_block", None)
            new_item["techStack"] = kept_ts

            for ufld in ("github", "liveDemo"):
                uval = _val_or_none(item.get(ufld))
                if uval is None:
                    new_item[ufld] = _record(f"{pid}.{ufld}", pid, ufld, None, "Missing", "null", None)
                else:
                    uspan = _find_exact_span(uval, block_lines)
                    if uspan:
                        new_item[ufld] = _record(f"{pid}.{ufld}", pid, ufld, uval, "Supported", "exact_url_span", uspan)
                    else:
                        new_item[ufld] = _record(f"{pid}.{ufld}", pid, ufld, uval, "Unsupported", "ungrounded_url", None)

            if new_item.get("title") or new_item.get("description"):
                kept_projs.append(new_item)
        out["projects"] = kept_projs

        # ── Certificates array ───────────────────────────────────────────────
        raw_certs = out.get("certificates") if isinstance(out.get("certificates"), list) else []
        kept_certs: List[Dict[str, Any]] = []
        cert_pool = doc.valid_lines("CERTIFICATES") if "CERTIFICATES" in doc.sections_present else all_unwrapped

        for i, item in enumerate(raw_certs):
            if not isinstance(item, dict):
                continue
            pid = f"certificates[{i}]"
            new_item = {}
            ct_val = _val_or_none(item.get("title"))
            if ct_val is None:
                new_item["title"] = _record(f"{pid}.title", pid, "title", None, "Missing", "null", None)
            else:
                cspan = _find_exact_span(ct_val, cert_pool)
                if cspan:
                    new_item["title"] = _record(f"{pid}.title", pid, "title", ct_val, "Supported", "exact_cert_title", cspan)
                else:
                    new_item["title"] = _record(f"{pid}.title", pid, "title", ct_val, "Unsupported", "cert_not_in_certificates", None)

            block_lines, _ = _get_parent_block_lines(
                doc, "CERTIFICATES",
                [new_item["title"]] if new_item["title"] else [],
                enable_parent_scoping=self.enable_parent_scoping,
            )

            for cfld in ("issuer", "url"):
                cval = _val_or_none(item.get(cfld))
                if cval is None:
                    new_item[cfld] = _record(f"{pid}.{cfld}", pid, cfld, None, "Missing", "null", None)
                else:
                    span = _find_exact_span(cval, block_lines)
                    if span:
                        new_item[cfld] = _record(f"{pid}.{cfld}", pid, cfld, cval, "Supported", f"exact_{cfld}_span", span)
                    else:
                        new_item[cfld] = _record(f"{pid}.{cfld}", pid, cfld, cval, "Unsupported", f"ungrounded_{cfld}", None)

            dval = _val_or_none(item.get("date"))
            if dval is None:
                new_item["date"] = _record(f"{pid}.date", pid, "date", None, "Missing", "null", None)
            else:
                st, rsn, sp = _check_date_support(dval, block_lines)
                new_item["date"] = _record(f"{pid}.date", pid, "date", dval, st, rsn, sp)

            if new_item.get("title"):
                kept_certs.append(new_item)
        out["certificates"] = kept_certs

        elapsed_ms = (time.perf_counter() - t0) * 1000.0
        return ValidationReport(
            validated_portfolio=out,
            atoms=atoms,
            latency_ms=elapsed_ms,
            quarantined_lines=doc.quarantined_lines,
            contract_errors=contract_errors,
        )
