# Taka Gelo Koi (টাকা গেল কই ?)

A minimal, professional cross-platform **Android & iOS** finance manager built with Flutter, inspired by [taka-gelo-koi.vercel.app](https://taka-gelo-koi.vercel.app/).

## Key Features

- **3 Dedicated Dashboard Modes**:
  - **Daily (`দৈনন্দিন জীবন`)**: Track daily income and expenses (groceries, rent, bills, transport) with category breakdowns.
  - **Business (`ব্যবসায়িক হিসাব`)**: Track sales, operating expenses, customer payments, net profit/loss, profit margin %, and revenue filtering.
  - **Study (`পড়াশোনার খরচ`)**: Separate academic costs (semester fees, books, mess rent) from pocket money, with monthly budget limits and progress tracking.
- **Minimal Dark & Light Themes**: Deep obsidian-navy dark mode (default) and clean off-white light mode with indigo-violet (`#4F46E5`) accents.
- **Bilingual (`বাংলা` / `English`)**: Switch UI language anytime.
- **Live Trial / Sample Data & Local Persistence**: Works offline immediately using `shared_preferences`, with one-tap demo data loading and JSON/CSV export.
- **Custom Analytics**: Cashflow comparison chart, category donut chart, and spending insights.

## Running Locally

If the native Gradle/Xcode wrapper files haven't been generated yet, generate them without overwriting `lib/`, `test/`, or `pubspec.yaml`:

```bash
flutter create . --platforms=android,ios
flutter pub get
flutter test
flutter run
```

> **Note on iOS builds on Windows:** You can develop and test Android directly on Windows. For building and signing the iOS `.ipa`, use macOS/Xcode or a CI service like Codemagic or GitHub Actions macOS runners.
