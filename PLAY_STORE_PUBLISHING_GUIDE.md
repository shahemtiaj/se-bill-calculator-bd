# SE Bill Calculator BD — Google Play Store Publishing Guide

This guide provides end-to-end instructions for publishing and resubmitting **SE Bill Calculator BD** (`com.se.billcalculatorbd`) on Google Play Console, specifically addressing Google Play's **Misleading Claims** and **Government Information Source** policy requirements.

---

## Prerequisites Before You Begin
1. An active **Google Play Developer Account**.
2. Generated release keystore (`upload-keystore.jks`) placed in `android/app/` with credentials configured in `android/key.properties`.
3. The production Android App Bundle (`app-release.aab`, version `1.1.0+2`).
4. The assets located in the `store_assets/` directory.
5. A publicly accessible URL hosting `store_assets/privacy/privacy_policy.html` (e.g. on GitHub Pages).

---

## Step-by-Step Publishing & Re-submission Process

### Step 1: Create App in Play Console (or Open Existing App)
1. Log in to [Google Play Console](https://play.google.com/console).
2. Select **SE Bill Calculator BD** from your app list (or click **Create app** if starting fresh).

### Step 2: Enter App Name
1. Ensure the **App name** is:
   ```text
   SE Bill Calculator BD
   ```
   *(21 characters, within the 30-character limit)*.

### Step 3: Select Default Language
1. Select **Bengali - bn-BD** as the default language.
   *(English is configured as the secondary translation)*.

### Step 4: Select App Type
1. Under **App or game**, select **App**.
2. Under **Free or paid**, select **Free**.

### Step 5: Select Category & Store Settings
1. Navigate to **Store presence** > **Store settings**.
2. Under **App category**, select:
   - **App / Game:** App
   - **Category:** Tools
3. Under **Manage tags**, add tags such as **Productivity** or **Tools**.
4. In **Store listing contact details**:
   - Provide your valid developer **Email address**.
   - (Optional) Enter your website URL.

### Step 6: Upload App Icon
1. In the left navigation, open **Store presence** > **Main store listing**.
2. Under **App icon**, upload:
   ```
   store_assets/icon/play_store_icon_512.png
   ```
   *(512 × 512 px, 32-bit PNG, max 1MB)*.

### Step 7: Upload Feature Graphic
1. In the **Main store listing** page under **Feature graphic**, upload:
   ```
   store_assets/feature_graphic/feature_graphic_1024x500.png
   ```
   *(1024 × 500 px, JPEG or 24-bit PNG)*.

### Step 8: Upload Screenshots
1. Under **Phone screenshots**, upload all 7 screenshots from `store_assets/screenshots/`:
   - `01_home.png`
   - `02_residential.png`
   - `03_commercial.png`
   - `04_irrigation.png`
   - `05_breakdown.png`
   - `06_history.png`
   - `07_appliances.png`
   *(All formatted at 1080 × 2280 px)*.

### Step 9: Add Short Description
1. Paste the content of `store_assets/listing/short_description_bn.txt`:
   ```text
   বাংলাদেশের আবাসিক, বাণিজ্যিক ও সেচের বিদ্যুৎ বিল সহজে হিসাব করুন।
   ```
   *(65 characters, within the 80-character limit)*.
2. In the English translation tab, paste `store_assets/listing/short_description_en.txt`:
   ```text
   Calculate Bangladesh residential, commercial and irrigation electricity bills.
   ```
   *(78 characters, within the 80-character limit)*.

### Step 10: Add Full Description (POLICY FIX INCLUDED)
> [!IMPORTANT]
> To comply with Google's **Misleading Claims & Government Information Source** policy, the full descriptions now have the independent non-affiliation disclaimer and official Power Division and BERC URLs placed prominently at the **VERY TOP**.
1. In the Bengali listing tab, copy and paste the entire text from:
   ```
   PLAY_STORE_FULL_DESCRIPTION_BN.txt
   ```
   *(or `store_assets/listing/description_bn.txt`)*
2. In the English listing tab, copy and paste the entire text from:
   ```
   PLAY_STORE_FULL_DESCRIPTION_EN.txt
   ```
   *(or `store_assets/listing/description_en.txt`)*
3. Click **Save** at the bottom right.

---

### Step 11: Government Apps Declaration (CRITICAL)
1. In the left navigation, go to **Policy and programs** > **App content**.
2. Find **Government apps** and click **Start** or **Manage**.
3. When asked: *"Does your app represent or act on behalf of a government entity?"*
   - Select: **"No"**
   - *(SE Bill Calculator BD is an independent utility tool; choosing "No" confirms you do not claim to be a government body)*.
4. Click **Save**.

### Step 12: Add Privacy Policy URL
1. In **Policy and programs** > **App content**, click **Start** on **Privacy policy**.
2. Enter your live URL where `store_assets/privacy/privacy_policy.html` is hosted (replace `PRIVACY_POLICY_URL_HERE`).
3. Click **Save**.

### Step 13: Complete Data Safety Questionnaire
1. In **App content**, click **Start** under **Data safety**.
2. Answer the questions:
   - Does your app collect or share any of the required user data types? **No**
   - Is all of the user data collected by your app encrypted in transit? **N/A** (No data collected)
3. Review the summary: Play Console displays **"No data collected"** and **"No data shared"**.
4. Click **Save** and submit.

### Step 14: Complete Content Rating (IARC)
1. In **App content**, click **Start** under **Content ratings**.
2. Enter your contact email address.
3. Select the category: **Utility, Productivity, Communication, or Other**.
4. Answer the questionnaire: **No** to violence, sexual content, profanity, drugs, and location sharing.
5. Click **Save**, review summary, and click **Submit**. (Expected rating: PEGI 3 / ESRB Everyone).

### Step 15: Complete Target Audience
1. In **App content**, click **Start** under **Target audience and content**.
2. Check **18 and over**.
3. Under **Appeal to children**, select **No**.
4. Click **Save**.

### Step 16: Complete Ads Declaration
1. In **App content**, click **Start** under **Ads**.
2. Select **"No, my app does not contain ads"**.
3. Click **Save**.

### Step 17: Complete Financial Features Declaration
1. In **App content**, click **Start** under **Financial features**.
2. Select **"My app doesn't provide any financial features"**.
3. Click **Save**.

### Step 18: Complete App Access Declaration
1. In **App content**, click **Start** under **App access**.
2. Select **"All functionality is available without special access"**.
3. Click **Save**.

---

### Step 19: Create New Release & Upload App Bundle (v1.1.1+3)
1. In the left sidebar, navigate to the track you are publishing:
   - For **Closed testing**: **Release** > **Testing** > **Closed testing** > **Manage track**
   - For **Production** (or Resubmission): **Release** > **Production**
2. Click **Create new release**.
3. Ensure **Google Play App Signing** is active.
4. Upload the newly built release bundle:
   ```
   build/app/outputs/bundle/release/app-release.aab
   ```
5. Set Release name:
   ```text
   1.1.1 (3)
   ```
6. Paste the Release notes:
   ```text
   <bn-BD>
   - বিদ্যুৎ বিভাগ ও বিইআরসি (BERC) অফিশিয়াল সরকারি গ্যাজেট ও নোটিশের সরাসরি লিংক সংযোজন।
   - সম্পূর্ণ স্বাধীন ও নিরপেক্ষ ইউটিলিটি অ্যাপ সম্পর্কিত নীতি ও তথ্যের উৎস বিভাগ হালনাগাদ।
   </bn-BD>
   <en-US>
   - Added official Power Division and BERC government regulatory notice links and independent utility disclaimers.
   - Enhanced in-app Tariff Details, About, and Disclaimer screens with direct verification URLs.
   </en-US>
   ```
7. Click **Next**, review the release checks, and click **Save**.

---

### Step 20: How to Respond to Google Play Policy Notice / Appeal
When submitting this update or replying to Google's policy notification:

> **Template Response for Google Play Review Team:**
>
> Dear Google Play App Review Team,
>
> Thank you for your feedback regarding our app **SE Bill Calculator BD** (`com.se.billcalculatorbd`).
>
> We have addressed the concerns under the **Missing Source Link for Government Information** policy as follows:
>
> 1. **Prominent Non-Affiliation Disclaimer:**
>    At the very beginning of both the Store Listing Full Descriptions (Bangla and English), Privacy Policy, and in-app screens (Disclaimer, About, Tariff Details), we explicitly declare that SE Bill Calculator BD is an independent utility tool and is NOT affiliated with, authorized by, or endorsed by the Government of Bangladesh, Power Division, Bangladesh Energy Regulatory Commission (BERC), DESCO, DPDC, BPDB, BREB/Palli Bidyut, NESCO, or WZPDCL.
>
> 2. **Official Government Source URLs Prominently at the Very Top:**
>    We have provided direct, accessible, and verified official government/regulatory URLs directly at the top of the description before the feature list:
>    - **Official Government Source — Power Division:** `https://powerdivision.gov.bd/pages/static-pages/694032a035ce18e1c055f992`
>    - **Bangladesh Energy Regulatory Commission (BERC) — Official Notices:** `https://berc.org.bd/pages/notices`
>    - **BERC Retail Tariff Notice:** `https://berc.org.bd/pages/notices/%E0%A6%AC%E0%A6%BF%E0%A6%A6%E0%A7%8D%E0%A6%AF%E0%A7%81%E0%A6%A4%E0%A7%87%E0%A6%B0-%E0%A6%96%E0%A7%81%E0%A6%9A%E0%A6%B0%E0%A6%BE-%E0%A6%AE%E0%A7%82%E0%A6%B2%E0%A7%8D%E0%A6%AF%E0%A6%B9%E0%A6%BE%E0%A6%B0-%E0%A6%B8%E0%A6%82%E0%A6%B6%E0%A7%8B%E0%A6%A7%E0%A6%A8-%E0%A6%AC%E0%A6%BF%E0%A6%9C%E0%A7%8D%E0%A6%9E%E0%A6%AA%E0%A7%8D%E0%A6%A4%E0%A6%BF-y9pupl-6a21604d265639b451fd0775`
>
> 3. **In-App Transparency & Verification:**
>    Inside the app, users can tap direct buttons on the Tariff Details, Disclaimer, and About screens to open the official Power Division and BERC web pages in their external browser.
>
> 4. **Government Apps Declaration:**
>    In Google Play Console > App Content > Government Apps, we have selected "No", confirming this app does not represent or act on behalf of a government entity.
>
> 5. **Release Signed AAB:**
>    The uploaded AAB is signed with our valid release upload key.
>
> Thank you for reviewing our updated submission.
