<div align="center">
  <!-- Optional: uncomment once your icon is in assets/ -->
  <!-- <img src="assets/spendlens_icon.png" alt="SpendLens Icon" width="84" /> -->

  # SpendLens

  **AI Receipt Scanner & Offline-First Expense Tracker**

  Scan receipts into structured JSON with Gemini Vision, split bills with proportional GST/tax calculation, and track monthly category budgets locally.

  <br />

  [![Live Web Demo](https://img.shields.io/badge/Live_Demo-Vercel-0B0E14?style=for-the-badge&logo=vercel&logoColor=white)](https://spendlens-dnrg5dkqu-shifa-shihabs-projects.vercel.app/)
  [![Download APK](https://img.shields.io/badge/Download_APK-v1.0.0-10B981?style=for-the-badge&logo=android&logoColor=white)](https://github.com/ShifaShihab/SpendLens/releases/tag/v1.0.0)
  [![API Docs](https://img.shields.io/badge/API_Docs-FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://spendlens-api-07p5.onrender.com/docs)

  <br />

  ![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
  ![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
  ![Riverpod](https://img.shields.io/badge/Riverpod-State_Management-45C4F9?style=flat-square)
  ![Hive](https://img.shields.io/badge/Hive-Local_DB-F59E0B?style=flat-square)
  ![FastAPI](https://img.shields.io/badge/FastAPI-Backend-009688?style=flat-square&logo=fastapi&logoColor=white)
</div>

---

## Live Links & Notes

- **Live Web Demo:** [Try SpendLens on Vercel](https://spendlens-dnrg5dkqu-shifa-shihabs-projects.vercel.app/)
- **Android APK (ARM64):** [SpendLens v1.0.0 Release](https://github.com/ShifaShihab/SpendLens/releases/tag/v1.0.0)
- **Backend API & Docs:** [FastAPI Swagger Docs on Render](https://spendlens-api-07p5.onrender.com/docs)
- **Backend Source:** [spendlens-backend Repository](https://github.com/ShifaShihab/spendlens-backend)

> **Note:** The web preview supports AI receipt scanning, manual entry, and `fl_chart` budget alerts. Download the **Android APK** for native **Google Contacts picking** and **WhatsApp split sharing**. Because the backend runs on Render's free tier, the first receipt scan after inactivity may take ~30–45 seconds to wake up.

---

## Key Features

- **AI Receipt Scanning** — Capture or upload a receipt photo to extract merchant name, date, category, subtotal, tax, total, and line items via Gemini Vision structured JSON output.
- **Smart Bill Splitting** — Pick friends directly from Android Google Contacts, calculate equal or itemized shares with proportional tax/GST, log only *your* share to personal spending, and share a formatted breakdown via WhatsApp (`share_plus`).
- **Monthly Budget Alerts** — User-editable category limits stored locally in Hive with color-shifting progress bars (80% warning / 100% exceeded) and a 7-day spending sparkline (`fl_chart`).
- **Offline-First Architecture** — Built with Hive so all expenses, split balances (`splits_box`), and budget caps (`budgets_box`) persist locally on-device with zero login friction.
- **Fast Filtering & Search** — Real-time merchant search, horizontal category filter chips, category pie chart visualization, and swipe-to-delete transactions.

---

## Screenshots

| Dashboard & Budget Alert | Scan & Split Expense |
| :---: | :---: |
| <img src="<img width="629" height="1280" alt="dashboard_spendlens" src="https://github.com/user-attachments/assets/ceb3e3d4-43cd-4894-ac7a-31e0cb01237f" />" alt="Dashboard" width="260" /> | <img src="<img width="630" height="1280" alt="splitexpense_spendlens" src="https://github.com/user-attachments/assets/4178d62e-2ac2-403c-9c87-92fe8b338ffd" />" alt="Split Expense" width="260" /> |

---

## Architecture & Flow

```text
Flutter App (Riverpod + Hive)
   │
   ├── Local Persistence (Offline-First)
   │     ├── expenses       → personal share of expenses
   │     ├── splits_box     → friend balances & settlement status
   │     └── budgets_box    → user-editable monthly category caps
   │
   └── Receipt Scan (Dio multipart upload)
         ↓
   FastAPI Backend (Render)
         ↓
   Gemini Vision (Structured JSON Schema)
         ↓
   Parsed merchant, date, category, subtotal, tax, total & line items
