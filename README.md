# SpendLens — AI Receipt Scanner & Smart Expense Tracker

An offline-first, cross-platform Flutter app powered by **Gemini Vision** and **FastAPI** that scans receipts into structured JSON, tracks monthly category budgets with `fl_chart`, and splits bills with proportional GST calculation.

## Live Links
- **Live Web Demo:** [Try SpendLens on Vercel](https://spendlens-dnrg5dkqu-shifa-shihabs-projects.vercel.app/)
- **Download Android APK:** [SpendLens v1.0.0 (ARM64)](https://github.com/ShifaShihab/SpendLens/releases/tag/v1.0.0)
- **Backend API Docs:** [FastAPI Swagger Docs on Render](https://spendlens-api-07p5.onrender.com/docs)

> **Note:** The web preview supports AI receipt scanning, manual entry, and `fl_chart` budget alerts. Download the Android APK for native **Google Contacts picking** and **WhatsApp split sharing**. Because the backend runs on Render's free tier, the first receipt scan after inactivity may take ~30–45 seconds to wake up.

## Key Features
- **AI Receipt Scanning:** Capture or upload a receipt photo to extract merchant name, date, category, subtotal, tax, total, and line items via Gemini Vision structured JSON output.
- **Smart Bill Splitting:** Pick friends directly from Android Google Contacts, calculate equal or itemized shares with proportional tax/GST, log only *your* share to personal spending, and share a formatted breakdown via WhatsApp (`share_plus`).
- **Monthly Budget Alerts:** User-editable category limits stored locally in Hive with color-shifting progress bars (80% warning / 100% exceeded) and a 7-day spending sparkline (`fl_chart`).
- **Offline-First Storage:** Built with Hive so all expenses, split balances (`splits_box`), and budget caps (`budgets_box`) persist locally with zero login friction.

## Tech Stack
- **Frontend:** Flutter, Dart, Riverpod, Hive (`hive_ce_flutter`), Dio, `fl_chart`, `flutter_contacts`, `share_plus`, `image_picker`
- **Backend:** Python, FastAPI, Pydantic, Render ([Backend Repo]([YOUR_BACKEND_REPO_URL_HERE](https://github.com/ShifaShihab/spendlens-backend)))
- **AI Engine:** Google Gemini 3.5 Flash-Lite (structured JSON schema enforcement)

## Screenshots
<!-- Upload screenshots into a /screenshots folder and update paths -->
| Dashboard & Budget Alert | Scan & Split Expense |
| :---: | :---: |
| ![Dashboard](screenshots/dashboard.png) | ![Split](screenshots/split.png) |
