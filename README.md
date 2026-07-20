# TrackMint 💸🍃

An intelligent, 100% offline, privacy-first mobile application built with Flutter that automatically reads and parses bank and UPI payment notifications, categorizes transactions, and tracks your personal finance cashflow in real time.

---

## 🌟 Key Features

- 📱 **Automated Notification Parsing**: Automatically extracts transaction amount, payee/merchant name, debit/credit status, and bank details from status bar notifications.
- 🛡️ **Anti-Spam & OTP Protection**: Filters out OTPs, verification codes, loan promotions, credit limit ads, and non-financial alerts.
- 💳 **Modular Bank Engine**: Specialized parsers for State Bank of India (SBI), HDFC Bank, ICICI Bank, Axis Bank, and generic UPI/Banking fallback.
- ⚡ **Interactive Confirmation**: Pop-up sheet lets you confirm or discard detected transactions before updating your balance.
- 📊 **Monthly Budget Limits**: Set monthly spend limits with visual progress bars and warning notifications.
- 🔍 **Search & Filter**: Search transactions live by merchant name or filter by Debits (Expenses) and Credits (Income).
- 📈 **Visual Analytics**: Interactive pie charts, 7-day spending trends, top category breakdown, and metric cards.
- 🎯 **Savings Goals**: Track savings targets with completion percentage bars and add funds.
- 📄 **Export CSV**: Export transaction history to CSV format for accounting and tax records.
- 🔒 **100% Offline & Private**: All data is stored locally in SQLite database. No data leaves your phone.

---

## 🚀 Setup & Permission Guide

### 1. Enabling Notification Access Permission

To allow TrackMint to capture payment alerts, you must enable **Notification Access** in Android Settings:

1. Open **TrackMint** $\rightarrow$ Go to the **Settings** tab.
2. Tap **Setup & Permissions Guide**.
3. Follow the wizard steps to open Android Notification Settings and enable **TrackMint**.

---

### 2. Unblocking "Restricted Settings" (OnePlus / OPPO / Realme / Xiaomi)

On Android 13+, when installing an APK manually outside the Play Store, Android security may grey out permissions under *"Restricted Settings"*.

To unblock it:
1. Go to **Android Settings** $\rightarrow$ **Apps** $\rightarrow$ **App Management** $\rightarrow$ Select **TrackMint**.
2. Tap the **3 Dots (⋮)** icon in the top-right corner.
3. Tap **Allow restricted settings**.
4. Authenticate with your Fingerprint or PIN.
5. Return to **Notification Access** or **App Notifications** and toggle **TrackMint** **ON**.

---

## 🛠️ Project Setup & Building

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.12+ recommended)
- [Android Studio](https://developer.android.com/studio) / VS Code with Flutter extension
- Android Device running Android 8.0 (API 26) or higher

### Installation & Run

```bash
# 1. Clone the repository
git clone https://github.com/nivasonline/trackmint.git
cd trackmint

# 2. Install dependencies
flutter pub get

# 3. Run on connected Android device
flutter run
```

### Build APK

```bash
flutter build apk --release
```
The generated APK file will be located at:
`build/app/outputs/flutter-apk/app-release.apk`

---

## 🔒 Privacy Guarantee
TrackMint operates completely offline. No analytics, tracking code, or external API endpoints are used. Your financial data stays exclusively on your device.
