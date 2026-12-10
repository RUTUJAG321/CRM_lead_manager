# CRM Lead Manager — Flutter Mobile Application

A production-grade Customer Relationship Management (CRM) mobile application built with Flutter and Dart (Dart 3+, Null Safety), featuring **Feature-First Clean Architecture**, **Riverpod** state management, **GoRouter** navigation, **Dio** HTTP networking with retry and unified error mapping, encrypted session persistence, offline caching, and a custom **Midnight Navy & Glacial Ice Blue** Material 3 Light/Dark theme.

---

## 1. Submission Deliverables & Quick Links

- **Release Android APK:** [Download `app-release.apk`](../../releases/latest)
- **Demo Screen Recording:** [Watch App Walkthrough Video](../../releases/latest)
- **Technical Documentation:** [`crm_lead_manager_submission.pdf`](./crm_lead_manager_submission.pdf)

---

## 2. Demo Credentials

Use the following mock credentials to test authentication and session persistence:
- **Email:** `admin@crm.com`
- **Password:** `Admin@123`

---

## 3. Project Setup & Build Instructions

### Prerequisites
- **Flutter SDK:** `3.35+` (Dart `3.11+`)
- **Android SDK:** API 35+ (Android Studio or VS Code)
- **Device:** Physical Android device (USB Debugging enabled) or Android Emulator

### Installation & Local Run
```bash
# 1. Clone the repository
git clone [https://github.com/](https://github.com/)<YOUR_USERNAME>/crm_lead_manager.git
cd crm_lead_manager

# 2. Install dependencies
flutter pub get

# 3. Run static analysis and unit/widget tests
flutter analyze
flutter test

# 4. Run on a connected Android device or emulator
flutter run

# 5. Build the release Android APK
flutter build apk --release
## Demo Screen Recording
Watch the full application walkthrough here: [CRM Lead Manager Demo Video](https://drive.google.com/file/d/1eiqlRTXhalQHrWXSLB25jz2FPtyAgnRI/view?usp=drivesdk)
