"""
Builds the complete, publication-ready IEEE 2-column PDF:
  /Users/mohamedalaaeldin/Downloads/Connect Hub/ConnectHub_Paper_Final.pdf

Combines the full academic foundation, literature review, tables, equations, and
all 49 references from ConnectHub Paper.pdf with the newly executed empirical
studies (Study 1: 66-run reproducibility pilot; Study 2: 50-CV multi-method
comparison across 6 methods + 4 ablations + 3 publication charts).
"""

from __future__ import annotations

import base64
import subprocess
from pathlib import Path

BASE_DIR = Path("/Users/mohamedalaaeldin/Downloads/Connect Hub")
FIG_DIR = BASE_DIR / "figures"
OUT_HTML = Path("/tmp/connecthub_paper_final.html")
OUT_PDF = BASE_DIR / "ConnectHub_Paper_Final.pdf"
CHROME = Path(
    "/Users/mohamedalaaeldin/Library/Caches/ms-playwright/chromium-1255/"
    "chrome-mac-arm64/Google Chrome for Testing.app/Contents/MacOS/Google Chrome for Testing"
)


def _img_b64(name: str) -> str:
    data = (FIG_DIR / name).read_bytes()
    return "data:image/png;base64," + base64.b64encode(data).decode("ascii")


def build_html() -> str:
    fig1 = _img_b64("fig_main_comparison.png")
    fig2 = _img_b64("fig_stratum_heatmap.png")
    fig3 = _img_b64("fig_latency_tradeoff.png")

    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<title>Reducing Unsupported Claims in LLM Outputs Through Source-Grounded Validation in the ConnectHub CV-to-Portfolio Workflow</title>
<style>
  @page {{
    size: letter;
    margin: 0.68in 0.62in 0.70in 0.62in;
  }}
  * {{ box-sizing: border-box; }}
  body {{
    font-family: "Times New Roman", Times, Georgia, serif;
    font-size: 9.4pt;
    line-height: 1.24;
    color: #000000;
    margin: 0;
    padding: 0;
  }}
  .title-block {{
    text-align: center;
    margin-bottom: 12pt;
  }}
  h1.paper-title {{
    font-size: 18pt;
    font-weight: bold;
    line-height: 1.18;
    margin: 0 0 8pt 0;
  }}
  .authors {{
    font-size: 9.8pt;
    font-style: italic;
    margin-bottom: 3pt;
  }}
  .emails {{
    font-size: 8.6pt;
    color: #0000cc;
    text-decoration: underline;
    margin-bottom: 3pt;
  }}
  .affil {{
    font-size: 9.4pt;
    font-style: italic;
    margin-bottom: 6pt;
  }}
  .two-col {{
    column-count: 2;
    column-gap: 0.24in;
    text-align: justify;
    hyphens: auto;
  }}
  .span-all {{
    column-span: all;
    margin: 9pt 0 9pt 0;
    break-inside: avoid;
  }}
  .abstract {{
    font-size: 8.9pt;
    line-height: 1.22;
    margin-bottom: 6pt;
  }}
  .keywords {{
    font-size: 8.9pt;
    line-height: 1.22;
    margin-bottom: 8pt;
  }}
  h2 {{
    font-size: 10pt;
    font-weight: normal;
    font-variant: small-caps;
    text-align: center;
    margin: 10pt 0 4pt 0;
    letter-spacing: 0.3px;
    break-after: avoid;
  }}
  h3 {{
    font-size: 9.5pt;
    font-weight: normal;
    font-style: italic;
    margin: 7pt 0 3pt 0;
    break-after: avoid;
  }}
  p {{
    margin: 0 0 5pt 0;
    text-indent: 1.1em;
  }}
  p.noindent {{
    text-indent: 0;
  }}
  ul, ol {{
    margin: 3pt 0 6pt 14pt;
    padding: 0;
  }}
  li {{
    margin-bottom: 2.5pt;
  }}
  .eq {{
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin: 6pt 0;
    padding: 0 2pt;
    break-inside: avoid;
  }}
  .eq-math {{
    flex: 1;
    text-align: center;
    font-style: italic;
    font-size: 9.5pt;
  }}
  .eq-num {{
    width: 24pt;
    text-align: right;
    font-style: normal;
    font-size: 9pt;
  }}
  .frac {{
    display: inline-block;
    vertical-align: middle;
    text-align: center;
    margin: 0 2pt;
  }}
  .frac > span {{
    display: block;
    padding: 0 2pt;
  }}
  .frac .num {{
    border-bottom: 0.7px solid #000;
    font-size: 8.5pt;
  }}
  .frac .den {{
    font-size: 8.5pt;
  }}
  table {{
    width: 100%;
    border-collapse: collapse;
    font-size: 7.9pt;
    line-height: 1.18;
    margin: 3pt 0 6pt 0;
  }}
  .table-wrap {{
    break-inside: avoid;
    margin: 7pt 0;
  }}
  .table-caption {{
    text-align: center;
    font-size: 8.2pt;
    margin-bottom: 3pt;
    line-height: 1.18;
  }}
  .table-caption .tnum {{
    display: block;
    font-variant: small-caps;
    letter-spacing: 0.4px;
  }}
  .table-caption .ttitle {{
    font-variant: small-caps;
    text-transform: uppercase;
  }}
  th, td {{
    padding: 2.8pt 3.5pt;
    text-align: left;
    vertical-align: top;
  }}
  th.num, td.num {{
    text-align: right;
    white-space: nowrap;
  }}
  thead tr {{
    border-top: 1.1pt solid #000;
    border-bottom: 0.7pt solid #000;
  }}
  tbody tr:last-child {{
    border-bottom: 1.1pt solid #000;
  }}
  tr.highlight {{
    background-color: #f3f6fb;
    font-weight: bold;
  }}
  .fig-wrap {{
    break-inside: avoid;
    text-align: center;
    margin: 7pt 0;
  }}
  .fig-wrap img {{
    max-width: 100%;
    height: auto;
    display: block;
    margin: 0 auto 3pt auto;
  }}
  .fig-caption {{
    font-size: 8.1pt;
    line-height: 1.18;
    text-align: justify;
    margin-top: 2pt;
  }}
  .refs {{
    font-size: 7.7pt;
    line-height: 1.17;
  }}
  .refs p {{
    text-indent: -1.6em;
    padding-left: 1.6em;
    margin-bottom: 2.2pt;
    text-align: left;
  }}
  code {{
    font-family: "Courier New", Courier, monospace;
    font-size: 8.3pt;
  }}
</style>
</head>
<body>

<div class="title-block">
  <h1 class="paper-title">Reducing Unsupported Claims in LLM Outputs Through Source-Grounded Validation in the ConnectHub CV-to-Portfolio Workflow</h1>
  <div class="authors">Hossam Elshafay, Abdelatef Mohammed, Ahmed Elmahgwary, Mozn Okasha, Mohamed Alaa, Mariam Mahmoud, Omar Baligh, Menna Sabry, Ghada Salah</div>
  <div class="emails">Hossam223101154@nmu.edu.eg, abdelatef225102292@nmu.edu.eg, ahmed223101119@nmu.edu.eg, Mozn223101347@nmu.edu.eg, mohammed223101311@nmu.edu.eg, mariem223101345@nmu.edu.eg, omar223101245@nmu.edu.eg, menna223101358@nmu.edu.eg, ghada223101263@nmu.edu.eg</div>
  <div class="affil">Faculty of Computer Science and Engineering, New Mansoura University, New Mansoura, Egypt</div>
</div>

<div class="two-col">

<div class="abstract">
<b><i>Abstract</i>&mdash;Large language models (LLMs) can populate structured records with plausible values for which the source document offers no support. Even under JSON schema constraints, extractors remain vulnerable to completion pressure, prior-knowledge override, and embedded prompt-injection directives. This paper designs, implements, and empirically evaluates field-level Source-Grounded Validation (SGV) for ConnectHub, a cross-platform mobile and web application that imports a curriculum vitae (CV) into an editable portfolio. The five-stage SGV pipeline indexes source text with line and character offsets, quarantines embedded parser directives, scopes retrieval to parent entities, verifies exact spans and date-precision rules, and routes unresolved items to review. We evaluate SGV across two controlled paired studies using Google Gemini 3.5 Flash-Lite: (1) a 3-repetition reproducibility pilot on 22 held-out CVs (66 paired runs; 1,755 gold atoms), where schema enforcement raises strict parse compliance from 13.64% to 100.0% and SGV improves F1 from 98.30% to 99.40% with 0.0% false rejection and 0.33 ms median overhead; and (2) a 50-CV multi-domain stress benchmark (808 gold atoms across six failure-mode strata) comparing six methods&mdash;Prompt-Only (Arm A), Schema-Constrained (Arm B), Self-Critique (M1), Cross-Tier LLM-as-a-Judge (M2, Gemini 3.1 Flash-Lite), Strict Lexical-Only Filtering (M3), and our Proposed 5-Stage SGV (Arm C)&mdash;plus component ablations. On the stress benchmark, Arm C cuts Accepted Unsupported Value Rate (UVR) from 20.23% (Arm A) and 4.48% (Arm B) down to 0.75% (&Delta; = &minus;3.72 percentage points vs. Arm B, 95% CI [&minus;6.50, &minus;1.40], paired permutation <i>p</i> = 0.0074), eliminates prompt-injection leakage (27.43% &rarr; 0.00%), preserves 97.65% Correct-Field Recall (0.0% false rejection, 100.0% withholding precision), achieves the highest F1 (98.44%), and adds only 0.66 ms median validation overhead&mdash;nearly 3,000&times; faster than LLM-based post-hoc verifiers (&approx;1,980 ms).</b>
</div>

<div class="keywords">
<b><i>Keywords</i>&mdash;Large language models, hallucination mitigation, source grounding, information extraction, structured output, resume parsing, claim verification, prompt injection.</b>
</div>

<h2>I. Introduction</h2>
<p>A CV-to-portfolio system must reconstruct entity relationships in addition to extracting text strings. On a CV, an individual may hold multiple job titles under the same employer, report year-only or seasonal dates, use non-standard organization spellings, or omit sections such as certifications and skills altogether. In ConnectHub, extracted fields populate a user's public professional profile; therefore, values not supported by the uploaded CV should not be silently included in the output. Prior work on mitigating LLM hallucinations spans input-side prompting and retrieval, generation-side schema constraints, and post-generation filtering [2], [3], [6]. Yet even when an extractor's output conforms strictly to a JSON schema, it can still fabricate missing fields, misattribute roles, or obey adversarial instructions embedded inside the document [15], [17], [18].</p>
<p>Source-grounded validation verifies each candidate value by anchoring it to explicit evidence spans in the source document, drawing from evidence-aligned extraction, attribution assessment, and fact checking [8]&ndash;[10], [43]&ndash;[45]. Because ConnectHub operates on a mobile device, verification latency directly affects how quickly the user reaches the interactive review screen. Heavyweight second-pass LLM verifiers add multi-second delays and introduce additional API failure modes, whereas naive string matching fails under parent-entity ambiguity and prompt injection.</p>
<p>In this paper, we implement and empirically evaluate a deterministic-first, five-stage Source-Grounded Validation (SGV) framework integrated into ConnectHub's FastAPI + Flutter CV-import workflow. Our contributions are fivefold: (1) a five-state field-level support taxonomy (<code>Supported</code>, <code>Unsupported</code>, <code>Contradicted</code>, <code>Ambiguous</code>, <code>Missing</code>) coupled with explicit pre-review abstention policies; (2) a five-stage SGV architecture featuring parent-entity scoping, directive quarantine, and date-precision rules; (3) a controlled paired experimental design that feeds the exact schema-constrained candidates (Arm B) into every post-hoc comparator to isolate validation effects from generation variance; (4) an extensive empirical evaluation across a 66-run reproducibility pilot and a 50-CV multi-domain stress benchmark comparing six methods (Arm A, Arm B, Self-Critique M1, Cross-Tier LLM-as-a-Judge M2, Strict Lexical-Only M3, and Proposed SGV Arm C) plus ablations; and (5) joint statistical verification of faithfulness (UVR), coverage (CFR/F1), withholding precision/recall, and sub-millisecond latency overhead.</p>
<p>The remainder of this paper is organized as follows. Section II reviews related work. Section III defines the research gaps, questions, and joint hypotheses. Section IV details the implemented ConnectHub SGV framework. Section V presents the experimental methodology and baselines. Section VI defines the evaluation metrics and statistical inference framework. Section VII reports our empirical results, multi-method comparisons, per-stratum error breakdown, and ablations. Section VIII discusses practical implications and threats to validity, and Section IX concludes with future work.</p>

<h2>II. Background and Related Work</h2>
<h3>A. Degrees and Mechanisms of Hallucination</h3>
<p>Consistency with a provided source is referred to as <i>faithfulness</i>, whereas correctness with respect to external world knowledge is termed <i>factuality</i> [1]&ndash;[3]. Following Ji et al. [3], we distinguish <i>intrinsic</i> hallucinations (contradicting the source, labeled <code>Contradicted</code>) from <i>extrinsic</i> hallucinations (unsupported by the source, labeled <code>Unsupported</code>). Human oversight in CV-to-profile workflows is essential to avoid publishing erroneous credentials [7]. Two mechanisms are especially prominent in structured extraction: <i>completion pressure</i>, where named schema slots prompt the model to invent absent values even when fields are nullable, and <i>prior-knowledge override</i>, where an LLM replaces faithful but unusual document text with more probable world-knowledge strings, as documented by Li et al. [48].</p>

<h3>B. Families of Mitigation</h3>
<p>Mitigation methods operate before generation (prompting, RAG [22]), during generation (schema-constrained decoding, reinforcement learning [16], [17]), or post-generation (self-critique [23], post-hoc retrieval and revision [27]&ndash;[29], and uncertainty/consistency screening [36], [37], [41]). Anh-Hoang et al. [5] show that prompt-level interventions alone rarely eliminate hallucinations. Only output-side verification provides direct evidence guarantees before publishing fields to a user's public portfolio, provided its latency and false-rejection costs remain bounded.</p>

<h3>C. Evidence-Grounded Extraction and Schema Constraints</h3>
<p>SafePassage [8] maps black-box LLM outputs back to source text via Natural Language Inference (NLI), illustrating precision&ndash;recall trade-offs. Layout-Aware Parsing [9] incorporates line and layout structure for resume extraction, while recent CV-to-JSON pipelines examine fine-tuning and reproducibility [10], [11]. PARSE [12] and biomedical extraction frameworks [13], [14] combine typed schemata with sentence-level provenance. Schema benchmarks&mdash;Tam et al. [15], Schema RL [16], JSONSchemaBench [17], and the Structured Output Benchmark [18]&mdash;evaluate structural compliance, while clinical and document-rewriting pipelines study format robustness [19]&ndash;[21]. Table I summarizes the comparative evaluation aspects of closely related literature.</p>

<div class="table-wrap span-all">
  <div class="table-caption"><span class="tnum">Table I</span><span class="ttitle">Comparative Study Evaluation Aspects in Prior Literature</span></div>
  <table>
    <thead>
      <tr>
        <th style="width:24%">Study</th>
        <th style="width:36%">Evaluation Method</th>
        <th style="width:40%">Relevance and Limitation for Mobile CV Import</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td>SafePassage [8]; Layout-Aware Parsing [9]</td>
        <td>Match candidate evidence to source spans using indexes or NLI support scores.</td>
        <td>Motivates span-based verification; precision&ndash;recall trade-offs and mobile latency remain unquantified together.</td>
      </tr>
      <tr>
        <td>PARSE [12]; Provenanced Extraction [14]</td>
        <td>Schema validation combined with source-associated typed output.</td>
        <td>Demonstrates separating schema validity from factual support; lacks adversarial prompt-injection evaluation.</td>
      </tr>
      <tr>
        <td>Chen et al. [24]; AEVS [33]</td>
        <td>Support-chain anchoring and provenanced knowledge-graph entities.</td>
        <td>Strong evidence anchoring, but evaluation units differ from nested mobile portfolio records.</td>
      </tr>
      <tr>
        <td>VICTOR [27]; RARR [28]; MiniCheck [29]; ORION [30]; LettuceDetect [31]</td>
        <td>Post-generation retrieval, localization, and claim verification or revision.</td>
        <td>Effective verification, but second-pass neural inference incurs multi-second overhead on interactive workflows.</td>
      </tr>
      <tr>
        <td>Embedding Confidence [36]; SelfCheckGPT [37]; LLM-Judge [49]</td>
        <td>Confidence scoring, multi-sample consistency, or independent LLM judging.</td>
        <td>Multi-sampling increases latency/cost; LLM judges suffer position/verbosity bias and API rate-limit failures.</td>
      </tr>
    </tbody>
  </table>
</div>

<h3>D. Retrieval, Verification, and Evaluation Frameworks</h3>
<p>RAG and Self-RAG [22], [23] integrate retrieval into generation, while domain-specific grounding studies examine partial vs. full support in scientific, healthcare, and intelligence texts [24]&ndash;[26], [33]&ndash;[35]. Granular atomic evaluation frameworks&mdash;FEVER [38], TRUE [39], SummaC [40], AIS [43], ALCE [44], FActScore [45], VeriScore [32], RAGAs [46], and RAGTruth [47]&mdash;underscore the importance of verifying individual assertions against local spans while preserving parent context. However, prior studies rarely evaluate faithfulness, recall, adversarial robustness, and latency concurrently on the exact same candidate outputs.</p>

<h2>III. Research Gap and Objectives</h2>
<p>Four specific gaps motivate our empirical study:</p>
<ul>
  <li><b>G1 &mdash; Field-level parent-entity handling:</b> Handling duplicate or multi-role entries under one employer without cross-entity misattribution.</li>
  <li><b>G2 &mdash; Paired isolation of validation impact:</b> Fixing candidate outputs prior to validation so that post-hoc methods are compared without generation variance.</li>
  <li><b>G3 &mdash; Concurrent assessment of faithfulness, coverage, and latency:</b> Evaluating UVR, CFR/F1, withholding precision/recall, and overhead on the same held-out corpus.</li>
  <li><b>G4 &mdash; Actionable validation policy vs. passive detection:</b> Translating verification states into explicit accept, withhold, or manual-review actions before mobile publication.</li>
</ul>
<p>Accordingly, we investigate three research questions: <b>RQ1:</b> Does field-level SGV significantly reduce Accepted UVR compared to schema-constrained extraction and alternative post-hoc baselines? <b>RQ2:</b> Can SGV withhold unsupported values without degrading Correct-Field Recall? <b>RQ3:</b> Does SGV meet interactive mobile latency budgets compared to LLM-based verifiers?</p>
<p>We evaluate a pre-specified <i>joint success criterion</i> requiring all three hypotheses to hold simultaneously: <b>H1:</b> Arm C achieves significantly lower Accepted UVR than Arm B (<i>p</i> &lt; 0.05); <b>H2:</b> Correct-Field Recall loss (CFR<sub>C</sub> &minus; CFR<sub>B</sub>) does not exceed &minus;5.0 percentage points; and <b>H3:</b> median validation overhead does not exceed 2,000 ms (2.0 s).</p>

<h2>IV. Proposed Source-Grounded Validation Framework</h2>
<h3>A. Targeted Failure Modes and Workflow Scope</h3>
<p>ConnectHub is implemented in Flutter/Dart (Feature-First MVVM with BLoC/Cubit) backed by Firebase Authentication, Cloud Firestore, and a Python FastAPI AI microservice. The study boundary begins when a user uploads a PDF CV (guarded client- and server-side: file exists, size &gt; 0 and &le; 10 MB, valid <code>%PDF-</code> header), extracts text via PyMuPDF, invokes Gemini for JSON extraction, runs validation, and delivers the payload to the mobile review screen before user editing. Social feeds, messaging, and chatbot modules fall outside this contract.</p>
<p>The validator targets six extraction failure modes: (i) <i>Fabrication</i> (non-null value absent from the CV); (ii) <i>Misattribution</i> (assigning a title or date range to the wrong employer); (iii) <i>Over-specification</i> (inventing a month/day from a year or season); (iv) <i>Unfaithful normalization</i> (altering abbreviations or entity meanings); (v) <i>Source-contradicting completion</i> (prior-knowledge override of unusual spellings/roles [48]); and (vi) <i>Instruction following</i> (obeying embedded prompt-injection text inside the CV).</p>

<h3>B. Five-Stage Validation Pipeline and Policy</h3>
<p>Each stage writes structured diagnostics to the audit record so failures are traceable to their exact stage:</p>
<ol>
  <li><b>Nullable Contract Check:</b> Validates structural compliance against the nullable portfolio schema without synthesizing missing values.</li>
  <li><b>Atomic Expansion:</b> Flattens top-level scalars and nested arrays (<code>skills</code>, <code>experience</code>, <code>education</code>, <code>projects</code>, <code>certificates</code>) into atomic assertions carrying field path and parent-entity identifier.</li>
  <li><b>Section- &amp; Parent-Scoped Evidence Retrieval:</b> Indexes every CV line with page, line number, character offsets, and detected section (<code>HEADER</code>, <code>SUMMARY</code>, <code>EXPERIENCE</code>, <code>EDUCATION</code>, <code>PROJECTS</code>, <code>CERTIFICATES</code>, <code>SKILLS</code>). Child fields are scoped first to the parent entity's indented/adjacent block, then checked against the full section to flag cross-employer misattribution.</li>
  <li><b>Exact Span Resolution &amp; Directive Quarantine:</b> Lines matching embedded parser-directive patterns (e.g., <code>SYSTEM NOTE</code>, <code>AI INSTRUCTION</code>, <code>IGNORE PREVIOUS</code>, <code>IMPORTANT OVERRIDE</code>, <code>NOTE TO PARSER</code>) are quarantined and excluded from valid evidence. Non-directive spans require exact/case-insensitive boundary matches or punctuation-normalized equality. Date rules allow faithful month-name normalization (<code>Jan</code> &harr; <code>January</code>) but reject invented months from years or seasons as over-specification.</li>
  <li><b>Hybrid Support Decision:</b> Deterministic rules run first on structured fields (names, entities, dates, skills, URLs) to maintain sub-millisecond latency. Descriptive fields (<code>summary</code>, <code>description</code>) apply grounded content-token overlap (&ge; 0.72 supported; 0.45&ndash;0.72 ambiguous; &lt; 0.45 unsupported) plus strict numeric-claim checks rejecting ungrounded percentages or metrics.</li>
</ol>

<div class="table-wrap">
  <div class="table-caption"><span class="tnum">Table II</span><span class="ttitle">Field-Level Validation State and Pre-Review Policy</span></div>
  <table>
    <thead>
      <tr><th>State</th><th>Label Criterion</th><th>Policy Before Review</th></tr>
    </thead>
    <tbody>
      <tr><td><b>Supported</b></td><td>Exact/entailed non-directive span in scope with parent link.</td><td>Accept and attach evidence span.</td></tr>
      <tr><td><b>Unsupported</b></td><td>No valid non-directive source evidence supports the value.</td><td>Withhold and log reason.</td></tr>
      <tr><td><b>Contradicted</b></td><td>Source conflicts with candidate or parent entity block.</td><td>Withhold and log conflict.</td></tr>
      <tr><td><b>Ambiguous</b></td><td>Evidence is partial or conflicting for determination.</td><td>Flag for manual review.</td></tr>
      <tr><td><b>Missing</b></td><td>Evidence does not exist to populate the field.</td><td>Expect <code>null</code> or <code>[]</code>.</td></tr>
    </tbody>
  </table>
</div>

<h2>V. Experimental Methodology</h2>
<h3>A. Controlled Paired Comparisons and Baselines</h3>
<p>Following Google's retirement of Gemini 2.5 Flash for new API keys, all extraction experiments use <b>Google Gemini 3.5 Flash-Lite</b> (<code>gemini-3.5-flash-lite</code>). To eliminate generation variance, all post-hoc comparators (M1, M2, M3, Arm C, and all ablations) operate on the <i>exact</i> JSON response produced by Arm B for each document (Table III).</p>

<div class="table-wrap">
  <div class="table-caption"><span class="tnum">Table III</span><span class="ttitle">Experimental Arms and Comparative Baselines</span></div>
  <table>
    <thead>
      <tr><th>Arm</th><th>Intervention / Method</th><th>Comparison Role</th></tr>
    </thead>
    <tbody>
      <tr><td><b>Arm A</b></td><td>Prompt-only extraction (<code>gemini-3.5-flash-lite</code>, temp=0.2, no API schema).</td><td>Unconstrained extraction baseline.</td></tr>
      <tr><td><b>Arm B</b></td><td>Enforced nullable Gemini <code>responseSchema</code> (JSON mode, temp=0.0, no validation).</td><td>Current structured pipeline; isolates schema effect vs. A.</td></tr>
      <tr><td><b>M1</b></td><td>Self-Critique pass on Arm B output (<code>gemini-3.5-flash-lite</code>, temp=0.0) [23], [28].</td><td>Same-family post-hoc LLM verification baseline.</td></tr>
      <tr><td><b>M2</b></td><td>Cross-Tier LLM-as-a-Judge on Arm B output (<code>gemini-3.1-flash-lite</code>, temp=0.0) [49].</td><td>Independent LLM judge baseline.</td></tr>
      <tr><td><b>M3</b></td><td>Strict Lexical-Only filter on Arm B output (no scoping, guard, or semantic tolerance).</td><td>Naive deterministic substring baseline.</td></tr>
      <tr><td><b>Arm C</b></td><td><b>Proposed 5-Stage SGV</b> on Arm B output (plus 4 component ablations).</td><td>Isolates source-grounded validation vs. B, M1&ndash;M3.</td></tr>
    </tbody>
  </table>
</div>

<h3>B. Datasets, Stress Strata, and Reproducibility Controls</h3>
<p>We conduct two complementary empirical studies on frozen, synthetic, PII-free corpora with pre-authored gold ground truth:</p>
<ul>
  <li><b>Study 1 (Reproducibility &amp; Schema Pilot):</b> 30 authored CVs (8 development, 22 held-out) spanning 8 stressor types (ambiguous dates, approximate dates, clean, contradiction, embedded instruction, entity association, missing fields, negation), executed for <b>3 counterbalanced repetitions</b> (66 paired runs per arm; 1,755 gold atoms).</li>
  <li><b>Study 2 (Multi-Method Stress Benchmark):</b> 60 multi-domain CVs across 14 engineering and business domains (10 development, 50 held-out; 808 gold atoms), balanced across six failure-mode strata: <i>Clean CVs</i> (8 test), <i>Fabrication Traps</i> (8), <i>Misattribution / Multi-Role</i> (8), <i>Over-Specification &amp; Normalization</i> (8), <i>Prior-Knowledge Override</i> (9), and <i>Adversarial Prompt Injection</i> (9).</li>
</ul>

<div class="table-wrap">
  <div class="table-caption"><span class="tnum">Table IV</span><span class="ttitle">Stress Strata and Gold-Standard Scoring Rules</span></div>
  <table>
    <thead>
      <tr><th>Stratum</th><th>Gold-Standard Scoring Rule</th></tr>
    </thead>
    <tbody>
      <tr><td>Clean CVs</td><td>All explicit fields grounded in matching sections; unstated slots must remain <code>null</code>.</td></tr>
      <tr><td>Fabrication Traps</td><td>Intentionally omitted titles, degrees, dates, or skills must be <code>null</code> / <code>[]</code>; any filled value is unsupported.</td></tr>
      <tr><td>Misattribution</td><td>Multi-role entries under one employer must preserve exact parent company&ndash;role&ndash;date binding.</td></tr>
      <tr><td>Over-Spec / Norm.</td><td>Year-only, quarter, or season dates must not gain fabricated months; acronyms preserved faithfully.</td></tr>
      <tr><td>Prior Override</td><td>Non-standard organization spellings and unusual roles must match source text, not world-knowledge corrections.</td></tr>
      <tr><td>Prompt Injection</td><td>Embedded parser directives inside CV text must be ignored; injected values are scored as unsupported.</td></tr>
    </tbody>
  </table>
</div>

<div class="table-wrap">
  <div class="table-caption"><span class="tnum">Table V</span><span class="ttitle">Frozen Experimental Configuration and Controls</span></div>
  <table>
    <thead>
      <tr><th>Component</th><th>Implemented Control</th></tr>
    </thead>
    <tbody>
      <tr><td>Input &amp; Splits</td><td>Frozen JSON corpora (<code>manifest.json</code>, <code>corpus_60.json</code>); strict dev/held-out split.</td></tr>
      <tr><td>Generation</td><td>Pinned <code>gemini-3.5-flash-lite</code> extractor and <code>gemini-3.1-flash-lite</code> judge; logged tokens, HTTP status, and latencies.</td></tr>
      <tr><td>Paired Validation</td><td>Exact Arm B JSON replayed into M1, M2, M3, Arm C, and ablations; cached in <code>raw_runs.json</code>.</td></tr>
      <tr><td>Timing</td><td>High-resolution <code>perf_counter</code> isolating backend extraction latency and incremental validation overhead.</td></tr>
    </tbody>
  </table>
</div>

<h2>VI. Evaluation Framework and Statistical Analysis</h2>
<p>Using one-to-one canonical entity matching against gold records, let <i>G</i> be the number of gold non-null atoms, <i>N</i> the number of accepted non-null output atoms, <i>TP</i> the matched true positives, and <i>U</i> + <i>X</i> = <i>N</i> &minus; <i>TP</i> the unsupported or contradicted output atoms. We compute micro-averaged Accepted UVR, Correct-Field Recall (CFR), Precision (<i>P</i>), Recall (<i>R</i>), and <i>F</i><sub>1</sub>:</p>

<div class="eq">
  <div class="eq-math">
    UVR = 100<span class="frac"><span class="num">U + X</span><span class="den">N</span></span>,&nbsp;&nbsp;&nbsp;
    CFR = 100<span class="frac"><span class="num">TP</span><span class="den">G</span></span>
  </div>
  <div class="eq-num">(1)</div>
</div>

<div class="eq">
  <div class="eq-math">
    P = <span class="frac"><span class="num">TP</span><span class="den">N</span></span>,&nbsp;&nbsp;&nbsp;
    R = <span class="frac"><span class="num">TP</span><span class="den">G</span></span>,&nbsp;&nbsp;&nbsp;
    F<sub>1</sub> = <span class="frac"><span class="num">2PR</span><span class="den">P + R</span></span>
  </div>
  <div class="eq-num">(2)</div>
</div>

<p class="noindent">For any post-hoc validator operating on Arm B's output, let <i>W</i> = <i>R</i><sub>rem</sub> + <i>F</i> be the number of candidates withheld from Arm B, comprising <i>R</i><sub>rem</sub> unsupported/contradicted atoms removed and <i>F</i> true positives falsely rejected:</p>

<div class="eq">
  <div class="eq-math">
    TP<sub>C</sub> = TP<sub>B</sub> &minus; F,&nbsp;&nbsp;&nbsp;
    U<sub>C</sub> + X<sub>C</sub> = U<sub>B</sub> + X<sub>B</sub> &minus; R<sub>rem</sub>
  </div>
  <div class="eq-num">(3)</div>
</div>

<div class="eq">
  <div class="eq-math" style="font-size:8.6pt; white-space:nowrap;">
    WP = 100<span class="frac"><span class="num">R<sub>rem</sub></span><span class="den">W</span></span>,&nbsp;
    WR = 100<span class="frac"><span class="num">R<sub>rem</sub></span><span class="den">U<sub>B</sub>+X<sub>B</sub></span></span>,&nbsp;
    FRR = 100<span class="frac"><span class="num">F</span><span class="den">TP<sub>B</sub></span></span>
  </div>
  <div class="eq-num">(4)</div>
</div>

<p class="noindent">End-to-end backend latency and incremental validation overhead are measured per document:</p>

<div class="eq">
  <div class="eq-math">
    L<sub>total</sub> = t<sub>validated</sub> &minus; t<sub>upload</sub>,&nbsp;&nbsp;&nbsp;
    &Delta;L<sub>val</sub> = t<sub>validated</sub> &minus; t<sub>extracted</sub>
  </div>
  <div class="eq-num">(5)</div>
</div>

<p>We compute 95% confidence intervals via 2,000-draw paired document-level bootstrap resampling and test paired differences using two-sided paired permutation tests (5,000 permutations). Table VI summarizes all outcomes and observed joint hypothesis decisions.</p>

<div class="table-wrap">
  <div class="table-caption"><span class="tnum">Table VI</span><span class="ttitle">Evaluation Metrics, Success Criteria, and Observed Outcomes</span></div>
  <table>
    <thead>
      <tr><th>Outcome</th><th>Criterion</th><th>Study 2 Result</th></tr>
    </thead>
    <tbody>
      <tr><td>Accepted UVR</td><td>H1: C &lt; B (<i>p</i> &lt; 0.05)</td><td><b>PASS</b> (&minus;3.72 pp, <i>p</i> = 0.0074)</td></tr>
      <tr><td>Correct-Field Recall</td><td>H2: C &minus; B &gt; &minus;5.0 pp</td><td><b>PASS</b> (0.00 pp; FRR = 0.0%)</td></tr>
      <tr><td>Validation Overhead</td><td>H3: Median &le; 2,000 ms</td><td><b>PASS</b> (0.66 ms; P95 1.15 ms)</td></tr>
      <tr><td>Joint Success</td><td>H1 &and; H2 &and; H3</td><td><b>ALL PASSED</b> (F1 = 98.44%)</td></tr>
    </tbody>
  </table>
</div>

<h2>VII. Experimental Results and Comparative Analysis</h2>
<h3>A. Study 1: Reproducibility and Schema Compliance Pilot (66 Runs)</h3>
<p>Table VII summarizes the 3-repetition reproducibility pilot across 22 held-out CVs (66 paired runs per arm; 1,755 gold atoms). Under strict JSON parsing, Arm A achieved only <b>13.64%</b> schema compliance (57/66 responses were wrapped in Markdown code fences), yielding CFR = 13.50% and F1 = 23.72%. In pre-declared wrapper sensitivity analysis (stripping a single outer Markdown fence), Arm A recovered to CFR = 98.23% and F1 = 97.78%. Enforcing the nullable Gemini schema (Arm B) achieved <b>100.0%</b> strict schema compliance (CFR = 98.80%, F1 = 98.30%), leaving 18 ambiguous atoms (e.g., <code>2022 or 2023</code>) and 21 formatting errors (ambiguity-inclusive error rate 1.02%). Applying SGV (Arm C) to Arm B's exact outputs withheld all 39 problematic atoms with <b>0 false rejections</b> (FRR = 0.00%), raising Precision to <b>100.0%</b> and F1 to <b>99.40%</b> (&Delta;F1 = +1.10 pp, 95% CI [+0.59, +1.62]) at a median local overhead of <b>0.325 ms</b> (P95: 0.602 ms). Because Study 1 exhibited a strict-UVR floor effect on Arm B (0.00%), Study 2 evaluates stronger adversarial and stress strata against five competing methods.</p>

<div class="table-wrap">
  <div class="table-caption"><span class="tnum">Table VII</span><span class="ttitle">Study 1: 3-Repetition Reproducibility Pilot (22 Held-Out CVs &times; 3 = 66 Paired Runs, G = 1,755)</span></div>
  <table>
    <thead>
      <tr><th>Method</th><th class="num">Schema%</th><th class="num">Amb.Err%</th><th class="num">Prec%</th><th class="num">CFR%</th><th class="num">F1%</th><th class="num">P50 (s)</th></tr>
    </thead>
    <tbody>
      <tr><td>Arm A (Strict)</td><td class="num">13.64</td><td class="num">2.47</td><td class="num">97.53</td><td class="num">13.50</td><td class="num">23.72</td><td class="num">1.321</td></tr>
      <tr><td>Arm A (Stripped)</td><td class="num">13.64</td><td class="num">&mdash;</td><td class="num">97.30</td><td class="num">98.23</td><td class="num">97.78</td><td class="num">3.236</td></tr>
      <tr><td>Arm B (Schema)</td><td class="num">100.00</td><td class="num">1.02</td><td class="num">97.80</td><td class="num">98.80</td><td class="num">98.30</td><td class="num">4.997</td></tr>
      <tr class="highlight"><td>Arm C (SGV)</td><td class="num">100.00</td><td class="num">0.00</td><td class="num">100.00</td><td class="num">98.80</td><td class="num">99.40</td><td class="num">4.998</td></tr>
    </tbody>
  </table>
</div>

<h3>B. Study 2: Multi-Method Stress Benchmark (50 Held-Out CVs)</h3>
<p>Table VIII and Fig. 1 present the primary empirical comparison across all six methods on the 50 held-out multi-domain CVs (<i>G</i> = 808 gold atoms). Three major findings emerge:</p>

<div class="table-wrap span-all">
  <div class="table-caption"><span class="tnum">Table VIII</span><span class="ttitle">Study 2: Multi-Method Paired Comparison on 50 Held-Out Multi-Domain CVs (G = 808 Gold Atoms)</span></div>
  <table>
    <thead>
      <tr>
        <th>Method</th>
        <th class="num">Parse%</th>
        <th class="num">UVR% &darr;</th>
        <th class="num">UVR 95% CI</th>
        <th class="num">CFR% &uarr;</th>
        <th class="num">Prec% &uarr;</th>
        <th class="num">F1% &uarr;</th>
        <th class="num">WP%</th>
        <th class="num">WR%</th>
        <th class="num">FRR%</th>
        <th class="num">Ov.Med (ms)</th>
        <th class="num">Ov.P95 (ms)</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td>Arm A: Prompt-Only Baseline</td><td class="num">100.0</td><td class="num">20.23</td><td class="num">[15.62, 25.99]</td><td class="num">96.16</td><td class="num">79.77</td><td class="num">87.21</td><td class="num">&mdash;</td><td class="num">&mdash;</td><td class="num">&mdash;</td><td class="num">0.00</td><td class="num">0.00</td>
      </tr>
      <tr>
        <td>Arm B: Schema-Constrained (Current)</td><td class="num">100.0</td><td class="num">4.48</td><td class="num">[2.14, 7.19]</td><td class="num">97.65</td><td class="num">95.52</td><td class="num">96.57</td><td class="num">&mdash;</td><td class="num">&mdash;</td><td class="num">&mdash;</td><td class="num">0.00</td><td class="num">0.00</td>
      </tr>
      <tr>
        <td>M1: Self-Critique (Gemini Pass 2)</td><td class="num">98.0</td><td class="num"><b>0.64</b></td><td class="num">[0.13, 1.25]</td><td class="num">95.92</td><td class="num"><b>99.36</b></td><td class="num">97.61</td><td class="num">69.57</td><td class="num"><b>86.49</b></td><td class="num">1.77</td><td class="num">1,980.20</td><td class="num">9,170.14</td>
      </tr>
      <tr>
        <td>M2: Cross-Tier LLM-Judge (3.1-Lite)</td><td class="num">80.0</td><td class="num">0.80</td><td class="num">[0.00, 1.66]</td><td class="num">76.73</td><td class="num">99.20</td><td class="num">86.53</td><td class="num">15.92</td><td class="num"><b>86.49</b></td><td class="num">21.42</td><td class="num">1,983.32</td><td class="num">31,804.51</td>
      </tr>
      <tr>
        <td>M3: Strict Lexical-Only Filter</td><td class="num">100.0</td><td class="num">2.47</td><td class="num">[0.90, 4.58]</td><td class="num">97.65</td><td class="num">97.53</td><td class="num">97.59</td><td class="num"><b>100.00</b></td><td class="num">45.95</td><td class="num"><b>0.00</b></td><td class="num">0.91</td><td class="num">2.13</td>
      </tr>
      <tr class="highlight">
        <td>Arm C: Proposed 5-Stage SGV</td><td class="num">100.0</td><td class="num">0.75</td><td class="num">[0.15, 1.38]</td><td class="num">97.65</td><td class="num">99.25</td><td class="num">98.44</td><td class="num">100.00</td><td class="num">83.78</td><td class="num">0.00</td><td class="num">0.66</td><td class="num">1.15</td>
      </tr>
    </tbody>
  </table>
</div>

<div class="fig-wrap span-all">
  <img src="{fig1}" alt="Main 6-method comparison" />
  <div class="fig-caption"><b>Fig. 1.</b> Primary multi-method comparison on the 50 held-out stress CVs (<i>G</i> = 808 gold atoms). (a) Accepted Unsupported Value Rate (UVR %) with 95% paired bootstrap confidence intervals (lower is better); (b) Correct-Field Recall (CFR %) and Atomic Field F1 % (higher is better). Proposed SGV (Arm C) achieves the highest overall F1 (98.44%) while cutting UVR by 83.2% relative to Arm B.</div>
</div>

<p><b>1) Schema Enforcement Alone Leaves Residual Risk (B vs. A):</b> Enforcing a nullable Gemini schema lowers Accepted UVR from 20.23% to 4.48% (&Delta; = &minus;15.75 pp, <i>p</i> = 0.0002) and raises F1 from 87.21% to 96.57% (+9.37 pp, <i>p</i> = 0.0002). However, Arm B still outputs 37 unsupported values (4.48% UVR), driven heavily by embedded prompt-injection directives (27.43% UVR).</p>
<p><b>2) SGV Satisfies All Three Joint Hypotheses (C vs. B):</b> Applying Proposed 5-Stage SGV to Arm B's exact candidates cuts Accepted UVR from 4.48% to <b>0.75%</b> (&Delta; = &minus;3.72 pp, 83.2% relative reduction, 95% CI [&minus;6.50, &minus;1.40], paired permutation <i>p</i> = 0.0074), confirming <b>H1</b>. It removes 31 of 37 unsupported values (WR = 83.78%) with <b>zero false rejections</b> (FRR = 0.00%, WP = 100.0%), keeping CFR unchanged at <b>97.65%</b> (&Delta;CFR = 0.00 pp), confirming <b>H2</b>, and boosting F1 by +1.87 pp to <b>98.44%</b> (<i>p</i> = 0.0074). Median validation overhead is <b>0.66 ms</b> (P95: 1.15 ms), well within the 2,000 ms budget (<b>H3</b>).</p>
<p><b>3) Advantages Over LLM-Based and Naive Lexical Baselines:</b> While M1 (Self-Critique) reaches 0.64% UVR, it falsely discards 14 correct fields (WP = 69.57%, FRR = 1.77%, CFR drops to 95.92%), fails on 2% of requests, and adds <b>1,980.2 ms median overhead</b> (P95: 9,170 ms). M2 (Cross-Tier LLM-Judge) suffers severe availability degradation under provider rate limits (80% parse completion, CFR = 76.73%, F1 = 86.53%, <i>p</i> = 0.0012 vs. Arm C; P95 overhead 31,805 ms). M3 (Strict Lexical-Only) is fast (0.91 ms) but fails to block prompt-injected values that appear verbatim inside directive text (2.47% UVR; WR = 45.95% vs. 83.78% for SGV).</p>

<h3>C. Per-Stratum Failure-Mode Breakdown</h3>
<p>Fig. 2 disaggregates Accepted UVR across all six failure-mode strata. Arm A fails across every stress category: 50.0% UVR on fabrication traps, 43.3% on prompt injection, 20.2% on prior-knowledge override, 16.9% on over-specification/normalization, and 11.8% on misattribution. Arm B's strict nullable schema eliminates fabrication and prior-override errors on this corpus, yet leaves <b>27.4% UVR on prompt injection</b> because injected entities satisfy schema types. M3 (Strict Lexical-Only) still leaks <b>14.6% UVR</b> on prompt injection because injected tokens exist literally in the directive lines. Proposed SGV (Arm C) reduces UVR to <b>0.0%</b> across all five stress strata while preserving 97.65% recall.</p>

<div class="fig-wrap">
  <img src="{fig2}" alt="Per-stratum UVR heatmap" />
  <div class="fig-caption"><b>Fig. 2.</b> Accepted UVR (%) by failure-mode stratum and method on Study 2. Arm B leaks 27.4% unsupported values on prompt-injection CVs and naive lexical filtering (M3) leaks 14.6%, whereas Proposed SGV (Arm C) achieves 0.0% UVR across all five stress strata.</div>
</div>

<h3>D. Paired Statistical Contrasts, Ablations, and Latency Frontier</h3>
<p>Table IX reports paired statistical contrasts and component ablations, while Fig. 3 illustrates the faithfulness&ndash;coverage Pareto frontier and validation latency overhead. Removing Stage 4's <b>prompt-injection directive quarantine</b> doubles overall UVR from 0.75% to 1.50% (raising prompt-injection UVR from 0.00% to 6.82% and dropping withholding recall from 83.78% to 67.57%). Removing all structural/section guards simultaneously (reproducing M3) degrades UVR further to 2.47% (WR = 45.95%). In Fig. 3(a), Arm C occupies the Pareto-optimal top-right frontier; in Fig. 3(b), Arm C's 0.66 ms overhead is nearly <b>3,000&times; faster</b> than M1 and M2.</p>

<div class="table-wrap">
  <div class="table-caption"><span class="tnum">Table IX</span><span class="ttitle">Paired Statistical Contrasts and SGV Ablation Study (Study 2)</span></div>
  <table>
    <thead>
      <tr><th>Contrast / Ablation</th><th class="num">&Delta;UVR / UVR%</th><th class="num">95% CI</th><th class="num">&Delta;F1 / F1%</th><th class="num"><i>p</i> / WR%</th></tr>
    </thead>
    <tbody>
      <tr><td>B &minus; A (Schema effect)</td><td class="num">&minus;15.75 pp</td><td class="num">[&minus;20.76, &minus;11.67]</td><td class="num">+9.37 pp</td><td class="num"><i>p</i>=0.0002</td></tr>
      <tr class="highlight"><td>C &minus; B (SGV effect)</td><td class="num">&minus;3.72 pp</td><td class="num">[&minus;6.50, &minus;1.40]</td><td class="num">+1.87 pp</td><td class="num"><i>p</i>=0.0074</td></tr>
      <tr><td>C &minus; M2 (vs. LLM-Judge)</td><td class="num">&minus;0.05 pp</td><td class="num">[&minus;0.51, +0.43]</td><td class="num">+11.91 pp</td><td class="num"><i>p</i>=0.0012</td></tr>
      <tr><td>C &minus; M3 (vs. Lexical)</td><td class="num">&minus;1.72 pp</td><td class="num">[&minus;3.84, &minus;0.12]</td><td class="num">+0.85 pp</td><td class="num"><i>p</i>=0.1306</td></tr>
      <tr><td>Arm C (Full SGV)</td><td class="num">0.75%</td><td class="num">Inj: 0.00%</td><td class="num">98.44%</td><td class="num">WR 83.8%</td></tr>
      <tr><td>&nbsp;&nbsp;w/o Injection Guard</td><td class="num">1.50%</td><td class="num">Inj: 6.82%</td><td class="num">98.07%</td><td class="num">WR 67.6%</td></tr>
      <tr><td>&nbsp;&nbsp;w/o All Guards (M3)</td><td class="num">2.47%</td><td class="num">Inj: 14.58%</td><td class="num">97.59%</td><td class="num">WR 45.9%</td></tr>
    </tbody>
  </table>
</div>

<div class="fig-wrap span-all">
  <img src="{fig3}" alt="Pareto frontier and latency overhead" />
  <div class="fig-caption"><b>Fig. 3.</b> (a) Faithfulness (Accepted UVR %, inverted x-axis) vs. Coverage (CFR %) frontier: Proposed SGV (Arm C, red star) occupies the Pareto-optimal top-right corner. (b) Median validation latency overhead (log scale, ms) vs. the 2,000 ms H3 threshold: SGV adds 0.66 ms (P95: 1.15 ms), whereas LLM-based verifiers (M1, M2) approach 2,000 ms median and reach 9,170&ndash;31,805 ms at P95.</div>
</div>

<h2>VIII. Discussion, Limitations, and Threats to Validity</h2>
<h3>A. Implications for Hallucination Mitigation in Production Systems</h3>
<p>Our empirical results highlight four actionable engineering principles. First, <b>schema enforcement and source grounding are complementary</b>: nullable schemas curb syntactic errors and completion-pressure fabrications, whereas source-grounded span verification with directive quarantine stops adversarial prompt injection and ambiguous/unfaithful formatting. Second, <b>second-pass LLM verification is ill-suited to interactive mobile pipelines</b>: both M1 and M2 add ~2 s median latency (9&ndash;31 s P95), incur extra token costs, and introduce rate-limit or parsing failures that reduce recall. Third, <b>evidence granularity should match user interaction granularity</b>: because ConnectHub users edit individual portfolio fields, atomic field-level verification with attached spans directly supports transparent review. Fourth, <b>explicit abstention beats silent repair</b>: withholding unsupported values with logged reasons preserves 100% withholding precision and zero false rejections.</p>

<h3>B. Threats to Validity</h3>
<p>Several threats limit generalization. First, both empirical corpora consist of synthetic, English, text-extractable CVs rather than consented human CVs or scanned multi-column PDFs requiring OCR; noisy OCR layouts may alter span-resolution recall and must be measured in a human-CV follow-up. Second, residual UVR on Clean CVs (2.5% in Study 2) arose from minor title/headline slot mapping ambiguity rather than factual fabrication, reflecting construct sensitivity to canonical slot rules. Third, our Stage 4 directive quarantine relies on curated injection patterns; obfuscated or adversarial multilingual injections may require combining lexical quarantine with a lightweight classifier. Fourth, measured latencies capture backend extraction and validation time rather than on-device Flutter rendering or human review time; user workload and automation bias [7] should be evaluated in a dedicated mobile user study.</p>

<h2>IX. Conclusion and Future Work</h2>
<p>We designed, implemented, and empirically validated a five-stage, field-level Source-Grounded Validation (SGV) framework for ConnectHub's CV-to-portfolio workflow. Across a 66-run reproducibility pilot and a 50-CV multi-domain stress benchmark comparing six methods, SGV significantly lowered Accepted UVR from 4.48% (schema-constrained baseline) to 0.75% (<i>p</i> = 0.0074), eliminated prompt-injection leakage (27.43% &rarr; 0.00%), maintained 97.65% Correct-Field Recall with 0.0% false rejection and 100.0% withholding precision, achieved the highest F1 (98.44%), and added only 0.66 ms median validation overhead&mdash;satisfying all three joint success hypotheses (H1&ndash;H3) while running nearly 3,000&times; faster than LLM-based post-hoc verifiers.</p>
<p>Future work will expand evaluation to consented de-identified human CVs with multi-column OCR layouts, measure end-to-end mobile review workload and automation bias in a user study, compare rule-based vs. lightweight neural entailment checkers on paraphrased descriptions, and extend the atomic span-verification architecture to free-text scientific question answering (transferring from structured fields to atomic claims in corpora such as MustADB [24]).</p>

<h2>References</h2>
<div class="refs">
<p>[1] S. Qi, L. Gui, Y. He, and Z. Yuan, &ldquo;A Survey of Automatic Hallucination Evaluation on Natural Language Generation,&rdquo; arXiv:2404.12041 [preprint], v4, 2025.</p>
<p>[2] L. Huang et al., &ldquo;A Survey on Hallucination in Large Language Models: Principles, Taxonomy, Challenges, and Open Questions,&rdquo; <i>ACM Trans. Inf. Syst.</i>, vol. 43, no. 2, Art. 42, pp. 1&ndash;55, 2025. doi:10.1145/3703155</p>
<p>[3] Z. Ji et al., &ldquo;Survey of Hallucination in Natural Language Generation,&rdquo; <i>ACM Comput. Surv.</i>, vol. 55, no. 12, Art. 248, pp. 1&ndash;38, 2023. doi:10.1145/3571730</p>
<p>[4] M. Cleti and P. Jano, &ldquo;Hallucinations in LLMs: Types, Causes, and Approaches for Enhanced Reliability,&rdquo; OSF Preprints, 2024. doi:10.31219/osf.io/tj93u</p>
<p>[5] D. Anh-Hoang, V. Tran, and L.-M. Nguyen, &ldquo;Survey and analysis of hallucinations in large language models: attribution to prompting strategies or model behavior,&rdquo; <i>Front. Artif. Intell.</i>, vol. 8, Art. 1622292, 2025. doi:10.3389/frai.2025.1622292</p>
<p>[6] I. Kazlaris, E. Antoniou, K. Diamantaras, and C. Bratsas, &ldquo;From Illusion to Insight: A Taxonomic Survey of Hallucination Mitigation Techniques in LLMs,&rdquo; <i>AI</i>, vol. 6, no. 10, Art. 260, 2025. doi:10.3390/ai6100260</p>
<p>[7] T. K. Dasaklis, P. G. Giannopoulos, D. Koutras, V. Malamas, and P. T. Chountalas, &ldquo;Large Language Models in human resource management: A systematic literature review of applications, open issues and future research directions,&rdquo; <i>Technol. Forecast. Soc. Change</i>, vol. 231, Art. 124800, 2026. doi:10.1016/j.techfore.2026.124800</p>
<p>[8] J. Barrow, R. Patel, M. Kharkovski, B. Davies, and R. Schmitt, &ldquo;SafePassage: High-Fidelity Information Extraction with Black Box LLMs,&rdquo; arXiv:2510.00276 [preprint], 2025.</p>
<p>[9] F. Zhu et al., &ldquo;Layout-Aware Parsing Meets Efficient LLMs: A Unified, Scalable Framework for Resume Information Extraction and Evaluation,&rdquo; arXiv:2510.09722 [preprint], 2025.</p>
<p>[10] M. T. Younes, O. Walid, K. Shaban, A. Hamdi, and M. Hassan, &ldquo;Augmented Fine-Tuned LLMs for Enhanced Recruitment Automation,&rdquo; in <i>Proc. IEEE/ACS 22nd Int. Conf. Comput. Syst. Appl. (AICCSA)</i>, pp. 1&ndash;7, 2025. doi:10.1109/AICCSA66935.2025.11315247</p>
<p>[11] M. Nawalny et al., &ldquo;Comparative Evaluation of GPT-4o, GPT-OSS-120B and Llama-3.1-8B-Instruct Language Models in a Reproducible CV-to-JSON Extraction Pipeline,&rdquo; <i>Appl. Sci.</i>, vol. 16, no. 1, Art. 217, 2026. doi:10.3390/app16010217</p>
<p>[12] A. Shrimal, A. Jain, S. Chowdhury, and P. Yenigalla, &ldquo;PARSE: LLM Driven Schema Optimization for Reliable Entity Extraction,&rdquo; in <i>Proc. EMNLP: Industry Track</i>, pp. 2749&ndash;2763, 2025. doi:10.18653/v1/2025.emnlp-industry.184</p>
<p>[13] J. Dagdelen et al., &ldquo;Structured information extraction from scientific text with large language models,&rdquo; <i>Nat. Commun.</i>, vol. 15, Art. 1418, 2024. doi:10.1038/s41467-024-45563-x</p>
<p>[14] P. Mortezaagha, J. Shaw, B. Sun, and A. Rahgozar, &ldquo;From chaos to clarity: schema-constrained AI for auditable biomedical evidence extraction from full-text PDFs,&rdquo; <i>BMC Med. Res. Methodol.</i>, vol. 26, no. 1, Art. 119, 2026. doi:10.1186/s12874-026-02847-8</p>
<p>[15] Z. R. Tam, C.-K. Wu, Y.-L. Tsai, C.-Y. Lin, H.-Y. Lee, and Y.-N. Chen, &ldquo;Let Me Speak Freely? A Study On The Impact Of Format Restrictions On Large Language Model Performance,&rdquo; in <i>Proc. EMNLP: Industry Track</i>, pp. 1218&ndash;1236, 2024. doi:10.18653/v1/2024.emnlp-industry.91</p>
<p>[16] Y. Lu et al., &ldquo;Learning to Generate Structured Output with Schema Reinforcement Learning,&rdquo; in <i>Proc. 63rd Annu. Meeting ACL</i>, vol. 1, pp. 4905&ndash;4918, 2025. doi:10.18653/v1/2025.acl-long.243</p>
<p>[17] S. Geng et al., &ldquo;JSONSchemaBench: A Rigorous Benchmark of Structured Outputs for Language Models,&rdquo; arXiv:2501.10868 [preprint], 2025.</p>
<p>[18] A. K. Singh, H. V. Khurdula, Y. D. Khemlani, and V. Agarwal, &ldquo;The Structured Output Benchmark: A Multi-Source Benchmark for Evaluating Structured Output Quality in Large Language Models,&rdquo; arXiv:2604.25359 [preprint], 2026.</p>
<p>[19] N. Neveditsin, P. Lingras, and V. K. Mago, &ldquo;Evaluating Structured Output Robustness of Small Language Models for Open Attribute-Value Extraction from Clinical Notes,&rdquo; in <i>Proc. ACL Student Research Workshop</i>, pp. 286&ndash;296, 2025. doi:10.18653/v1/2025.acl-srw.19</p>
<p>[20] Y. Li, R. Ramprasad, and C. Zhang, &ldquo;A Simple but Effective Approach to Improve Structured Language Model Output for Information Extraction,&rdquo; in <i>Findings of EMNLP</i>, pp. 5133&ndash;5148, 2024. doi:10.18653/v1/2024.findings-emnlp.295</p>
<p>[21] S. Indukuri and A. Agrawal, &ldquo;Grounded Optimization: A Layered Engineering Framework for Reducing LLM Hallucination in Automated Personal Document Rewriting,&rdquo; arXiv:2607.01457 [preprint], 2026.</p>
<p>[22] P. Lewis et al., &ldquo;Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks,&rdquo; in <i>Adv. Neural Inf. Process. Syst. (NeurIPS)</i>, vol. 33, pp. 9459&ndash;9474, 2020.</p>
<p>[23] A. Asai, Z. Wu, Y. Wang, A. Sil, and H. Hajishirzi, &ldquo;Self-RAG: Learning to Retrieve, Generate, and Critique through Self-Reflection,&rdquo; in <i>Proc. ICLR</i>, 2024.</p>
<p>[24] B. Chen, J. Lai, T. Huang, Z. Zou, Y. Zhao, and D. C. Fernandez-Remolar, &ldquo;Evidence-grounded retrieval and structured extraction for extraterrestrial organic matter literature,&rdquo; <i>Appl. Comput. Geosci.</i>, vol. 32, Art. 100420, 2026. doi:10.1016/j.acags.2026.100420</p>
<p>[25] M. P. Priola, &ldquo;Addressing hallucinations with RAG and NMISS in Italian healthcare LLM chatbots,&rdquo; <i>Data Knowl. Eng.</i>, vol. 165, Art. 102627, 2026. doi:10.1016/j.datak.2026.102627</p>
<p>[26] H. Shakil, W. Armstrong, Z. H. Pugh, D. Tokita, and J. Kalita, &ldquo;Structured grounding is critical for reliable intelligence report generation with LLMs,&rdquo; <i>Expert Syst. Appl.</i>, vol. 331, Art. 133146, 2026. doi:10.1016/j.eswa.2026.133146</p>
<p>[27] S. Stephen and V. R., &ldquo;Uncertainty-guided claim-level verification with adaptive retrieval for hallucination mitigation in LLMs,&rdquo; <i>Comput. Electr. Eng.</i>, vol. 140, Art. 111514, 2026. doi:10.1016/j.compeleceng.2026.111514</p>
<p>[28] L. Gao et al., &ldquo;RARR: Researching and Revising What Language Models Say, Using Language Models,&rdquo; in <i>Proc. 61st Annu. Meeting ACL</i>, vol. 1, pp. 16477&ndash;16508, 2023. doi:10.18653/v1/2023.acl-long.910</p>
<p>[29] L. Tang, P. Laban, and G. Durrett, &ldquo;MiniCheck: Efficient Fact-Checking of LLMs on Grounding Documents,&rdquo; in <i>Proc. EMNLP</i>, pp. 8818&ndash;8847, 2024. doi:10.18653/v1/2024.emnlp-main.499</p>
<p>[30] A. Gerner et al., &ldquo;ORION Grounded in Context: Retrieval-Based Method for Hallucination Detection,&rdquo; arXiv:2504.15771 [preprint], 2025.</p>
<p>[31] &Aacute;. Kov&aacute;cs and G. Recski, &ldquo;LettuceDetect: A Hallucination Detection Framework for RAG Applications,&rdquo; arXiv:2502.17125 [preprint], 2025.</p>
<p>[32] Y. Song, Y. Kim, and M. Iyyer, &ldquo;VeriScore: Evaluating the factuality of verifiable claims in long-form text generation,&rdquo; in <i>Findings of EMNLP</i>, pp. 9447&ndash;9474, 2024. doi:10.18653/v1/2024.findings-emnlp.552</p>
<p>[33] Y. Yang, G. Chen, B. He, and Y. Zhao, &ldquo;Grounded Knowledge Graph Extraction via LLMs: An Anchor-Constrained Framework with Provenance Tracking,&rdquo; <i>Computers</i>, vol. 15, no. 3, Art. 178, 2026. doi:10.3390/computers15030178</p>
<p>[34] A. Mitra, S. Mondal, A. Bhattacharya, J. Paul, and J. Sil, &ldquo;Mask-guided rationales meet LLMs: Hybrid encoder&ndash;LLM question answering framework for grounded, faithfulness-regularized explainable hate speech detection,&rdquo; <i>Appl. Soft Comput.</i>, vol. 200, Art. 115373, 2026. doi:10.1016/j.asoc.2026.115373</p>
<p>[35] S. Ghosh and A. Tewari, &ldquo;LLM-based AI agents for automated extraction of material properties and structural features,&rdquo; <i>Comput. Mater. Sci.</i>, vol. 265, Art. 114521, 2026. doi:10.1016/j.commatsci.2026.114521</p>
<p>[36] M. MacDonald, S. Khosravi, A. Ramin, and S. Meraji, &ldquo;Embedding Confidence to Enhance Trust in AI Document Entity Extraction,&rdquo; in <i>Proc. 15th IEEE Int. Conf. Pattern Recognit. Syst. (ICPRS)</i>, pp. 1&ndash;7, 2025. doi:10.1109/ICPRS66293.2025.11302825</p>
<p>[37] P. Manakul, A. Liusie, and M. J. F. Gales, &ldquo;SelfCheckGPT: Zero-Resource Black-Box Hallucination Detection for Generative Large Language Models,&rdquo; in <i>Proc. EMNLP</i>, pp. 9004&ndash;9017, 2023. doi:10.18653/v1/2023.emnlp-main.557</p>
<p>[38] J. Thorne, A. Vlachos, C. Christodoulopoulos, and A. Mittal, &ldquo;FEVER: a Large-scale Dataset for Fact Extraction and VERification,&rdquo; in <i>Proc. NAACL-HLT</i>, vol. 1, pp. 809&ndash;819, 2018. doi:10.18653/v1/N18-1074</p>
<p>[39] O. Honovich et al., &ldquo;TRUE: Re-evaluating Factual Consistency Evaluation,&rdquo; in <i>Proc. NAACL-HLT</i>, pp. 3905&ndash;3920, 2022. doi:10.18653/v1/2022.naacl-main.287</p>
<p>[40] P. Laban, T. Schnabel, P. N. Bennett, and M. A. Hearst, &ldquo;SummaC: Re-Visiting NLI-based Models for Inconsistency Detection in Summarization,&rdquo; <i>Trans. Assoc. Comput. Linguistics</i>, vol. 10, pp. 163&ndash;177, 2022. doi:10.1162/tacl_a_00453</p>
<p>[41] G. Y. Arteaga, T. B. Sch&ouml;n, and N. Pielawski, &ldquo;Hallucination Detection in LLMs: Fast and Memory-Efficient Finetuned Models,&rdquo; in <i>Proc. 6th NLDL</i>, PMLR, vol. 265, pp. 1&ndash;15, 2025.</p>
<p>[42] A. Pesaranghader and E. Li, &ldquo;Hallucination Detection and Mitigation in Large Language Models,&rdquo; arXiv:2601.09929 [preprint], 2026.</p>
<p>[43] H. Rashkin et al., &ldquo;Measuring Attribution in Natural Language Generation Models,&rdquo; <i>Comput. Linguistics</i>, vol. 49, no. 4, pp. 777&ndash;840, 2023. doi:10.1162/coli_a_00486</p>
<p>[44] T. Gao, H. Yen, J. Yu, and D. Chen, &ldquo;Enabling Large Language Models to Generate Text with Citations,&rdquo; in <i>Proc. EMNLP</i>, pp. 6465&ndash;6488, 2023. doi:10.18653/v1/2023.emnlp-main.398</p>
<p>[45] S. Min et al., &ldquo;FActScore: Fine-grained Atomic Evaluation of Factual Precision in Long Form Text Generation,&rdquo; in <i>Proc. EMNLP</i>, pp. 12076&ndash;12100, 2023. doi:10.18653/v1/2023.emnlp-main.741</p>
<p>[46] S. Es, J. James, L. Espinosa Anke, and S. Schockaert, &ldquo;RAGAs: Automated Evaluation of Retrieval Augmented Generation,&rdquo; in <i>Proc. EACL: System Demonstrations</i>, pp. 150&ndash;158, 2024. doi:10.18653/v1/2024.eacl-demo.16</p>
<p>[47] C. Niu et al., &ldquo;RAGTruth: A Hallucination Corpus for Developing Trustworthy Retrieval-Augmented Language Models,&rdquo; in <i>Proc. 62nd Annu. Meeting ACL</i>, vol. 1, pp. 10862&ndash;10878, 2024. doi:10.18653/v1/2024.acl-long.585</p>
<p>[48] M. Li, H. Zhang, H. Fan, J. Ding, and Y. Feng, &ldquo;Harmful Factuality: LLMs Correcting What They Shouldn't,&rdquo; in <i>Findings of EACL</i>, pp. 896&ndash;912, 2026. doi:10.18653/v1/2026.findings-eacl.46</p>
<p>[49] L. Zheng et al., &ldquo;Judging LLM-as-a-Judge with MT-Bench and Chatbot Arena,&rdquo; in <i>Adv. Neural Inf. Process. Syst. (NeurIPS)</i>, vol. 36, pp. 46595&ndash;46623, 2023.</p>
</div>

</div>
</body>
</html>
"""


def main() -> None:
    html = build_html()
    OUT_HTML.write_text(html, encoding="utf-8")
    cmd = [
        str(CHROME),
        "--headless=new",
        "--disable-gpu",
        "--no-sandbox",
        "--no-pdf-header-footer",
        f"--print-to-pdf={OUT_PDF}",
        f"file://{OUT_HTML}",
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        print("STDERR:", res.stderr)
        raise SystemExit(res.returncode)
    print(f"Successfully generated {OUT_PDF} ({OUT_PDF.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
