<div align="center">

<img src=".github/assets/banner.png" alt="SE Bill Calculator BD: এ মাসে বিল কত আসবে? এখনই জেনে নিন" width="100%">

<br>

<a href="https://play.google.com/store/apps/details?id=com.se.billcalculatorbd">
  <img src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png" alt="Get it on Google Play" height="84">
</a>

<br>

![Version](https://img.shields.io/badge/version-1.3.0-2563EB?style=flat-square)
![Platform](https://img.shields.io/badge/platform-Android-0B1F4D?style=flat-square&logo=android&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-3.x-1A45A5?style=flat-square&logo=flutter&logoColor=white)
![Tariff](https://img.shields.io/badge/BERC%20tariff-June%202026-2563EB?style=flat-square)
![Offline](https://img.shields.io/badge/works-offline-166534?style=flat-square)
![Languages](https://img.shields.io/badge/বাংলা%20%7C%20English-0B1F4D?style=flat-square)

**বাংলাদেশের বিদ্যুৎ বিল হিসাব করার সহজ অ্যাপ**<br>
Know your electricity bill before it arrives.

[Download](#download) · [Screenshots](#screenshots) · [Features](#features) · [How the bill is calculated](#how-the-bill-is-calculated) · [Build from source](#build-from-source)

</div>

---

## কেন এই অ্যাপ

মাসের শেষে বিদ্যুৎ বিল দেখে অবাক হওয়ার দিন শেষ। মিটারের ইউনিট লিখলেই অ্যাপটি বিইআরসির সর্বশেষ রেট দিয়ে পুরো বিল হিসাব করে দেয়: কোন ধাপে কত ইউনিট, ডিমান্ড চার্জ, মিটার ভাড়া, ভ্যাট, সব আলাদা করে। ইন্টারনেট লাগে না, কোনো অ্যাকাউন্টও খুলতে হয় না।

**In English:** SE Bill Calculator BD estimates your monthly electricity bill in Bangladesh using the official BERC retail tariff. Type the units from your meter and see the full bill, slab by slab, in Bangla or English. Everything runs on your phone; nothing is sent anywhere.

## Download

<a href="https://play.google.com/store/apps/details?id=com.se.billcalculatorbd"><img src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png" alt="Get it on Google Play" height="64"></a>

Free, no ads, no sign-up. The Play Store build can be a version behind this repository while Google reviews an update.

## Screenshots

<table>
  <tr>
    <td><img src="store_assets/play-store-screenshots/bn/01-bill-estimate.png" alt="Live bill estimate"></td>
    <td><img src="store_assets/play-store-screenshots/bn/02-breakdown.png" alt="Bill breakdown"></td>
    <td><img src="store_assets/play-store-screenshots/bn/03-slabs.png" alt="Slab by slab energy charge"></td>
  </tr>
  <tr>
    <td><img src="store_assets/play-store-screenshots/bn/04-history.png" alt="Monthly history and comparison"></td>
    <td><img src="store_assets/play-store-screenshots/bn/05-prepaid.png" alt="Prepaid recharge calculator"></td>
    <td><img src="store_assets/play-store-screenshots/bn/06-language-theme.png" alt="Bangla and English, light and dark"></td>
  </tr>
</table>

## Features

<table>
  <tr>
    <td width="50%" valign="top">
      <h4>Live bill estimate</h4>
      Type the units (or your previous and current meter reading) and the total updates instantly, with a hint showing where the next, dearer slab starts.
    </td>
    <td width="50%" valign="top">
      <h4>Every charge, explained</h4>
      Energy charge slab by slab, demand charge, meter rent, VAT, prepaid rebate, late payment surcharge and arrears, each on its own line.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h4>All low-voltage connections</h4>
      Residential (LT-A), commercial (LT-E) with peak / off-peak rates, irrigation (LT-B), small industry, construction, institutions, street lights, EV charging and temporary connections.
    </td>
    <td valign="top">
      <h4>"What if" savings</h4>
      See how much 20 fewer units would save, or 20 more would cost, including when that pushes you into the next slab.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h4>History and comparison</h4>
      Save calculations, compare this month with the last one and see the last three months on a chart. Swipe to delete, with undo.
    </td>
    <td valign="top">
      <h4>Handy tools</h4>
      Prepaid recharge calculator (how much actually reaches your meter), appliance usage estimator and the full BERC rate chart.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h4>Bangla first</h4>
      Natural Bangla throughout with Bangla numerals and a one-tap switch to English. Bundled fonts: Hind Siliguri for Bangla, Poppins for English.
    </td>
    <td valign="top">
      <h4>Private and offline</h4>
      The app asks for no internet permission, no account, no ads, no analytics. History stays on the device.
    </td>
  </tr>
</table>

Works with every distribution company: **DESCO, DPDC, BREB (Palli Bidyut), BPDB, NESCO and WZPDCL**.

## How the bill is calculated

Rates follow the BERC retail electricity tariff effective from the **June 2026** billing cycle.

**Residential (LT-A), energy charge per unit**

| Monthly usage | Rate |
|---|---|
| Lifeline: total 50 units or less | ৳4.63 for every unit |
| 0 – 75 units | ৳5.26 |
| 76 – 200 units | ৳8.50 |
| 201 – 300 units | ৳9.10 |
| 301 – 400 units | ৳9.62 |
| 401 – 600 units | ৳15.01 |
| 601+ units | ৳17.35 |

Above 50 units the lifeline rate no longer applies and billing starts from the first slab.

**Other connections**

| Connection | Flat rate / unit | Peak (5–11 PM) | Off-peak | Demand charge / kW |
|---|---|---|---|---|
| Residential LT-A | slabs above | – | – | ৳42 |
| Irrigation LT-B | ৳6.04 | – | – | ৳42 |
| Small industry LT-C1 | ৳12.73 | ৳15.27 | ৳11.45 | ৳48 |
| Construction LT-C2 | ৳18.09 | – | – | ৳120 |
| Institutions LT-D1 | ৳9.05 | – | – | ৳60 |
| Street light & water pump LT-D2 | ৳11.46 | – | – | ৳90 |
| EV charging LT-D3 | ৳11.36 | ৳14.20 | ৳10.22 (৳9.09 at 5–9 AM) | ৳90 |
| Commercial LT-E | ৳15.36 | ৳18.43 | ৳13.82 | ৳90 |
| Temporary LT-T | ৳23.81 | – | – | ৳120 |

**Total bill**

```
subtotal  = energy charge + demand charge (sanctioned load × rate) + meter rent (৳40 single phase / ৳250 three phase)
VAT       = 5% of subtotal
prepaid   = 0.5% rebate on the subtotal (prepaid meters only)
late fee  = 5% of the subtotal, once (optional)
total     = subtotal + VAT − prepaid rebate + late fee + arrears
```

Every rate lives in [`lib/data/repositories/tariff_repository.dart`](lib/data/repositories/tariff_repository.dart), and [`test/v1_2_0_fixes_test.dart`](test/v1_2_0_fixes_test.dart) checks the results against the official BERC table.

## Build from source

Requires the Flutter SDK (3.x, Dart 3).

```bash
git clone https://github.com/shahemtiaj/se-bill-calculator-bd.git
cd se-bill-calculator-bd
flutter pub get
flutter test        # 62 tests: calculator, tariff table, compatibility, UI
flutter run
```

**Release builds** are signed with a private upload key that is not part of this repository. To sign your own build, copy `android/key.properties.example` to `android/key.properties`, point it at your keystore, then run `flutter build appbundle --release`. Keystores and `key.properties` are excluded by `.gitignore`.

<details>
<summary><b>Project structure</b></summary>

```
lib/
├── core/            theme, colours, Bangla/English text, saved preferences
├── data/            tariff plans, distribution companies, bill history
├── domain/          bill and prepaid recharge calculators
└── presentation/    screens and shared UI widgets
test/                unit, compatibility and widget tests
store_assets/        Play Store listing text, screenshots, graphics, privacy policy
```

</details>

## Privacy

The app collects no personal data, has no ads or analytics, and needs no account. Saved bills and settings are stored only on your phone. Read the full [privacy policy](https://shahemtiaj.github.io/se-bill-calculator-bd/privacy-policy/).

## Disclaimer

SE Bill Calculator BD is an independent app. It is not affiliated with or endorsed by the Government of Bangladesh, BERC or any electricity distribution company. Results are estimates; your official bill may differ because of meter readings, adjustments or company rules. Official tariff notices: [berc.org.bd](https://berc.org.bd/pages/notices).

## Credits

Made by **[Shah Emtiaj](https://shahemtiaj.com)** · [GitHub](https://github.com/shahemtiaj)

Fonts: [Hind Siliguri](https://fonts.google.com/specimen/Hind+Siliguri) by Indian Type Foundry ([OFL 1.1](assets/fonts/OFL.txt)) and [Poppins](https://fonts.google.com/specimen/Poppins) by Indian Type Foundry ([OFL 1.1](assets/fonts/OFL-Poppins.txt)).

<sub>© 2026 Shah Emtiaj. All rights reserved. Google Play and the Google Play logo are trademarks of Google LLC.</sub>
