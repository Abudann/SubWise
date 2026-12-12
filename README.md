<p align="center">
  <img src="assets/store/feature_graphic_1024x500.png" alt="SubWise — Private Subscription Ledger" width="100%" />
</p>

<h1 align="center">SubWise</h1>

<p align="center">
  <strong>Keep every recurring subscription &amp; bill in one calm place — 100% offline-first, open-source, and completely private.</strong>
</p>

<p align="center">
  <a href="https://github.com/Abudann/SubWise/releases/latest">
    <img src="https://img.shields.io/github/v/release/Abudann/SubWise?label=Download%20APK&color=2F4A3A&style=for-the-badge" alt="Latest Release" />
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-GPL--3.0-5C8047?style=for-the-badge" alt="License: GPL-3.0" />
  </a>
  <img src="https://img.shields.io/badge/Android-7.0%2B%20(API%2024)-3D5E4A?style=for-the-badge" alt="Android 7.0+" />
  <img src="https://img.shields.io/badge/Tracking-Zero-2A6856?style=for-the-badge" alt="Zero Tracking" />
</p>

---

## Why SubWise?

Recurring bills quietly add up — streaming plans, cloud storage, productivity tools, and household utilities. Most subscription trackers either force **another monthly fee**, plaster ads everywhere, or demand your **bank credentials**.

**SubWise is different:**
- **100% Offline-First & Local SQLite** — Every record stays on your device. No accounts, no cloud sync, no analytics.
- **Zero Ads & Zero Proprietary Trackers** — No Google Play Services, no Firebase, no SMS permissions.
- **Bilingual Out of the Box** — Built natively in **English** and **Bahasa Indonesia**, switchable right on first launch or anytime in Settings.
- **Calm *Botanical Expressive* Design** — Editorial typography (*Plus Jakarta Sans* & *JetBrains Mono* bundled offline), adaptive Light & Dark themes, and smooth Material 3 Expressive craft.

---

## Features

- **Monthly & Yearly Spend Hero Card** — Instant toggle between monthly spend and yearly estimate with a live flowing month-cycle wave (`WavyProgressBar`) and next due bill callout.
- **Interactive Category Donut Chart** — Tap any slice or legend row to focus on a category's exact share and total.
- **4 Quick Utility Sheets:**
  - **Schedule** — Monthly billing calendar highlighting every due date and total cash outflow.
  - **Savings** — Interactive *Savings Simulator* to check how much pausing specific subscriptions saves per month & year, with one-tap pause.
  - **Reminders** — Manage default alert lead times (`Same day`, `1d`–`7d`) and toggle per-subscription local notifications.
  - **Export** — Export your full ledger to UTF-8 CSV (*Share*, *Save directly to `Download/SubWise`*, or *Copy to Clipboard*).
- **Automatic Multi-Currency Conversion** — Track subscriptions in `USD`, `EUR`, `GBP`, `SGD`, `IDR`, `JPY`, `AUD`, or `MYR` with anonymous ECB reference rates via [Frankfurter API v2](https://api.frankfurter.dev) and offline SQLite caching.
- **Custom Categories & Local Icons** — Organize with 8 built-in categories or create your own with custom local icons via the Android Photo Picker.
- **Quick-Add Presets & Auto-Formatted Input** — Popular service presets and automatic thousands formatting while typing.

---

## Download (Android)

1. Go to [**GitHub Releases (Latest)**](https://github.com/Abudann/SubWise/releases/latest).
2. Download the APK for your device:
   - **`SubWise-v1.0.0-arm64-v8a.apk`** *(recommended for most modern Android phones, smallest size < 25 MB)*
   - **`SubWise-v1.0.0-universal.apk`** *(works on all ARM64 & ARM32 Android devices)*
3. Open the downloaded `.apk` on your Android device (Android 7.0 / API 24 or newer) and tap **Install**.

*(F-Droid / IzzyOnDroid submission metadata is included under `fastlane/metadata/android/`.)*

---

## Privacy Guarantee

SubWise follows strict **Minimal Privilege**:
- `INTERNET` — Used strictly for anonymous ECB currency rate requests to `api.frankfurter.dev`.
- `POST_NOTIFICATIONS` — Optional; requested only when you opt in to bill reminders.
- `RECEIVE_BOOT_COMPLETED` — Restores your scheduled local reminders after reboot.

Read the full bilingual [**Privacy Policy**](https://abudann.github.io/SubWise/privacy-policy/) ([source](privacy-policy/index.html)).

---

## Tech Stack & Architecture

| Layer | Technology |
|-------|------------|
| Framework | Flutter 3.29.x / Dart 3.7.x |
| Architecture | Feature-first Clean Architecture (`Data → Domain → Presentation`) |
| State Management | Riverpod 2.x (`flutter_riverpod`) |
| Local Database | Drift 2.x (Type-safe SQLite + reactive streams) |
| Navigation | `go_router` (`ShellRoute` 5-slot dock) |
| Localization | Flutter `gen-l10n` (`en` & `id`) |
| Currency Rates | `dio` + Frankfurter API v2 with 24h local SQLite cache |
| Notifications | `flutter_local_notifications` + `flutter_timezone` |
| Quality | `very_good_analysis` (0 warnings) & 100+ unit, widget, accessibility, and E2E tests |

---

## Building from Source

### Prerequisites
- Flutter SDK `3.29.x` (Dart `^3.7.2`)
- Java 17 (Temurin / OpenJDK 17)
- Android SDK (API 36)

### Run & Test
```bash
cd app
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter analyze --no-pub
flutter test
```

### Build Release APK
```bash
cd app
flutter build apk --release --split-per-abi
```

---

## Support & Work With Me

SubWise is completely free, open-source, and ad-free. If it helps you save money or stay on top of your bills, you can support future development — or reach out if you're looking for a developer to build a **mobile app (Flutter)** or **website**:

- **Support Globally (Ko-fi / PayPal & Cards):** [ko-fi.com/abudan](https://ko-fi.com/abudan)
- **Support in Indonesia (QRIS / E-Wallet) & Freelance Hub:** [lynk.id/abudan](https://lynk.id/abudan)
- **Portfolio:** [abudan.my.id](https://www.abudan.my.id)

---

## License

SubWise is free and open-source software licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see the [LICENSE](LICENSE) file for details.
