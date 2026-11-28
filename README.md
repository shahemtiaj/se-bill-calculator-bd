# SE Bill Calculator BD

**বাংলাদেশের বিদ্যুৎ বিল হিসাব করার অ্যাপ।** মিটারের ইউনিট লিখুন, সাথে সাথে বিল কত আসবে দেখুন।

An offline Android app that estimates your monthly electricity bill in Bangladesh using the official BERC retail tariff (effective June 2026). Available in Bangla and English.

<p>
  <img src="store_assets/play-store-screenshots/01-bill-estimate.png" width="200" alt="Bill estimate screen">
  <img src="store_assets/play-store-screenshots/02-breakdown.png" width="200" alt="Bill breakdown screen">
  <img src="store_assets/play-store-screenshots/04-history.png" width="200" alt="History screen">
  <img src="store_assets/play-store-screenshots/05-prepaid.png" width="200" alt="Prepaid recharge screen">
</p>

## Features

- **Live bill estimate** for residential, commercial, irrigation and other LT connections, as you type the units
- **Full breakdown**: energy charge slab by slab, demand charge, meter rent, VAT, prepaid rebate, late payment surcharge and arrears
- **Peak / off-peak (time-of-use) rates** for commercial connections
- **"What if" view**: how much 20 fewer or more units would change the bill
- **History**: save calculations and compare month to month
- **Tools**: prepaid recharge calculator, appliance usage estimator, full BERC rate chart
- Bangla and English, light and dark mode
- Works fully offline; collects no personal data

## Tariff source

Rates come from the Bangladesh Energy Regulatory Commission (BERC) retail electricity tariff notice, effective from the June 2026 billing cycle. See [`lib/data/repositories/tariff_repository.dart`](lib/data/repositories/tariff_repository.dart) for every rate and [`test/v1_2_0_fixes_test.dart`](test/v1_2_0_fixes_test.dart) for checks against the official table.

This is an independent app. It is not affiliated with or endorsed by the Government of Bangladesh, BERC or any electricity distribution company, and results are estimates, not official bills.

## Build

Requires Flutter 3.x (Dart 3).

```bash
flutter pub get
flutter test
flutter run
```

### Release signing

Release builds are signed with a private upload key that is **not** in this repository. To build a signed release yourself, copy `android/key.properties.example` to `android/key.properties`, point it at your own keystore, then run:

```bash
flutter build appbundle --release
```

Never commit `key.properties` or any `.jks` / `.keystore` file; `.gitignore` already excludes them.

## Project layout

```
lib/
  core/          theme, colours, localization (Bangla/English), preferences
  data/          tariff plans, distribution companies, saved history
  domain/        bill and prepaid recharge calculators
  presentation/  screens and widgets
test/            calculator, compatibility and widget tests
store_assets/    Play Store listing text, screenshots and graphics
```

## Credits

- Developed by [Shah Emtiaj](https://shahemtiaj.com)
- Bangla font: [Hind Siliguri](https://fonts.google.com/specimen/Hind+Siliguri), SIL Open Font License 1.1 (see `assets/fonts/OFL.txt`)
- [Privacy policy](privacy_policy.html)

© 2026 Shah Emtiaj. All rights reserved.
