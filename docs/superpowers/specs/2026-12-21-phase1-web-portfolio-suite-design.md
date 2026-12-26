# Phase 1 Design: Web Portfolio Suite

**Date:** 2026-12-21  
**Project:** ConnectHub (`ConnectHub-main`)  
**Status:** Draft — Pending User Approval

---

## 1. Intent & Why

ConnectHub already turns a user's PDF CV into a verified, structured portfolio and publishes a single-theme web portfolio to Firebase Hosting. To compete with leading global platforms (Peerlist, Contra, Bento.me, Read.cv, Wantedly, Teal), Phase 1 upgrades the Web Portfolio from a static page into an interactive, customizable, measurable career hub:

1. **Personalization:** Multiple distinct visual themes + custom accent color so portfolios don't all look identical.
2. **Measurable Value:** Real-time visitor analytics (views, project clicks, hire clicks) visible inside the mobile app.
3. **Conversion Loop:** A working "Hire Me / Coffee Chat" inquiry modal on the public web portfolio that delivers leads directly into the owner's ConnectHub app.
4. **Closed CV Loop:** Real on-device/in-browser ATS-friendly PDF resume generation from the user's verified portfolio data, replacing the current "print from browser" placeholder in `portfolio_export_pdf_sheet.dart`.

---

## 2. Goals, Non-Goals & Anti-Goals

### Goals
- Support **4 selectable web portfolio themes** (`titanium`, `luxury_dark`, `bento_grid`, `terminal`) plus a curated set of accent colors, synced automatically via `PortfolioSyncService` into `public_portfolios/{docId}`.
- Track anonymous web visitor events (`page_view`, `project_click`, `hire_click`, `cv_download`) in Firestore and display an **Analytics & Inquiries** view inside the mobile Portfolio actions sheet.
- Replace the no-op/scroll-only "Hire Me" pill with an interactive **Hire Me / Coffee Chat** modal on the web portfolio that validates and saves inquiries to Firestore, surfaced in the mobile app with unread counts and status toggles (`new`, `read`, `replied`).
- Replace the placeholder in `portfolio_export_pdf_sheet.dart` with real **ATS-friendly PDF generation** (`pdf` + `printing` packages) usable on both mobile (preview/share/save) and web (download from the public portfolio or app).
- Keep all existing Flutter widget tests passing and add unit/widget tests for the new theme, analytics, inquiry, and PDF generation components.

### Non-Goals (Deferred to Phases 2 & 3)
- AI chat widget ("Ask My Portfolio"), ATS job-description scoring, and semantic search (Phase 2 — `connecthub-ai`).
- Weekly Project Launchpad, GitHub live auto-import, work-email verification, and peer endorsements (Phase 3).
- Custom DNS/domain provisioning (requires Firebase Hosting API / billing setup outside app code).
- Email notifications for new inquiries (can be added later via Cloud Functions or `connecthub-ai`).

### Anti-Goals
- Never break existing `public_portfolios/{docId}` documents that lack `portfolioTheme` or `accentColorHex` (must gracefully default to `titanium` and the default bronze/gold accent).
- Never allow anonymous web visitors to read other visitors' analytics events or inquiries, or overwrite/delete the portfolio document itself.
- Never block portfolio rendering if an analytics write fails (analytics must be fire-and-forget).

---

## 3. Constraints

- **Stack:** Flutter 3.x (`sdk: ^3.12.2`), Firebase Firestore, existing Clean Architecture / BLoC patterns in `ConnectHub-main`.
- **Dependencies:** Adding `pdf` and `printing` to `pubspec.yaml` for cross-platform ATS PDF generation.
- **Security:** `firestore.rules` must be updated to allow strictly schema-validated anonymous `create` on `public_portfolios/{docId}/analytics_events` and `public_portfolios/{docId}/inquiries`, while restricting `read`/`update`/`delete` strictly to the portfolio owner (`uid == request.auth.uid`).

---

## 4. Approaches Considered

### Approach A: Firebase-First + On-Device PDF *(Selected)*
- Store theme/accent preferences on `users/{uid}` and sync into `public_portfolios/{docId}` via `PortfolioSyncService`.
- Store visitor analytics and "Hire Me" inquiries in strictly validated Firestore subcollections under `public_portfolios/{docId}`.
- Generate ATS PDFs client-side in Flutter using `pdf` + `printing`.
- **Pros:** Zero backend server dependency for public web visitors, zero cold starts, works offline on mobile, fast iteration.
- **Trade-offs:** Relies on Firestore security rules (field allowlists, string length caps, required fields) rather than IP-based rate limiting for spam protection.

### Approach B: FastAPI-Mediated (`connecthub-ai`)
- Proxy analytics, inquiries, and server-side PDF rendering through the Python FastAPI microservice.
- **Pros:** IP rate limiting, HTML-to-PDF rendering.
- **Trade-offs:** Public web portfolio breaks or degrades if the FastAPI backend is asleep or unhosted; adds latency to every page view and PDF download.

**Decision:** Approach A — keeps the Firebase-hosted public web portfolio completely self-contained and fast, reserving `connecthub-ai` for Gemini AI workloads in Phase 2.

---

## 5. Detailed Design

### 5.1 Data Model & Firestore Schema

#### A. Portfolio Theme & Accent Preferences
Add two optional fields to `UserModel`, `PublicPortfolioSnapshot`, and `PortfolioViewData`:
- `portfolioTheme`: `String` — one of:
  - `'titanium'` (default — existing Warm Titanium / Beige light & dark theme)
  - `'luxury_dark'` (deep obsidian `#090909` + metallic gold `#D4AF37`, defaults to dark mode)
  - `'bento_grid'` (modern modular bento-box grid layout inspired by Bento.me — responsive multi-column cards for Bio, Stats, Skills, Featured Projects, Experience, and Contact)
  - `'terminal'` (developer monospace dark theme `#0D1117` + emerald/cyan terminal accents, prompt-style headers like `> whoami`, `> ls projects/`)
- `accentColorHex`: `String?` — optional hex override (e.g., `'#88735C'`, `'#D4AF37'`, `'#10B981'`, `'#3B82F6'`, `'#EC4899'`, `'#8B5CF6'`).

Both fields are persisted on `users/{uid}` and automatically copied to `public_portfolios/{docId}` by `PortfolioSyncService` and `GeneratePublicPortfolioUseCase`.

#### B. Visitor Analytics (`public_portfolios/{portfolioId}/analytics_events/{eventId}`)
- Fields:
  - `type`: `String` (`'page_view' | 'project_click' | 'hire_click' | 'cv_download' | 'social_click'`)
  - `target`: `String?` (e.g., project title or social platform, max 120 chars)
  - `createdAt`: `Timestamp` (server timestamp)
- **Web Tracking:** `WebPortfolioAnalyticsService` fires a single `page_view` per page load (session-deduplicated in memory) and logs `project_click`, `hire_click`, `cv_download`, `social_click` silently without throwing.
- **Owner Read:** In-app `PortfolioAnalyticsSheet` / screen queries the owner's `public_portfolios/{docId}/analytics_events` (last 30 days) and aggregates:
  - Total Views, Views (Last 7 Days), Project Clicks, Hire Clicks, CV Downloads
  - Top Clicked Projects list

#### C. "Hire Me / Coffee Chat" Inquiries (`public_portfolios/{portfolioId}/inquiries/{inquiryId}`)
- Fields:
  - `senderName`: `String` (required, 1–100 chars)
  - `senderEmail`: `String` (required, 3–150 chars)
  - `inquiryType`: `String` (`'hire' | 'coffee_chat' | 'freelance' | 'collaboration'`)
  - `message`: `String` (required, 5–1500 chars)
  - `status`: `String` (created as `'new'`; owner can update to `'read'` or `'replied'`)
  - `createdAt`: `Timestamp`
- **Web UX:** Clicking `WebHireMePill` (or a CTA in Bento/Terminal themes) opens `HireMeDialog`:
  - Chip selector for inquiry type: *Hire / Full-Time*, *Freelance Project*, *Coffee Chat*, *Collaboration*
  - Name, Email, Message inputs with validation
  - Submits directly to `public_portfolios/{docId}/inquiries` and logs a `hire_click` analytics event
  - Shows a confirmation state with option to also open `mailto:` if desired.
- **Mobile UX:** Inside the Portfolio **Analytics & Inquiries** view, the owner sees a tab for **Inquiries** with status badges (`New`, `Read`, `Replied`), tap-to-mark-read, and a one-tap "Reply via Email" (`mailto:`) button.

#### D. Firestore Security Rules (`firestore.rules`)
Under `match /public_portfolios/{portfolioId}`:
- `match /analytics_events/{eventId}`:
  - `allow create`: allowed for anyone if `request.resource.data.keys().hasOnly(['type', 'target', 'createdAt'])` and `type in ['page_view', 'project_click', 'hire_click', 'cv_download', 'social_click']`.
  - `allow read, delete`: only if signed in and `get(/databases/$(database)/documents/public_portfolios/$(portfolioId)).data.uid == request.auth.uid`.
- `match /inquiries/{inquiryId}`:
  - `allow create`: allowed for anyone if required keys match, `status == 'new'`, `senderName.size() <= 100`, `senderEmail.size() <= 150`, `message.size() <= 1500`, and `inquiryType in ['hire', 'coffee_chat', 'freelance', 'collaboration']`.
  - `allow read, update, delete`: only if signed in and portfolio owner (`uid == request.auth.uid`).

### 5.2 Web Portfolio Theme Engine
- Create `PortfolioThemePreset` enum & `WebPortfolioPalette` resolver in `lib/web_portfolio/theme/web_portfolio_theme_preset.dart`:
  - Maps `portfolioTheme` + `accentColorHex` + `isDark` into a resolved palette (background, surface, card, border, primary accent, typography font family).
- In `WebPortfolioPage`:
  - Read `data.portfolioTheme` and `data.accentColorHex` on load.
  - For `titanium` and `luxury_dark`: render the existing polished section stack with the selected palette (with `luxury_dark` defaulting to obsidian + gold dark mode).
  - For `bento_grid`: render a dedicated responsive **Bento Grid** layout (`BentoPortfolioView`) with modular cards (Hero/Avatar tile, Quick Stats tile, About tile, Skills chips tile, Featured Projects tiles, Experience timeline tile, Contact/Hire Me tile).
  - For `terminal`: render a dedicated **Developer Terminal** layout (`TerminalPortfolioView`) with monospace typography (`JetBrains Mono` via `google_fonts`), macOS-style terminal window header, `> whoami`, `> cat skills.json`, `> ls -la projects/`, and interactive command-style nav.
- In Mobile App (`PortfolioActionsSheet`):
  - Add **"Customize Theme"** action opening `PortfolioThemePickerSheet` with visual preview cards for all 4 themes + 6 accent color swatches. Saving updates `users/{uid}` and immediately calls `PortfolioSyncService.syncCurrentUserPortfolio()`.

### 5.3 Portfolio → ATS PDF Generator
- Create `AtsResumePdfService` (`lib/features/portfolio/services/ats_resume_pdf_service.dart`):
  - Accepts `PortfolioViewData` (or `UserModel` + projects, experience, education, certificates).
  - Builds a clean, single-column, ATS-parseable A4 PDF using the `pdf` package:
    - Header: Full Name, Headline, Email, Phone, Location, Portfolio URL, LinkedIn/GitHub links
    - Professional Summary (from `about` / `bio`)
    - Skills (grouped/comma-separated plain text for maximum ATS compatibility)
    - Work Experience (Role, Company, Dates, Description bullets)
    - Projects (Title, Tech stack, Description, Live/GitHub link)
    - Education & Certifications
  - Uses `printing` (`Printing.layoutPdf` / `Printing.sharePdf`) so users can preview, print, or save/share the PDF natively on iOS, Android, macOS, Windows, and Web.
- Wire into:
  1. Mobile `portfolio_export_pdf_sheet.dart` (replaces the old browser-print placeholder with a real **"Generate & Share ATS PDF"** button + preview).
  2. Public Web Portfolio (`HeroSection` / `BentoPortfolioView` / `TerminalPortfolioView` "Download Resume PDF" button when no custom `cvLink` is uploaded, or as an explicit "Download ATS PDF" option).

---

## 6. Builder Decisions & Open Items

Calls made for Phase 1 (can be adjusted anytime):
- **Analytics retention/querying:** Query the latest 200 events client-side and aggregate in Dart (avoids requiring Firestore aggregation indexes or Cloud Functions).
- **Theme names:** `titanium` (Warm Titanium), `luxury_dark` (Obsidian Gold), `bento_grid` (Bento Grid), `terminal` (Dev Terminal).
- **PDF styling:** Strict single-column ATS format with standard Helvetica/built-in PDF fonts so it works offline without bundling extra font files and parses cleanly in every ATS scanner.

---

## 7. Verification Plan

- Unit tests for:
  - `PortfolioThemePreset` parsing & fallback behavior
  - `PublicPortfolioSnapshot` serialization/deserialization with theme & accent fields
  - `AtsResumePdfService` generating valid non-empty PDF bytes (`%PDF-`) from sample `PortfolioViewData`
  - Analytics aggregation logic & Inquiry model parsing
- Widget tests for:
  - `WebPortfolioPage` rendering across themes (`titanium`, `luxury_dark`, `bento_grid`, `terminal`)
  - `HireMeDialog` form validation
- Run `flutter analyze` and `flutter test` in `ConnectHub-main` to confirm zero regressions.
