<div align="center">

# ConnectHub

**Unified AI-Powered Career, Professional Networking, Portfolio, Hiring, Freelance & Creator Platform**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Hosting-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![FastAPI](https://img.shields.io/badge/FastAPI-Python%203.13-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com)
[![Gemini](https://img.shields.io/badge/Google%20Gemini-2.5%20Flash-4285F4?style=for-the-badge&logo=google&logoColor=white)](https://ai.google.dev)
[![CI](https://img.shields.io/github/actions/workflow/status/M-3la2/Connect-Hub/ci.yml?style=for-the-badge&label=CI%20Tests)](https://github.com/M-3la2/Connect-Hub/actions)
[![License](https://img.shields.io/badge/License-MIT-22C55E?style=for-the-badge)](LICENSE)
[![Live App](https://img.shields.io/badge/Live%20Web%20App-connecthub--hub--2026.web.app-D4AF37?style=for-the-badge)](https://connecthub-hub-2026.web.app)

<br/>

> **ConnectHub** gives professionals, developers, designers, freelancers, recruiters, and creators **one trusted identity** to showcase proof of work, publish AI-powered web portfolios, connect with peers and companies, get hired, manage freelance operations, and monetize communities — across **Web (PWA), Android, iOS, macOS, Windows, and Linux**.

</div>

---

## 📑 Table of Contents

- [Live Deployment & Links](#-live-deployment--links)
- [Screenshots](#-screenshots)
- [Complete Feature Inventory (53 Feature Modules)](#-complete-feature-inventory-53-feature-modules)
- [AI Engine & API Reference (`connecthub-ai`)](#-ai-engine--api-reference-connecthub-ai)
- [System Architecture & Tech Stack](#-system-architecture--tech-stack)
- [Project Structure](#-project-structure)
- [Security, Consent, Privacy & Provider Adapters](#-security-consent-privacy--provider-adapters)
- [Firestore Collections & Server-Side Authorization](#-firestore-collections--server-side-authorization)
- [Installation & Local Setup](#-installation--local-setup)
- [Automated Testing & CI (113 Tests)](#-automated-testing--ci-113-tests)
- [Production Deployment (Firebase + Cloud Run / Render)](#-production-deployment-firebase--cloud-run--render)
- [Feature Status & Known Limitations](#-feature-status--known-limitations)
- [License](#-license)

---

## 🌐 Live Deployment & Links

| Resource | URL / File |
| :--- | :--- |
| **Live Web App & Landing Page (PWA)** | [https://connecthub-hub-2026.web.app](https://connecthub-hub-2026.web.app) |
| **Public Portfolio URL Format** | `https://connecthub-hub-2026.web.app/#/portfolio/{username}` |
| **Full Authenticated Web Workspace** | `https://connecthub-hub-2026.web.app/#/app` |
| **Master Feature Status Matrix** | [FEATURE_STATUS.md](FEATURE_STATUS.md) |
| **Environment Variable Template** | [.env.example](.env.example) & [connecthub-ai/.env.example](connecthub-ai/.env.example) |
| **GitHub Actions CI** | [.github/workflows/ci.yml](.github/workflows/ci.yml) |

---

## 📸 Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center" style="padding: 12px;">
        <p><strong>Social Feed</strong></p>
        <img src="assets/screenshots/feed.jpg" width="210" alt="Social Feed"/>
      </td>
      <td align="center" style="padding: 12px;">
        <p><strong>AI Assistant</strong></p>
        <img src="assets/screenshots/chat-bot.jpg" width="210" alt="AI Assistant"/>
      </td>
      <td align="center" style="padding: 12px;">
        <p><strong>Profile & Portfolio</strong></p>
        <img src="assets/screenshots/profile.jpg" width="210" alt="Profile"/>
      </td>
    </tr>
    <tr>
      <td align="center" style="padding: 12px;">
        <p><strong>CV Upload to Portfolio</strong></p>
        <img src="assets/screenshots/upload-cv.jpg" width="210" alt="CV Upload"/>
      </td>
      <td align="center" style="padding: 12px;">
        <p><strong>Real-Time Chat</strong></p>
        <img src="assets/screenshots/users-chat.jpg" width="210" alt="Real-Time Chat"/>
      </td>
      <td align="center" style="padding: 12px;">
        <p><strong>Public Web Portfolio</strong></p>
        <img src="assets/screenshots/website.png" width="260" alt="Web Portfolio"/>
      </td>
    </tr>
  </table>
</div>

---

## 🚀 Complete Feature Inventory (53 Feature Modules)

All capabilities are unified inside a **role-adaptive, searchable Career Hub** (`All`, `Job Seeker`, `Developer`, `Freelancer`, `Recruiter`, `Creator`) with live **English (LTR) ↔ العربية (RTL)** switching and an **All-Star Portfolio Strength Meter (0%–100%)**.

### 0. Shared Platform Foundation
- **Auth & Profiles (`auth`, `profile`, `settings`, `splash`):** Email/password auth, password reset, onboarding, availability status, timezone badge, 60s video pitch URL, `/now` status card, and creator sponsor URL.
- **Social Graph & Messaging (`home`, `post`, `follow`, `chat`, `notification`, `search`):** Posts, threaded comments, likes, follows, real-time 1:1 chat (read receipts, replies, edits, forwards), notifications, and talent search.
- **Landing & Growth Loops (`lib/web_portfolio/pages/connecthub_landing_page.dart`):** Hero handle-claim input (`connecthub.app/<handle>`), guest talent discovery with pre-signup `Saved (N)` shortlist, live trust/responsiveness badges, and a 1-click GitHub README Markdown badge generator.
- **Trust, Privacy & Demo Center (`trust_center`, `core/adapters`, `core/security`, `core/services`):** Live external provider status (`Live` vs. `Test Mode`), recorded user consents viewer, 1-click **Export My Data (JSON)**, and an idempotent **Fictional Demo Data Seeder**.

### 1. Professional Networking & Career Social
- **Live Audio Rooms, Industry AMAs & Video Webinars (`social_suite/audio_rooms_view.dart`):** Drop-in voice rooms, host/mod controls, participant presence, replay links, and explicit recording consent dialogs.
- **Rich Company & Team Pages + Casual Coffee Visits (`social_suite/company_pages_view.dart`):** Headcount bands, culture videos, tech stack, followers, and low-friction "Casual Coffee Visit" requests before formal applications.
- **Collaborative Articles, Metered InMail Credits & Job Flexibility (`social_suite/inmail_and_flex_view.dart`):** Multi-author community articles, metered outreach credits with configurable guaranteed-response refund windows, weighted skill endorsements, and granular job flexibility preferences (4-day week, flexitime, part-time, mini-jobs, career-changer pathways).
- **Topic Squads, Weekly 1:1 Smart Match, Anonymous Company Lounge, Tech Events & QR Passes, University Alumni Hub (`squads`, `networking`, `lounge`, `events`, `campus`).**

### 2. Developer, Open-Source & Technical Proof
- **Developer Proof Studio (`dev_proof`):** Client-isolated code sandboxes (never executed on the main server), Technical Q&A with upvotes & >180-day staleness alerts, auditable **K=32 Elo Coding Contests**, reproducible **ML Dataset & Model Benchmark Cards**, CI/coverage/security badges (with stale/unavailable states), and Multi-Owner Co-Builder attribution.
- **GitHub Auto-Import (`portfolio/sheets/github_import_sheet.dart`):** Import public repositories with languages, stars, and topics directly into your portfolio.
- **Weekly Project Launchpad, Paid Open-Source Bounties, Visual Skill Trees, Timed Skill Assessments + Badges, Daily Engineering Challenge, My `/uses` & AI Stack (`launchpad`, `bounties`, `skill_trees`, `assessments`, `challenges`, `uses_stack`).**

### 3. Design & Creative Web Portfolios
- **4 Public Web Portfolio Themes (`lib/web_portfolio/layouts/`):** **Titanium**, **Luxury Dark**, **Bento Grid**, and **Developer Terminal** + custom hex accent color picker, live availability/timezone pill, Sponsor button, 12-week Builder Activity Heatmap, and inline Newsletter Subscribe capture.
- **Design Portfolio Studio (`design_studio`):** Reorderable multi-page builder (`Home`, `Case Studies`, `About`, `Contact`), honest Custom Domain CNAME/SSL setup (`pending_dns` until verified), tap-to-place **Spatial Design Critique Pins** with resolve toggles, moodboards, and privacy-safe **Portfolio A/B Testing** with sample-size indicators.
- **ATS PDF Resume Export, ConnectCard + QR, Portfolio Analytics & Hire Me Inquiries, SEO & OG Preview Studio, Verified Project Testimonials (`portfolio`, `testimonials`).**

### 4. Freelancing, Contracting, Payments & Global Compliance
- **Freelance Ops & FMS Hub (`freelance_ops`):** Client-funded **Milestone Payments** state machine (Stripe Connect adapter — explicitly not labeled legal escrow in Test Mode), auditable **SOW & Mutual NDA E-Sign** envelopes, **Billable Timesheets** with client approval, Agency/Studio profiles, **Hosted Tax Form** tracking (`W-8BEN`/`W-9`/`VAT` — zero raw TIN/SSN stored), and Company FMS spend governance.
- **Freelance Invoice & Proposal PDF Generator (`freelance`), Interactive Project Scope & Budget Estimator (`estimator`), Booking Links & Event Scheduler (`scheduling`), Priority DM & Async Review Inbox (`priority_dm`).**

### 5. Hiring, ATS Pipelines & Startup Recruiting
- **Recruiter ATS Suite (`ats_suite`):** Full-lifecycle candidate pipeline (`Applied` → `Screening` → `Take-Home` → `Interview` → `Offer`), interview scorecards, private notes, **Universal 1-Profile Multi-Startup Apply** (requiring explicit per-startup confirmation + showing salary/equity bands), consent-gated voice screening with accessible written-text alternative, take-home assignments, consented structured references, **Human-in-the-Loop Integrity Flags** (with appeal; never auto-rejects), and privacy-respecting talent pool resurfacing.
- **Startup Jobs Board (multi-facet filters), Kanban Job Application Tracker, Startup Directory, Recruiter Shortlists, Employee Referral Marketplace, Total Compensation & 4-Year Equity Offer Comparator (`jobs`, `startups`, `recruiter`, `referrals`, `compensation`).**

### 6. Creator Economy, Communities & Monetization
- **Creator Economy Hub (`creator_economy`):** Configurable Bronze/Silver/Gold paid membership tiers, gated cohort courses with lesson progress, **Native Podcast Publishing + Valid RSS 2.0 XML Generator** with timestamped chapters, affiliate revenue-share calculator, and anti-spam **Community XP Levels**.
- **Creator Digital Storefront, Tech Blog & Newsletter, Build-in-Public Milestones Feed, MRR & Startup Traction Leaderboard, 1:1 Mentorship Marketplace & Impact Minutes, Public Speaker Kit & CFP Tracker (`storefront`, `articles`, `milestones`, `traction`, `mentorship`, `speaking`).**

### 7. Mobile-Native, Event-Native & AI-Native Workflows
- **Mobile, Event & AI Studio (`mobile_ai`):** Consent-gated Voice-to-Portfolio onboarding, **NFC Tap-to-Share ConnectCard** NDEF URL payload, **Business Card & Badge OCR Parser** → human review → saves to private Career CRM, **Real-Time Multi-Language Chat Translation** (EN/AR/FR/ES preserving original text), and **Smart Priority Notification Digests** with quiet hours.
- **Personal Career CRM (`crm`):** Track recruiters, mentors, founders, and hiring managers with 14/30/60/90-day keep-in-touch cadences, overdue alerts, and 1-tap touchpoint logging.
- **AI Career Suite (`chatbot`, `portfolio_import`, `generate_website`, `portfolio/sheets/`):** Ask-My-Portfolio Q&A, ATS Job Matcher & Cover Letter, AI Mock Interview Coach, AI Salary Negotiation Coach, 12-Week Career Roadmap, and AI Cold Outreach Sequences — all with **grounded local fallbacks** when `connecthub-ai` is offline.

---

## 🤖 AI Engine & API Reference (`connecthub-ai`)

Built with **FastAPI**, **Pydantic v2**, **PyMuPDF**, and **Google Gemini 2.5 Flash** (`google-genai`), enforcing strict anti-hallucination validation and human review before publishing.

| Method | Endpoint | Purpose |
| :--- | :--- | :--- |
| `GET` | `/health` | Service liveness & configuration health check |
| `POST` | `/portfolio/upload-cv` | Extract structured portfolio JSON from PDF resume (anti-hallucination validated) |
| `POST` | `/portfolio/generate-website` | Synthesize website copy & layout metadata from verified Firestore portfolio |
| `POST` | `/ai/portfolio/ask` | Zero-hallucination "Ask My Portfolio" visitor/recruiter Q&A |
| `POST` | `/ai/ats/analyze` | Score portfolio against a target Job Description + skill-gap coaching |
| `POST` | `/ai/search/semantic` | Natural-language semantic talent search & ranking |
| `POST` | `/ai/interview/start` | Generate role-specific mock interview questions grounded in user projects |
| `POST` | `/ai/interview/evaluate` | Evaluate mock interview answers with rubric score and actionable feedback |
| `POST` | `/ai/salary/negotiate` | Compensation benchmarking & personalized negotiation scripts |
| `POST` | `/ai/roadmap/generate` | 12-week milestone career roadmap tailored to target role |
| `POST` | `/ai/outreach/sequence` | 3-step personalized recruiter/founder cold outreach sequence |

---

## 🏗️ System Architecture & Tech Stack

```mermaid
flowchart LR
  User["Web PWA / Android / iOS / Desktop\n(Flutter 3 + BLoC/Cubit)"]
  Auth["Firebase Auth\n(Email/Password)"]
  DB["Cloud Firestore\n(RBAC & Tenant Rules)"]
  Host["Firebase Hosting\n(connecthub-hub-2026.web.app)"]
  AI["connecthub-ai\n(FastAPI + Gemini 2.5 Flash)"]
  Adapters["Provider Adapters\n(Stripe, LiveKit, E-Sign, DNS, Tax)"]

  User --> Auth
  User --> DB
  User --> Host
  User --> AI
  User --> Adapters
```

- **Frontend:** Flutter 3.x (`sdk: ^3.12.2`), `flutter_bloc`, `google_fonts`, `pdf`, `printing`, `qr`, `lottie`, `cached_network_image`, `animated_theme_switcher`, `shared_preferences`.
- **Backend & Cloud:** Firebase Auth, Cloud Firestore (with strict server-side `firestore.rules`), Firebase Hosting, and Python 3.13 FastAPI (`connecthub-ai`).
- **Accessibility & PWA:** Web semantics auto-enabled on boot (`SemanticsBinding.instance.ensureSemantics()`), responsive mobile/tablet/desktop layouts, and installable PWA manifest ([web/manifest.json](web/manifest.json)).

---

## 📂 Project Structure

```text
ConnectHub-main/
├── .github/workflows/ci.yml      # Automated Flutter (72) + Python (41) CI pipeline
├── .env.example                  # Root provider configuration template (no secrets)
├── FEATURE_STATUS.md             # Honest status matrix for every capability
├── LICENSE                       # MIT License
├── firestore.rules               # Server-side RBAC, owner & participant isolation
├── web/                          # PWA manifest, icons & Flutter Web entry
├── lib/
│   ├── main.dart                 # Web/Mobile entry, SemanticsBinding & MultiBlocProvider
│   ├── core/
│   │   ├── adapters/             # External provider adapters (Test Mode vs Live)
│   │   ├── config/               # PortfolioConfig (https://connecthub-hub-2026.web.app)
│   │   ├── localization/         # EN (LTR) / العربية (RTL) controller
│   │   ├── security/             # Consent records, audit logs & JSON data export
│   │   └── services/             # Idempotent fictional DemoDataSeederService
│   ├── web_portfolio/            # Landing Page, PortfolioRouter, 4 Themes & Heatmap
│   └── features/                 # 53 modular feature packages (career_hub, ats_suite,
│                                 # social_suite, dev_proof, design_studio, freelance_ops,
│                                 # creator_economy, mobile_ai, crm, mentorship, etc.)
├── test/                         # 72 Flutter unit & widget tests (v1–v12 + Master Suite)
└── connecthub-ai/
    ├── Dockerfile                # Multi-stage Python 3.13 container ($PORT-ready)
    ├── render.yaml               # 1-click Render Blueprint
    ├── deploy_cloud_run.sh       # Google Cloud Run deployment script
    ├── app/                      # FastAPI routers, services, schemas & prompts
    └── tests/                    # 41 Pytest automated API & service tests
```

---

## 🔐 Security, Consent, Privacy & Provider Adapters

- **No Fabricated Claims:** External integrations requiring third-party credentials (**Stripe Connect**, **LiveKit / Daily WebRTC**, **Dropbox Sign / DocuSign**, **Custom Domain DNS/SSL**, **Hosted Tax Compliance**, **ConnectHub AI**) are managed through [provider_adapters.dart](lib/core/adapters/provider_adapters.dart) and clearly badged **`Test Mode`** until configured via environment variables.
- **Explicit Consent & Audit Logs:** Recording rooms, voice-to-portfolio onboarding, and universal multi-startup applications record explicit user consent in `users/{uid}/consent_records` and write append-only events to `audit_logs`.
- **AI Safety & Human-in-the-Loop:** AI features never fabricate credentials or auto-reject candidates. Integrity flags require human review and support candidate appeal.
- **Zero Secrets in Git:** `.env`, `connecthub-ai/.env`, `lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`, and service-account JSONs are strictly `.gitignore`d.

---

## 🗄️ Firestore Collections & Server-Side Authorization

[firestore.rules](firestore.rules) enforces authenticated owner, participant, or organization-admin boundaries on every collection, including:
- **User-scoped private/controlled sub-collections:** `projects`, `experience`, `education`, `certificates`, `endorsements`, `services`, `articles`, `newsletter_subscribers`, `skill_badges`, `tracked_applications`, `skill_tree_progress`, `recruiter_shortlist`, `digital_products`, `daily_challenges`, `project_testimonials`, `booking_event_types`, `booking_requests`, `priority_dms`, `scope_briefs`, `career_crm`, `uses_stack`, `speaker_talks`, `consent_records`, `preferences`, `inmail_credits`, `ml_model_cards`, `portfolio_builder`, `milestones_payments`, `contracts_esign`, `timesheets`, `ats_pipeline`.
- **Platform & community collections:** `posts`, `conversations`, `public_portfolios`, `launchpad_projects`, `squads`, `job_listings`, `team_finder_posts`, `company_lounge_posts`, `open_bounties`, `tech_events`, `startups`, `referral_offers`, `campus_profiles`, `builder_milestones`, `mentors`, `salary_benchmarks`, `mrr_projects`, `audio_rooms`, `company_pages` (+ `coffee_visits`), `collab_articles`, `tech_qa`, `audit_logs`.

---

## ⚙️ Installation & Local Setup

### Prerequisites
- Flutter SDK (`3.x`, Dart `3.12+`)
- Firebase CLI (`npm i -g firebase-tools`) + FlutterFire CLI
- Python `3.13` (for `connecthub-ai`)

### 1. Flutter App Setup
```bash
git clone https://github.com/M-3la2/Connect-Hub.git
cd Connect-Hub
cp .env.example .env
flutter pub get

# Generate your local Firebase config (gitignored):
flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID --platforms=web,android

# Run on Web or Mobile:
flutter run -d chrome
```

### 2. Python AI Backend Setup (`connecthub-ai`)
```bash
cd connecthub-ai
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Add your GEMINI_API_KEY inside .env
uvicorn app.main:app --reload --port 8000
```

---

## 🧪 Automated Testing & CI (113 Tests)

Every push to `main` triggers [.github/workflows/ci.yml](.github/workflows/ci.yml).

```bash
# Run all 72 Flutter unit & widget tests:
flutter test \
  test/phase1_web_portfolio_suite_test.dart \
  test/phase2_ai_features_test.dart \
  test/phase3_social_proof_of_work_test.dart \
  test/v2_features_test.dart test/v3_features_test.dart test/v4_features_test.dart \
  test/v5_features_test.dart test/v6_features_test.dart test/v7_features_test.dart \
  test/v8_features_test.dart test/v9_features_test.dart test/v10_features_test.dart \
  test/v11_features_test.dart test/v12_features_test.dart \
  test/master_platform_suite_test.dart test/public_portfolio_test.dart

# Run all 41 Python FastAPI tests:
cd connecthub-ai && .venv/bin/pytest -q
```

---

## ☁️ Production Deployment (Firebase + Cloud Run / Render)

### 1. Deploy Firestore Rules & Flutter Web (Firebase Hosting)
```bash
firebase deploy --only firestore:rules
flutter build web --release --web-resources-cdn --no-tree-shake-icons \
  --dart-define=AI_API_URL=https://your-connecthub-ai-url
firebase deploy --only hosting
```

### 2. Deploy `connecthub-ai`
- **Option A — Render (1-Click Free Tier):** Open Render Dashboard → *New Blueprint Instance* → select [`connecthub-ai/render.yaml`](connecthub-ai/render.yaml) → set `GEMINI_API_KEY`.
- **Option B — Google Cloud Run:**
  ```bash
  cd connecthub-ai
  export GEMINI_API_KEY="your-gemini-key"
  ./deploy_cloud_run.sh connecthub-hub-2026 us-central1
  ```

---

## 📋 Feature Status & Known Limitations

- See [FEATURE_STATUS.md](FEATURE_STATUS.md) for the exact per-feature status across all 7 platform modules.
- Third-party integrations requiring paid accounts or webhooks (Stripe Connect, LiveKit/Daily, Dropbox Sign/DocuSign, Custom Domain DNS/SSL, Hosted Tax Forms) run in clearly labeled **`Test Mode`** until credentials are configured.
- Demo profiles and seed data created by `DemoDataSeederService` are strictly fictional.

---

## 📄 License

This project is licensed under the **MIT License** — see [LICENSE](LICENSE) for details.
