<div align="center">

<img src="assets/img/logo.png" alt="ConnectHub Logo" width="110" />

# ConnectHub

**Turn Your CV into a Live Bilingual Portfolio Website in 60 Seconds — Powered by Zero-Hallucination AI (EN / العربية)**

[![GitHub Stars](https://img.shields.io/github/stars/M-3la2/Connect-Hub?style=for-the-badge&logo=github&color=D4AF37)](https://github.com/M-3la2/Connect-Hub/stargazers)
[![GitHub Forks](https://img.shields.io/github/forks/M-3la2/Connect-Hub?style=for-the-badge&logo=github&color=10B981)](https://github.com/M-3la2/Connect-Hub/network/members)
[![GitHub Issues](https://img.shields.io/github/issues/M-3la2/Connect-Hub?style=for-the-badge&logo=github&color=F59E0B)](https://github.com/M-3la2/Connect-Hub/issues)
[![CI Status](https://img.shields.io/github/actions/workflow/status/M-3la2/Connect-Hub/ci.yml?style=for-the-badge&logo=githubactions&label=CI%20%28113%20Tests%29)](https://github.com/M-3la2/Connect-Hub/actions)
[![License](https://img.shields.io/badge/License-MIT-22C55E?style=for-the-badge)](LICENSE)
[![Live Demo](https://img.shields.io/badge/Live%20PWA-connecthub--hub--2026.web.app-D4AF37?style=for-the-badge&logo=firebase&logoColor=black)](https://connecthub-hub-2026.web.app)

<br />

[✨ Features](#-core-features) •
[📸 Visual Preview](#-visual-preview--demo) •
[🏗️ Architecture & Tech Stack](#️-tech-stack--architecture) •
[🚀 Getting Started](#-getting-started) •
[📂 Project Structure](#-project-structure) •
[🔌 API Reference](#-api-reference-connecthub-ai) •
[🗺️ Roadmap](#️-roadmap)

</div>

---

## 🎯 Why ConnectHub?

Students, fresh graduates, and software engineers spend hours wrestling with portfolio templates, ATS rejections, and generic interview prep. **ConnectHub** solves this as a **focused, single-player career studio** with native **English (LTR) & Arabic (RTL)** support: upload your PDF resume once, publish a live luxury portfolio URL in under 60 seconds, and practice against real job descriptions with grounded Gemini 2.5 Flash AI — with zero cold-start network required.

> **Looking for the full 53-module social/marketplace archive?** Every networking, ATS, freelance, and creator module is preserved intact on the [`archive/full-platform`](https://github.com/M-3la2/Connect-Hub/tree/archive/full-platform) branch.

---

## 📸 Visual Preview & Demo

<div align="center">

| Live Public Web Portfolio |
| :---: |
| <img src="assets/screenshots/website.png" alt="ConnectHub Live Web Portfolio" width="760" /> |
| **Live URL:** [https://connecthub-hub-2026.web.app](https://connecthub-hub-2026.web.app) · **Portfolio Format:** `/#/portfolio/{username}` |

</div>

<details>
<summary><strong>📱 View Mobile App Screens (CV Upload, AI Career Coach, Profile & Feed)</strong></summary>

<br />

<div align="center">
  <table>
    <tr>
      <td align="center" style="padding: 12px;">
        <strong>PDF CV → Portfolio</strong><br /><br />
        <img src="assets/screenshots/upload-cv.jpg" width="200" alt="CV Upload" />
      </td>
      <td align="center" style="padding: 12px;">
        <strong>AI Career Coach</strong><br /><br />
        <img src="assets/screenshots/chat-bot.jpg" width="200" alt="AI Career Coach" />
      </td>
      <td align="center" style="padding: 12px;">
        <strong>Profile Studio</strong><br /><br />
        <img src="assets/screenshots/profile.jpg" width="200" alt="Profile Studio" />
      </td>
      <td align="center" style="padding: 12px;">
        <strong>Social & Messaging</strong><br /><br />
        <img src="assets/screenshots/users-chat.jpg" width="200" alt="Messaging" />
      </td>
    </tr>
  </table>
</div>

</details>

---

## ✨ Core Features

### 🎨 Portfolio Studio (Single-Player Core)
- **⚡ 60-Second PDF CV → Live Website:** Upload any PDF resume and let Gemini 2.5 Flash extract projects, skills, experience, education, and certificates with strict **zero-hallucination validation** against the source text.
- **🎭 4 Luxury Web Themes + Custom Accent:** Instantly switch between **Titanium**, **Luxury Dark**, **Bento Grid**, and **Developer Terminal**, complete with a 12-week Builder Activity Heatmap and inline Newsletter Subscribe capture.
- **📄 ATS-Ready PDF Resume & QR ConnectCard:** Export clean, machine-parseable PDF resumes, shareable QR business cards, and 1-click GitHub README Markdown badges.
- **🐙 GitHub Auto-Import & Visitor Analytics:** Pull public repositories with stars/languages directly into your portfolio and track live views, project clicks, and Hire Me inquiries.

### 🤖 AI Job-Hunt Pro (EN / العربية)
- **🎯 ATS Job Description Matcher:** Score your verified portfolio against any job posting, pinpoint missing keywords, and draft tailored cover letters without fabricating credentials.
- **🎙️ AI Mock Interview Coach:** Practice role-specific technical and behavioral questions grounded directly in your real projects, with rubric scoring and actionable feedback.
- **💬 Ask-My-Portfolio AI:** Embedded recruiter Q&A widget on your public portfolio that answers visitor questions strictly from your verified Firestore snapshot.
- **📈 Salary Coach & 12-Week Career Roadmap:** Market compensation scripts and personalized milestone plans, backed by grounded local fallbacks when offline.

### 🔐 Security, Privacy & Developer Experience
- **🛡️ Server-Side Firestore RBAC:** Strict owner/participant rules in `firestore.rules` with zero secrets in Git.
- **🌍 Native Bilingual EN (LTR) & العربية (RTL):** Instant language & direction switching across the landing page and Career Studio.
- **🧪 Honest Provider Adapters & 113 Automated Tests:** External integrations (Stripe, LiveKit, E-Sign, DNS) display explicit `Test Mode` vs. `Live` status, backed by **72 Flutter tests** + **41 Python `pytest` tests** in GitHub Actions CI.

---

## 🏗️ Tech Stack & Architecture

### Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Frontend (Web PWA, Mobile, Desktop)** | ![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/Dart-3.12+-0175C2?style=flat-square&logo=dart&logoColor=white) ![BLoC](https://img.shields.io/badge/BLoC%2FCubit-9.1-40C4FF?style=flat-square) |
| **AI Backend** | ![Python](https://img.shields.io/badge/Python-3.13-3776AB?style=flat-square&logo=python&logoColor=white) ![FastAPI](https://img.shields.io/badge/FastAPI-0.115-009688?style=flat-square&logo=fastapi&logoColor=white) ![Gemini](https://img.shields.io/badge/Gemini-2.5%20Flash-4285F4?style=flat-square&logo=google&logoColor=white) |
| **Database, Auth & Hosting** | ![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Hosting-FFCA28?style=flat-square&logo=firebase&logoColor=black) |
| **DevOps & Quality** | ![Docker](https://img.shields.io/badge/Docker-Multi--Stage-2496ED?style=flat-square&logo=docker&logoColor=white) ![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-CI-2088FF?style=flat-square&logo=githubactions&logoColor=white) ![Pytest](https://img.shields.io/badge/Pytest-41%20Tests-0A9EDC?style=flat-square&logo=pytest&logoColor=white) |

### System Architecture

```mermaid
flowchart LR
    Client["Flutter Client\n(Web PWA / Android / iOS / Desktop)"]
    Auth["Firebase Auth\n(Email & Password)"]
    DB[("Cloud Firestore\n(Server-Side RBAC Rules)")]
    Hosting["Firebase Hosting\n(connecthub-hub-2026.web.app)"]
    API["connecthub-ai\n(FastAPI + PyMuPDF)"]
    Gemini["Google Gemini 2.5 Flash\n(Zero-Hallucination Pipeline)"]

    Client --> Auth
    Client --> DB
    Client --> Hosting
    Client --> API
    API --> Gemini
    API --> DB
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`3.x` / Dart `3.12+`)
- [Firebase CLI](https://firebase.google.com/docs/cli) & [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/)
- [Python 3.13+](https://www.python.org/downloads/) (for `connecthub-ai`)
- [Google Gemini API Key](https://aistudio.google.com/apikey)

### 1. Clone & Configure Flutter App
```bash
git clone https://github.com/M-3la2/Connect-Hub.git
cd Connect-Hub
cp .env.example .env
flutter pub get

# Generate your local gitignored Firebase options:
flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID --platforms=web,android

# Launch locally on Chrome:
flutter run -d chrome
```

### 2. Run the FastAPI AI Engine (`connecthub-ai`)
```bash
cd connecthub-ai
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env   # Add your GEMINI_API_KEY
uvicorn app.main:app --reload --port 8000
```

### 3. Run the Full Test Suite (113 Tests)
```bash
# Flutter unit & widget tests (72 tests):
flutter test test/phase1_web_portfolio_suite_test.dart test/phase2_ai_features_test.dart \
  test/phase3_social_proof_of_work_test.dart test/v2_features_test.dart test/v3_features_test.dart \
  test/v4_features_test.dart test/v5_features_test.dart test/v6_features_test.dart \
  test/v7_features_test.dart test/v8_features_test.dart test/v9_features_test.dart \
  test/v10_features_test.dart test/v11_features_test.dart test/v12_features_test.dart \
  test/master_platform_suite_test.dart test/public_portfolio_test.dart

# Python FastAPI tests (41 tests):
cd connecthub-ai && .venv/bin/pytest -q
```

### Environment Variables

| Variable | Description | Default | Required |
| :--- | :--- | :--- | :---: |
| `AI_API_URL` | Base URL for `connecthub-ai` (passed via `--dart-define`) | `http://127.0.0.1:8000` | Optional *(fallbacks active)* |
| `GEMINI_API_KEY` | Google Gemini API key for `connecthub-ai` | — | **Yes** *(for live AI)* |
| `CORS_ORIGINS` | Allowed frontend origins for FastAPI CORS | `https://connecthub-hub-2026.web.app` | Optional |
| `STRIPE_PUBLISHABLE_KEY` | Stripe Connect publishable key (switches Payments out of Test Mode) | — | Optional |
| `PORT` | Container port injected by Cloud Run / Render / Railway | `8000` | Optional |

---

## 📂 Project Structure

```text
Connect-Hub/
├── .github/workflows/ci.yml         # Automated CI: 72 Flutter + 41 Python tests
├── .env.example                     # Root provider configuration template
├── FEATURE_STATUS.md                # Implementation & Test Mode transparency matrix
├── firestore.rules                  # Server-side RBAC & tenant isolation rules
├── web/                             # Installable PWA manifest, icons & web entry
├── lib/
│   ├── main.dart                    # App entry, Web SemanticsBinding & BLoC providers
│   ├── core/
│   │   ├── adapters/                # External provider adapters (Live vs Test Mode)
│   │   ├── config/                  # Hosted portfolio base URL configuration
│   │   ├── localization/            # EN (LTR) / العربية (RTL) controller
│   │   ├── security/                # Consent records, audit logs & JSON export
│   │   └── services/                # Idempotent fictional demo data seeder
│   ├── web_portfolio/               # Single-player Landing Page, Router & 4 Themes
│   └── features/
│       ├── career_hub/              # Streamlined 8-tool Portfolio & AI Studio
│       ├── portfolio/               # Themes, ATS PDF, QR ConnectCard, Analytics & AI sheets
│       ├── portfolio_import/        # PDF CV upload & zero-hallucination import
│       ├── auth/ & profile/         # Firebase Auth & user profile management
│       └── trust_center/            # Provider statuses, consents & JSON data export
├── test/                            # 72 Flutter unit & widget tests
└── connecthub-ai/
    ├── Dockerfile                   # Multi-stage Python 3.13 container ($PORT-ready)
    ├── render.yaml                  # 1-click Render Free Tier Blueprint
    ├── deploy_cloud_run.sh          # Google Cloud Run deployment script
    ├── app/                         # FastAPI routers, services, prompts & schemas
    └── tests/                       # 41 Pytest API & service tests
```

---

## 🔌 API Reference (`connecthub-ai`)

| Method | Endpoint | Description |
| :---: | :--- | :--- |
| `GET` | `/health` | Liveness and service configuration health check |
| `POST` | `/portfolio/upload-cv` | Extract structured, verified portfolio JSON from an uploaded PDF resume |
| `POST` | `/portfolio/generate-website` | Generate public portfolio copy & theme metadata from Firestore data |
| `POST` | `/ai/portfolio/ask` | Grounded "Ask My Portfolio" visitor/recruiter Q&A |
| `POST` | `/ai/ats/analyze` | Score portfolio against a target Job Description + skill-gap coaching |
| `POST` | `/ai/search/semantic` | Natural-language semantic talent search & ranking |
| `POST` | `/ai/interview/start` | Generate project-grounded mock interview questions |
| `POST` | `/ai/interview/evaluate` | Score candidate interview answers with structured feedback |
| `POST` | `/ai/salary/negotiate` | Market compensation benchmark & negotiation script |
| `POST` | `/ai/roadmap/generate` | 12-week milestone career roadmap tailored to target role |
| `POST` | `/ai/outreach/sequence` | 3-step personalized recruiter/founder cold outreach sequence |

---

## 🗺️ Roadmap

- [x] Zero-hallucination PDF CV → Portfolio extractor (`connecthub-ai` + Gemini 2.5 Flash)
- [x] 4 Luxury Web Portfolio themes (Titanium, Luxury Dark, Bento Grid, Terminal) + ATS PDF + QR ConnectCard
- [x] Bilingual **English (LTR) & العربية (RTL)** Landing Page & 8-tool Career Studio
- [x] AI ATS Job Matcher, Mock Interview Coach, Salary Coach & 12-Week Roadmap
- [x] Automated GitHub Actions CI (113 passing tests) + Firebase Hosting PWA + Cloud Run / Render configs
- [ ] Live Stripe Checkout webhook activation for **Job-Hunt Pro** (\$7/mo · \$19 one-time)
- [ ] One-click custom domain (`yourname.com`) DNS & SSL provisioning
- [ ] Signed Android Play Store & iOS TestFlight mobile releases

---

## 🤝 Contributing & License

Contributions, bug reports, and feature ideas are welcome!
1. Fork the repository and create a feature branch (`git checkout -b feat/amazing-feature`).
2. Run the Flutter and Python test suites to ensure all **113 tests** pass.
3. Open a Pull Request with a clear summary of your changes.

Distributed under the **MIT License**. See [LICENSE](LICENSE) for full details.

---

## 👤 Author & Contact

**Mohamed Alaaeldin**
- GitHub: [@M-3la2](https://github.com/M-3la2)
- Live App: [connecthub-hub-2026.web.app](https://connecthub-hub-2026.web.app)
- Repository: [github.com/M-3la2/Connect-Hub](https://github.com/M-3la2/Connect-Hub)
