<div align="center">

# ConnectHub

**Turn Your CV into a Live Bilingual Portfolio Website in 60 Seconds + AI Job-Hunt Coach (EN / العربية)**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Hosting-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![FastAPI](https://img.shields.io/badge/FastAPI-Python%203.13-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com)
[![Gemini](https://img.shields.io/badge/Google%20Gemini-2.5%20Flash-4285F4?style=for-the-badge&logo=google&logoColor=white)](https://ai.google.dev)
[![CI](https://img.shields.io/github/actions/workflow/status/M-3la2/Connect-Hub/ci.yml?style=for-the-badge&label=CI%20Tests)](https://github.com/M-3la2/Connect-Hub/actions)
[![License](https://img.shields.io/badge/License-MIT-22C55E?style=for-the-badge)](LICENSE)
[![Live App](https://img.shields.io/badge/Live%20Web%20App-connecthub--hub--2026.web.app-D4AF37?style=for-the-badge)](https://connecthub-hub-2026.web.app)

<br/>

> **ConnectHub** is a focused, single-player career tool built for students, fresh grads, and engineers (EN & Arabic RTL). Upload your PDF CV, get a live portfolio website in 60 seconds with 4 luxury themes, and ace job applications with zero-hallucination AI ATS matching and mock interviews — **no cold-start network required**.

</div>

---

## 🌐 Live Links

| Resource | Link |
| :--- | :--- |
| **Live Web App (PWA)** | [https://connecthub-hub-2026.web.app](https://connecthub-hub-2026.web.app) |
| **Public Portfolio URL Format** | `https://connecthub-hub-2026.web.app/#/portfolio/{username}` |
| **Full 53-Module Marketplace Archive** | [`archive/full-platform` branch](https://github.com/M-3la2/Connect-Hub/tree/archive/full-platform) |
| **GitHub Actions CI** | [.github/workflows/ci.yml](.github/workflows/ci.yml) |

---

## ✨ What's Included (8 Core Single-Player Tools)

### 🎨 Portfolio Studio
1. **CV-to-Portfolio AI Extractor:** Upload a PDF CV → zero-hallucination Gemini 2.5 Flash extracts projects, skills, experience, education, and certificates cleanly.
2. **4 Luxury Web Portfolio Themes:** Switch anytime between **Titanium**, **Luxury Dark**, **Bento Grid**, and **Developer Terminal** with custom hex accent colors, a 12-week Builder Activity Heatmap, and newsletter capture.
3. **ATS-Optimized PDF Resume Export:** Export a clean, ATS-parseable PDF resume directly from your profile.
4. **ConnectCard + QR & GitHub README Badge:** Shareable digital business card with QR code + 1-click Markdown badge for GitHub READMEs.
5. **GitHub Repo Auto-Import & Analytics:** Import public GitHub repos with stars/topics and track portfolio views + Hire Me inquiries.

### 🤖 AI Job-Hunt Pro
6. **ATS Job Matcher & Skill-Gap Coach:** Paste any job description to get an explainable match score, missing skills, and tailored cover letter — without fabricating experience.
7. **AI Mock Interview Coach:** Role-specific interview questions grounded strictly in your real projects, with rubric scoring and actionable feedback.
8. **Salary Negotiation Coach & 12-Week Roadmap:** Market compensation scripts, 12-week milestone study plan, and **Ask-My-Portfolio AI** for visiting recruiters.

---

## 💳 Simple Pricing Model

| Tier | Price | Includes |
| :--- | :--- | :--- |
| **Free Starter** | **\$0** | Live portfolio website (1 theme), PDF CV auto-extraction (EN/AR), ConnectCard + QR, 2 ATS scans/month |
| **Job-Hunt Pro** | **\$7/mo** or **\$19 one-time** | All 4 themes + custom accent + no watermark, unlimited ATS PDF exports, unlimited ATS Job Matcher & AI Mock Interviews, Ask-My-Portfolio AI, Salary & 12-Week Roadmap |

*(Billing & third-party adapters are transparently tracked in [FEATURE_STATUS.md](FEATURE_STATUS.md) and clearly badged `Test Mode` until Stripe keys are configured.)*

---

## 📸 Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center" style="padding: 12px;">
        <p><strong>CV Upload to Portfolio</strong></p>
        <img src="assets/screenshots/upload-cv.jpg" width="210" alt="CV Upload"/>
      </td>
      <td align="center" style="padding: 12px;">
        <p><strong>AI Career Coach</strong></p>
        <img src="assets/screenshots/chat-bot.jpg" width="210" alt="AI Coach"/>
      </td>
      <td align="center" style="padding: 12px;">
        <p><strong>Public Web Portfolio</strong></p>
        <img src="assets/screenshots/website.png" width="260" alt="Web Portfolio"/>
      </td>
    </tr>
  </table>
</div>

---

## 🤖 AI Engine Endpoints (`connecthub-ai`)

Built with **FastAPI**, **Python 3.13**, **PyMuPDF**, and **Google Gemini 2.5 Flash** (`google-genai`), with grounded local fallbacks when offline:

| Method | Endpoint | Purpose |
| :--- | :--- | :--- |
| `GET` | `/health` | Service liveness check |
| `POST` | `/portfolio/upload-cv` | Zero-hallucination PDF CV → structured portfolio JSON |
| `POST` | `/portfolio/generate-website` | Synthesize live web portfolio metadata |
| `POST` | `/ai/portfolio/ask` | Grounded "Ask My Portfolio" visitor/recruiter Q&A |
| `POST` | `/ai/ats/analyze` | Job Description ATS score + skill-gap coaching |
| `POST` | `/ai/interview/start` & `/ai/interview/evaluate` | Project-grounded mock interviews & rubric scoring |
| `POST` | `/ai/salary/negotiate` & `/ai/roadmap/generate` | Salary scripts & 12-week career roadmap |

---

## ⚙️ Local Setup & Testing (113 Automated Tests)

### 1. Flutter App (Web / Android / iOS)
```bash
git clone https://github.com/M-3la2/Connect-Hub.git
cd Connect-Hub
cp .env.example .env
flutter pub get
flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID --platforms=web,android
flutter run -d chrome
```

### 2. Python AI Backend (`connecthub-ai`)
```bash
cd connecthub-ai
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env   # set GEMINI_API_KEY
uvicorn app.main:app --reload --port 8000
```

### 3. Run All Tests
```bash
# 72 Flutter unit & widget tests:
flutter test test/phase1_web_portfolio_suite_test.dart test/phase2_ai_features_test.dart \
  test/phase3_social_proof_of_work_test.dart test/v2_features_test.dart test/v3_features_test.dart \
  test/v4_features_test.dart test/v5_features_test.dart test/v6_features_test.dart \
  test/v7_features_test.dart test/v8_features_test.dart test/v9_features_test.dart \
  test/v10_features_test.dart test/v11_features_test.dart test/v12_features_test.dart \
  test/master_platform_suite_test.dart test/public_portfolio_test.dart

# 41 Python FastAPI tests:
cd connecthub-ai && .venv/bin/pytest -q
```

---

## ☁️ Production Deployment

- **Firebase Hosting & Rules:**
  ```bash
  firebase deploy --only firestore:rules
  flutter build web --release --web-resources-cdn --no-tree-shake-icons \
    --dart-define=AI_API_URL=https://your-connecthub-ai-url
  firebase deploy --only hosting
  ```
- **Render (1-Click Free Tier):** Use [`connecthub-ai/render.yaml`](connecthub-ai/render.yaml) and set `GEMINI_API_KEY`.
- **Google Cloud Run:** Run `cd connecthub-ai && export GEMINI_API_KEY=... && ./deploy_cloud_run.sh`.

---

## 📄 License

MIT License — see [LICENSE](LICENSE).
