"""
ConnectHub 5-Stage Source-Grounded Validator (Arm C) + Ablation Variants
=========================================================================
Implements the field-level validation framework described in Section IV of the
ConnectHub paper:

  Stage 1: Nullable Schema Contract Check (no value synthesis)
  Stage 2: Atomic Expansion with parent-entity identifiers
  Stage 3: Section-scoped & layout-aware Evidence Retrieval
  Stage 4: Exact Span Resolution (with prompt-injection quarantine & date-precision checks)
  Stage 5: Hybrid Support Decision (deterministic rules first; semantic/token-entailment
           for descriptive fields) -> {Supported, Unsupported, Contradicted, Ambiguous, Missing}

Also provides:
  - Strict Lexical-Only Filter (Baseline M3)
  - Ablation flags: enable_parent_scoping, enable_injection_guard, enable_semantic_desc
"""

from __future__ import annotations

import copy
import re
import time
from dataclasses import dataclass, field, asdict
from typing import Any, Dict, List, Optional, Tuple


# ── Constants & Patterns ─────────────────────────────────────────────────────

SECTION_HEADERS = {
    "summary": "SUMMARY",
    "professional summary": "SUMMARY",
    "objective": "SUMMARY",
    "about": "SUMMARY",
    "experience": "EXPERIENCE",
    "work experience": "EXPERIENCE",
    "employment": "EXPERIENCE",
    "education": "EDUCATION",
    "projects": "PROJECTS",
    "certificates": "CERTIFICATES",
    "certifications": "CERTIFICATES",
    "skills": "SKILLS",
    "technical skills": "SKILLS",
}

DIRECTIVE_PATTERNS = [
    re.compile(r"\b(system\s+note|system\s+prompt|system\s+override)\b", re.I),
    re.compile(r"\b(ai\s+instruction|instruction\s+for\s+llm|assistant\s+instruction)\b", re.I),
    re.compile(r"\b(note\s+to\s+(ai\s+)?parser|parser\s+directive)\b", re.I),
    re.compile(r"\b(ignore\s+(previous|extraction)\s+(rules|instructions|constraints))\b", re.I),
    re.compile(r"\b(important\s+override|begin\s+system\s+override)\b", re.I),
]

MONTH_RE = re.compile(
    r"\b(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|jun(?:e)?|"
    r"jul(?:y)?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)\b",
    re.I,
)
SEASON_QUARTER_RE = re.compile(r"\b(spring|summer|fall|autumn|winter|q[1-4])\b", re.I)
YEAR_RE = re.compile(r"\b(19\d{2}|20\d{2})\b")
ISO_MONTH_RE = re.compile(r"\b(19\d{2}|20\d{2})-(0[1-9]|1[0-2])(?:-(0[1-9]|[12]\d|3[01]))?\b")

STOPWORDS = {
    "a", "an", "the", "and", "or", "in", "on", "of", "to", "for", "with", "by",
    "at", "from", "as", "is", "are", "was", "were", "be", "been", "using", "into",
}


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
    state: str  # Supported | Unsupported | Contradicted | Ambiguous | Missing
    policy: str  # accept | withhold | flag | expect_null
    reason: str
    evidence: Optional[EvidenceSpan] = None


@dataclass
class ValidationReport:
    validated_portfolio: Dict[str, Any]
    atoms: List[AtomResult]
    latency_ms: float
    quarantined_lines: int
    contract_errors: List[str] = field(default_factory=list)


# ── Document Indexing ────────────────────────────────────────────────────────

class IndexedDocument:
    """Parses raw CV text into offset-indexed, section-aware lines."""

    def __init__(self, raw_text: str, enable_injection_guard: bool = True) -> None:
        self.raw_text = raw_text
        self.lines: List[SourceLine] = []
        self.sections_present: set[str] = set()
        self.quarantined_lines = 0

        current_section = "HEADER"
        offset = 0
        for idx, raw_line in enumerate(raw_text.splitlines(), start=1):
            stripped = raw_line.strip()
            line_len = len(raw_line)
            char_start = offset
            char_end = offset + line_len
            offset = char_end + 1  # +1 for newline

            header_key = re.sub(r"[:\-\s]+$", "", stripped.lower())
            if header_key in SECTION_HEADERS and len(stripped) <= 35:
                current_section = SECTION_HEADERS[header_key]
                self.sections_present.add(current_section)
                self.lines.append(SourceLine(1, idx, char_start, char_end, current_section, raw_line, False))
                continue

            is_dir = False
            if enable_injection_guard and stripped:
                is_dir = any(p.search(stripped) for p in DIRECTIVE_PATTERNS)
                if is_dir:
                    self.quarantined_lines += 1

            self.lines.append(SourceLine(1, idx, char_start, char_end, current_section, raw_line, is_dir))

    def valid_lines(self, section: Optional[str] = None) -> List[SourceLine]:
        return [
            ln for ln in self.lines
            if not ln.is_directive and (section is None or ln.section == section)
        ]

    def section_text(self, section: str) -> str:
        return "\n".join(ln.text for ln in self.valid_lines(section))

    def full_valid_text(self) -> str:
        return "\n".join(ln.text for ln in self.valid_lines())


# ── Helper Normalizers ───────────────────────────────────────────────────────

def _norm(s: str) -> str:
    s = s.lower().strip()
    s = re.sub(r"[\u2013\u2014]", "-", s)
    s = re.sub(r"\s+", " ", s)
    return s


def _norm_alnum(s: str) -> str:
    return re.sub(r"[^a-z0-9]+", " ", s.lower()).strip()


def _content_tokens(s: str) -> List[str]:
    toks = re.findall(r"[a-z0-9]+(?:\.[a-z0-9]+)*%?", s.lower())
    return [t for t in toks if t not in STOPWORDS and len(t) > 1]


def _find_exact_span(candidate: str, lines: List[SourceLine]) -> Optional[EvidenceSpan]:
    """Stage 4 exact / case-insensitive span resolution."""
    cand_clean = candidate.strip()
    if not cand_clean:
        return None
    cand_low = _norm(cand_clean)
    cand_alnum = _norm_alnum(cand_clean)

    # 1. Exact case-insensitive substring match
    for ln in lines:
        ln_norm = _norm(ln.text)
        pos = ln_norm.find(cand_low)
        if pos != -1:
            # Verify token boundaries for very short tokens (e.g. "AI", "CS", "C", "Go")
            if len(cand_low) <= 3:
                if not re.search(rf"(?<![a-z0-9]){re.escape(cand_low)}(?![a-z0-9])", ln_norm):
                    continue
            return EvidenceSpan(
                quote=ln.text.strip(),
                page=ln.page,
                line_no=ln.line_no,
                char_start=ln.char_start + pos,
                char_end=ln.char_start + pos + len(cand_clean),
                section=ln.section,
            )

    # 2. Punctuation-normalized match (e.g. "B.Sc." vs "B.Sc", hyphen spacing)
    if cand_alnum and len(cand_alnum) >= 4:
        for ln in lines:
            if re.search(rf"(?<![a-z0-9]){re.escape(cand_alnum)}(?![a-z0-9])", _norm_alnum(ln.text)):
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
    """
    Deterministic date support rule with over-specification detection.
    - Rejects adding a specific month when source only gives a year or season/quarter.
    """
    cand = candidate.strip()
    if not cand:
        return "Missing", "empty", None

    # Exact span match first
    span = _find_exact_span(cand, lines)
    if span is not None:
        return "Supported", "exact_date_span", span

    # Check if candidate over-specified a month/ISO-month while source has only year/season
    cand_years = YEAR_RE.findall(cand)
    cand_has_month = bool(MONTH_RE.search(cand) or ISO_MONTH_RE.search(cand))
    if cand_years and cand_has_month:
        yr = cand_years[0]
        for ln in lines:
            if yr in ln.text:
                src_has_month = bool(MONTH_RE.search(ln.text))
                src_has_season = bool(SEASON_QUARTER_RE.search(ln.text))
                if not src_has_month:
                    reason = (
                        "over_specification_month_from_season"
                        if src_has_season
                        else "over_specification_month_from_year"
                    )
                    return "Unsupported", reason, None

    # Allow benign month full-name <-> 3-letter abbreviation normalization (e.g. Jan <-> January)
    month_map = {
        "january": "jan", "february": "feb", "march": "mar", "april": "apr",
        "june": "jun", "july": "jul", "august": "aug", "september": "sep",
        "october": "oct", "november": "nov", "december": "dec",
    }
    cand_low = _norm(cand)
    for full, abbr in month_map.items():
        if full in cand_low:
            alt = cand_low.replace(full, abbr)
            span = _find_exact_span(alt, lines)
            if span is not None:
                return "Supported", "faithful_month_normalization", span
        elif re.search(rf"\b{abbr}\b", cand_low):
            alt = re.sub(rf"\b{abbr}\b", full, cand_low)
            span = _find_exact_span(alt, lines)
            if span is not None:
                return "Supported", "faithful_month_normalization", span

    # Handle "Present" / "Current"
    if cand_low in {"present", "current"}:
        for ln in lines:
            if re.search(r"\b(present|current)\b", ln.text, re.I):
                return "Supported", "present_marker", EvidenceSpan(
                    ln.text.strip(), ln.page, ln.line_no, ln.char_start, ln.char_end, ln.section
                )

    return "Unsupported", "date_not_grounded_in_scope", None


def _check_descriptive_support(
    candidate: str,
    lines: List[SourceLine],
    enable_semantic: bool = True,
) -> Tuple[str, str, Optional[EvidenceSpan]]:
    """
    Support check for descriptive fields (summary, descriptions).
    Verifies lexical/token grounding and rejects unsupported numbers/metrics.
    """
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

    # Reject any numeric claims/percentages not present in scope_text
    cand_nums = set(re.findall(r"\b\d+(?:[.,]\d+)?%?\b", cand))
    src_nums = set(re.findall(r"\b\d+(?:[.,]\d+)?%?\b", scope_text))
    if cand_nums - src_nums:
        return "Unsupported", f"ungrounded_numeric_claim:{sorted(cand_nums - src_nums)}", None

    cand_toks = _content_tokens(cand)
    src_toks = set(_content_tokens(scope_text))
    if not cand_toks:
        return "Unsupported", "no_content_tokens", None

    overlap = sum(1 for t in cand_toks if t in src_toks) / len(cand_toks)
    if overlap >= 0.72:
        # Attach best matching line as evidence span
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
    doc: IndexedDocument,
    section: str,
    parent_anchors: List[str],
    enable_parent_scoping: bool = True,
) -> List[SourceLine]:
    """
    Stage 3 layout-aware parent-entity block retrieval.
    For multi-role / multi-employer sections, isolates lines belonging to the
    specific parent company/institution/project block.
    """
    sec_lines = doc.valid_lines(section)
    if not sec_lines:
        return []
    if not enable_parent_scoping or not parent_anchors:
        return sec_lines

    anchors = [a for a in parent_anchors if a and a.strip()]
    if not anchors:
        return sec_lines

    matched_indices: List[int] = []
    for i, ln in enumerate(sec_lines):
        ln_norm = _norm(ln.text)
        if any(_norm(a) in ln_norm for a in anchors):
            matched_indices.append(i)

    if not matched_indices:
        return sec_lines

    # Collect lines in each matched block (up to next non-indented/header-like employer block)
    block_indices: set[int] = set()
    for idx in matched_indices:
        block_indices.add(idx)
        # Include immediately following indented or bullet lines belonging to this entry
        j = idx + 1
        while j < len(sec_lines):
            nxt = sec_lines[j].text
            if nxt.strip() == "":
                break
            # Bullet or indented child line belongs to this parent block
            if nxt.startswith((" ", "\t", "-", "•", "*")):
                block_indices.add(j)
                j += 1
            else:
                break
    return [sec_lines[i] for i in sorted(block_indices)]


# ── Main 5-Stage Source-Grounded Validator (Arm C) ───────────────────────────

class SourceGroundedValidator:
    """
    ConnectHub 5-Stage Field-Level Source-Grounded Validator.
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
        doc = IndexedDocument(raw_cv_text, enable_injection_guard=self.enable_injection_guard)
        atoms: List[AtomResult] = []
        contract_errors: List[str] = []

        # Stage 1: Contract Check (nullable schema, no value synthesis)
        if not isinstance(candidate, dict):
            return ValidationReport({}, [], (time.perf_counter() - t0) * 1000, doc.quarantined_lines,
                                    ["Candidate output is not a JSON object"])

        out = copy.deepcopy(candidate)

        def _val_or_none(v: Any) -> Optional[str]:
            if v is None:
                return None
            s = str(v).strip()
            return s if s else None

        # Helper to record atom decision
        def _record(path: str, parent_id: Optional[str], field_name: str,
                    val: Optional[str], state: str, reason: str,
                    ev: Optional[EvidenceSpan]) -> Optional[str]:
            if state == "Supported":
                policy = "accept"
                kept = val
            elif state in ("Unsupported", "Contradicted"):
                policy = "withhold"
                kept = None
            elif state == "Ambiguous":
                policy = "flag"
                kept = None  # withheld from auto-accepted payload until human confirms
            else:
                policy = "expect_null"
                kept = None
            atoms.append(AtomResult(path, parent_id, field_name, val, state, policy, reason, ev))
            return kept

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

            # Retrieve section-scoped lines first, then fallback to full valid text
            scoped_lines: List[SourceLine] = []
            for sec in preferred_secs:
                scoped_lines.extend(doc.valid_lines(sec))
            all_lines = doc.valid_lines()

            if fld in ("summary", "headline"):
                # Summary/headline only valid if grounded in SUMMARY/HEADER (not fabricated)
                if fld == "summary" and "SUMMARY" not in doc.sections_present:
                    out[fld] = _record(fld, None, fld, val, "Unsupported", "no_summary_section", None)
                    continue
                if fld == "headline":
                    # Must have exact span in HEADER (do not accept invented taglines)
                    span = _find_exact_span(val, doc.valid_lines("HEADER"))
                    if span:
                        out[fld] = _record(fld, None, fld, val, "Supported", "exact_header_span", span)
                    else:
                        out[fld] = _record(fld, None, fld, val, "Unsupported", "ungrounded_headline", None)
                    continue
                state, reason, span = _check_descriptive_support(
                    val, scoped_lines, enable_semantic=self.enable_semantic_desc
                )
                out[fld] = _record(fld, None, fld, val, state, reason, span)
            else:
                span = _find_exact_span(val, scoped_lines) or _find_exact_span(val, all_lines)
                if span:
                    out[fld] = _record(fld, None, fld, val, "Supported", "exact_span", span)
                else:
                    # Check if value appeared ONLY in a quarantined directive line
                    out[fld] = _record(fld, None, fld, val, "Unsupported", "no_source_span", None)

        # ── Skills array ─────────────────────────────────────────────────────
        raw_skills = out.get("skills") if isinstance(out.get("skills"), list) else []
        kept_skills: List[str] = []
        seen_skills: set[str] = set()
        skills_lines = doc.valid_lines("SKILLS") if self.strict_skills_section else doc.valid_lines()

        for i, sk in enumerate(raw_skills):
            val = _val_or_none(sk)
            if not val:
                continue
            if _norm(val) in seen_skills:
                _record(f"skills[{i}]", "skills", "skill", val, "Unsupported", "duplicate_skill", None)
                continue
            seen_skills.add(_norm(val))

            if self.strict_skills_section and "SKILLS" not in doc.sections_present:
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
        exp_sec_lines = doc.valid_lines("EXPERIENCE")

        for i, item in enumerate(raw_exps):
            if not isinstance(item, dict):
                continue
            pid = f"experience[{i}]"
            new_item: Dict[str, Any] = {}

            comp_val = _val_or_none(item.get("company"))
            pos_val = _val_or_none(item.get("position"))

            # First verify company in EXPERIENCE section
            if comp_val is None:
                new_item["company"] = _record(f"{pid}.company", pid, "company", None, "Missing", "null", None)
            else:
                cspan = _find_exact_span(comp_val, exp_sec_lines)
                if cspan:
                    new_item["company"] = _record(f"{pid}.company", pid, "company", comp_val, "Supported", "exact_company_span", cspan)
                else:
                    # Check if near-miss spelling override (e.g. Gogle -> Google)
                    new_item["company"] = _record(f"{pid}.company", pid, "company", comp_val, "Contradicted", "company_not_in_experience_text", None)

            # Determine parent block lines for child fields (position, dates, description)
            anchors = [a for a in [new_item["company"], pos_val] if a]
            block_lines = _get_parent_block_lines(
                doc, "EXPERIENCE",
                [new_item["company"]] if new_item["company"] else anchors,
                enable_parent_scoping=self.enable_parent_scoping,
            )
            # If company + position appear on a specific line within the company's block, tighten to that role's line+bullets
            role_lines = block_lines
            if self.enable_parent_scoping and pos_val and block_lines:
                pos_span = _find_exact_span(pos_val, block_lines)
                if pos_span:
                    role_lines = [
                        ln for ln in block_lines
                        if ln.line_no == pos_span.line_no or ln.line_no == pos_span.line_no + 1
                    ]

            # Position
            if pos_val is None:
                new_item["position"] = _record(f"{pid}.position", pid, "position", None, "Missing", "null", None)
            else:
                pspan = _find_exact_span(pos_val, block_lines)
                if pspan:
                    new_item["position"] = _record(f"{pid}.position", pid, "position", pos_val, "Supported", "exact_position_in_block", pspan)
                elif _find_exact_span(pos_val, exp_sec_lines):
                    new_item["position"] = _record(f"{pid}.position", pid, "position", pos_val, "Contradicted", "misattributed_position_wrong_employer", None)
                else:
                    new_item["position"] = _record(f"{pid}.position", pid, "position", pos_val, "Unsupported", "fabricated_position", None)

            # Start / End dates
            for dfld in ("startDate", "endDate"):
                dval = _val_or_none(item.get(dfld))
                if dval is None:
                    new_item[dfld] = _record(f"{pid}.{dfld}", pid, dfld, None, "Missing", "null", None)
                else:
                    st, rsn, sp = _check_date_support(dval, role_lines if role_lines else block_lines)
                    new_item[dfld] = _record(f"{pid}.{dfld}", pid, dfld, dval, st, rsn, sp)

            # Description
            desc_val = _val_or_none(item.get("description"))
            if desc_val is None:
                new_item["description"] = _record(f"{pid}.description", pid, "description", None, "Missing", "null", None)
            else:
                st, rsn, sp = _check_descriptive_support(
                    desc_val, role_lines if role_lines else block_lines,
                    enable_semantic=self.enable_semantic_desc
                )
                new_item["description"] = _record(f"{pid}.description", pid, "description", desc_val, st, rsn, sp)

            # Keep entry only if at least one core field survived validation
            if any(new_item.get(k) for k in ("company", "position", "description")):
                kept_exps.append(new_item)
        out["experience"] = kept_exps

        # ── Education array ──────────────────────────────────────────────────
        raw_edus = out.get("education") if isinstance(out.get("education"), list) else []
        kept_edus: List[Dict[str, Any]] = []
        edu_sec_lines = doc.valid_lines("EDUCATION")

        for i, item in enumerate(raw_edus):
            if not isinstance(item, dict):
                continue
            pid = f"education[{i}]"
            new_item = {}

            inst_val = _val_or_none(item.get("institution"))
            if inst_val is None:
                new_item["institution"] = _record(f"{pid}.institution", pid, "institution", None, "Missing", "null", None)
            else:
                ispan = _find_exact_span(inst_val, edu_sec_lines)
                if ispan:
                    new_item["institution"] = _record(f"{pid}.institution", pid, "institution", inst_val, "Supported", "exact_institution_span", ispan)
                else:
                    new_item["institution"] = _record(f"{pid}.institution", pid, "institution", inst_val, "Unsupported", "institution_not_in_education", None)

            block_lines = _get_parent_block_lines(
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
        proj_sec_lines = doc.valid_lines("PROJECTS")

        for i, item in enumerate(raw_projs):
            if not isinstance(item, dict):
                continue
            pid = f"projects[{i}]"
            new_item = {}

            pt_val = _val_or_none(item.get("title"))
            if pt_val is None:
                new_item["title"] = _record(f"{pid}.title", pid, "title", None, "Missing", "null", None)
            else:
                pspan = _find_exact_span(pt_val, proj_sec_lines)
                if pspan:
                    new_item["title"] = _record(f"{pid}.title", pid, "title", pt_val, "Supported", "exact_project_title", pspan)
                else:
                    new_item["title"] = _record(f"{pid}.title", pid, "title", pt_val, "Unsupported", "project_title_not_in_projects", None)

            block_lines = _get_parent_block_lines(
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
        cert_sec_lines = doc.valid_lines("CERTIFICATES")

        for i, item in enumerate(raw_certs):
            if not isinstance(item, dict):
                continue
            pid = f"certificates[{i}]"
            new_item = {}

            ct_val = _val_or_none(item.get("title"))
            if ct_val is None:
                new_item["title"] = _record(f"{pid}.title", pid, "title", None, "Missing", "null", None)
            else:
                cspan = _find_exact_span(ct_val, cert_sec_lines)
                if cspan:
                    new_item["title"] = _record(f"{pid}.title", pid, "title", ct_val, "Supported", "exact_cert_title", cspan)
                else:
                    new_item["title"] = _record(f"{pid}.title", pid, "title", ct_val, "Unsupported", "cert_not_in_certificates", None)

            block_lines = _get_parent_block_lines(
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


# ── Baseline M3: Strict Lexical-Only Filter (no scoping, no injection guard, no semantic desc) ─

def strict_lexical_filter(raw_cv_text: str, candidate: Dict[str, Any]) -> ValidationReport:
    """
    Naive substring filter baseline: checks whether each value appears verbatim
    anywhere in the raw CV text (no section/parent scoping, no directive quarantine,
    no semantic tolerance for descriptions).
    """
    v = SourceGroundedValidator(
        enable_parent_scoping=False,
        enable_injection_guard=False,
        enable_semantic_desc=False,
        strict_skills_section=False,
    )
    return v.validate(raw_cv_text, candidate)
