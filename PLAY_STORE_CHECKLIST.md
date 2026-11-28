# SE Bill Calculator BD — Google Play Store Launch Checklist

This checklist tracks all production publishing requirements and policy compliance for **SE Bill Calculator BD** (`com.se.billcalculatorbd`) on Google Play Console.

---

## 1. App Details
- [x] **App Name:** `SE Bill Calculator BD` (21/30 characters)
- [x] **Package Name / Application ID:** `com.se.billcalculatorbd`
- [x] **Category:** Application > Tools
- [x] **Default Language:** Bengali (Bangladesh) — `bn-BD`
- [x] **Secondary Language:** English (United States) — `en-US`
- [x] **Tags / Keywords:** Utility, Electricity Bill, Calculator, Bangladesh, Energy
- [x] **Developer Credit:** Built with ❤️ by Shah Emtiaj (© 2026 Shah Emtiaj)

---

## 2. Store Listing Assets & Descriptions (Policy Compliant)
- [x] **App Icon (512x512 PNG, 32-bit):** `store_assets/icon/play_store_icon_512.png`
- [x] **Feature Graphic (1024x500 PNG):** `store_assets/feature_graphic/feature_graphic_1024x500.png`
- [x] **Phone Screenshots (1080x2280 PNG, 7 required screens):**
  - [x] `store_assets/screenshots/01_home.png` — Main screen with category selection cards
  - [x] `store_assets/screenshots/02_residential.png` — Residential calculator & 50-unit lifeline callout
  - [x] `store_assets/screenshots/03_commercial.png` — Commercial & Office flat and peak/off-peak rates
  - [x] `store_assets/screenshots/04_irrigation.png` — Agricultural/irrigation pump tariff card
  - [x] `store_assets/screenshots/05_breakdown.png` — Transparent bill breakdown & slab summary
  - [x] `store_assets/screenshots/06_history.png` — Offline monthly bill history & comparison
  - [x] `store_assets/screenshots/07_appliances.png` — Appliance energy consumption estimator
- [x] **Short Description (Bangla):** `store_assets/listing/short_description_bn.txt` (65/80 characters)
- [x] **Short Description (English):** `store_assets/listing/short_description_en.txt` (78/80 characters)
- [x] **Full Description (Bangla):** `store_assets/listing/description_bn.txt` (3,483/4000 characters)
  - *Contains Government non-affiliation disclaimer & verified BERC URLs placed prominently at the very top.*
- [x] **Full Description (English):** `store_assets/listing/description_en.txt` (3,707/4000 characters)
  - *Contains Government non-affiliation disclaimer & verified BERC URLs placed prominently at the very top.*

---

## 3. App Content & Policy Declarations (Critical for Google Play Approval)
- [x] **Government Apps Declaration:**
  - Question: *"Does your app represent or act on behalf of a government entity?"*
  - **Selection: "No"**
  - Rationale: The app is an independent calculation tool developed by Shah Emtiaj. It calculates bills based on publicly available Bangladesh Energy Regulatory Commission (BERC) gazette notices.
- [x] **Government Information Source Links:**
  - Official Government Source — Power Division: `https://powerdivision.gov.bd/pages/static-pages/694032a035ce18e1c055f992`
  - BERC Official Notices Archive: `https://berc.org.bd/pages/notices`
  - BERC Retail Tariff Revision Notice: `https://berc.org.bd/pages/notices/%E0%A6%AC%E0%A6%BF%E0%A6%A6%E0%A7%8D%E0%A6%AF%E0%A7%81%E0%A6%A4%E0%A7%87%E0%A6%B0-%E0%A6%96%E0%A7%81%E0%A6%9A%E0%A6%B0%E0%A6%BE-%E0%A6%AE%E0%A7%82%E0%A6%B2%E0%A7%8D%E0%A6%AF%E0%A6%B9%E0%A6%BE%E0%A6%B0-%E0%A6%B8%E0%A6%82%E0%A6%B6%E0%A7%8B%E0%A6%A7%E0%A6%A8-%E0%A6%AC%E0%A6%BF%E0%A6%9C%E0%A7%8D%E0%A6%9E%E0%A6%AA%E0%A7%8D%E0%A6%A4%E0%A6%BF-y9pupl-6a21604d265639b451fd0775`
  - BERC Website: `https://berc.org.bd/`
- [x] **Privacy Policy URL:** Enter live URL hosting `store_assets/privacy/privacy_policy.html` (live: https://sebillcalculator.blogspot.com/p/privacy-policy-se-bill-calculator-bd.html)
- [x] **Data Safety Declaration:**
  - Data collected: **No data collected**
  - Data shared: **No data shared**
  - Local processing: All calculations and history are stored locally on device via `shared_preferences`.
  - Security practices: No user data leaves the device.
- [x] **Ads Declaration:**
  - App contains ads: **No** ("My app does not contain ads")
- [x] **Target Audience and Content:**
  - Target age group: **18 and over** (General Audience / Household Utility)
  - Not directed primarily to children under 13 ("No" to unintentionally appeal to children)
- [x] **Content Rating (IARC Questionnaire):**
  - Category: Utility / Productivity / Tools
  - Violence: None
  - Sexual content: None
  - Language: None
  - Controlled substances: None
  - Miscellaneous: Does not share user location, does not allow user interactions
  - Expected Rating: **Everyone / PEGI 3 / USK 0**
- [x] **Financial Features Declaration:**
  - Declaration: **"My app doesn't provide any financial features"**
  - Clarification: Independent utility calculator for estimation purposes only. Does not offer banking, loans, payment processing, or investment services.
- [x] **App Access:**
  - Selection: **"All functionality is available without special access"**
  - No credentials, login, or subscriptions needed.

---

## 4. Release & Technical Requirements
- [x] **Production Version:** `1.2.0+4` (`versionName`: `1.2.0`, `versionCode`: `4`; must be higher than every code already uploaded to Play)
- [x] **Android Target SDK:** `targetSdk = 36` (Android 16 compliance for 2026 Play Store requirements)
- [x] **Android Compile SDK:** `compileSdk = 36`
- [x] **Minimum SDK:** `minSdk = 24` (Android 7.0+; Flutter default, confirmed in the built manifest)
- [x] **Release App Bundle (AAB):** `build/app/outputs/bundle/release/app-release.aab`
- [x] **Google Play App Signing & Upload Key:**
  - Configured in `android/app/build.gradle.kts` to strictly use `signingConfigs.release` (debug fallback eliminated).
  - Release upload keystore: `android/app/upload-keystore.jks` (Alias: `upload`, 2048-bit RSA, valid until 2054).
  - Keystore configuration: `android/key.properties`.
  - `.gitignore`: Secures `android/key.properties`, `*.keystore`, and `*.jks`.
- [x] **In-App Government Source Transparency:**
  - `TariffDetailsScreen`: Features prominent Government Regulatory Source Card with direct buttons to launch BERC official portal and June 2026 Gazette notice.
  - `DisclaimerScreen`: Dedicated screen detailing non-affiliation with DESCO, DPDC, BPDB, BREB, NESCO, WZPDCL, or Government of Bangladesh, and listing verified BERC source links.
  - `AboutScreen`: Clarifies independent developer credentials and regulatory data lineage.
  - `SettingsScreen`: Direct navigation to Disclaimer & About screens with clickable official links.
- [x] **64-bit Architecture Support:** Includes `arm64-v8a` and `x86_64` alongside 32-bit `armeabi-v7a`.
- [x] **16 KB Memory Page Size Support:** Android 15/16 NDK compatibility built-in with Flutter 3.47+ engine.
- [x] **Zero Dangerous Permissions:** `AndroidManifest.xml` contains 0 sensitive permissions.

---

## 5. Google Play Closed Testing Requirement (Personal Accounts)
> [!IMPORTANT]
> For personal developer accounts created after November 13, 2023, Google Play requires:
> 1. **Minimum 12 testers** who have opted in to your closed test.
> 2. Testers must remain opted in continuously for **at least 14 consecutive days**.
> 3. After completing the 14 days, you can apply for **Production Access** in Play Console.

### Testing Plan:
- [ ] **Internal Testing:** Upload initial release to Internal Testing track for immediate team validation.
- [ ] **Closed Testing Track:** Create closed test track, invite 12+ opt-in testers via email list or Google Group.
- [ ] **14-Day Monitoring:** Ensure testers install and launch the app across the 14-day testing period.
- [ ] **Production Access Application:** Submit feedback summary and answers in Play Console dashboard to unlock Production release.

---

## 6. Final Quality Assurance (QA) Checklist
- [x] **Crash Test:** Clean execution, zero unhandled exceptions.
- [x] **Overflow Test:** Responsive layouts verified with no pixel overflow on standard and compact viewports.
- [x] **Bangla Language Test:** Complete localized terminology, correct glyph rendering, and accurate currency formatting (`৳`).
- [x] **English Language Test:** Fluid bilingual toggle with accurate English strings.
- [x] **Light & Dark Theme Test:** High-contrast Material 3 surfaces, legible text in both modes.
- [x] **Offline Operation Test:** 100% features function without active internet connectivity.
- [x] **Legal Disclaimers:** Explicitly states calculation is an estimate and not an official distribution bill.
- [x] **Misleading Claims Audit:** Passed — no government-impersonating phrases, full source URL provided.
