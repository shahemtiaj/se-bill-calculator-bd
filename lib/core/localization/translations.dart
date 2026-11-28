enum AppLanguage {
  bangla,
  english,
}

class Translations {
  Translations._();

  static const Map<String, Map<AppLanguage, String>> _strings = {
    // App & Branding
    'app_name': {
      AppLanguage.bangla: 'SE Bill Calculator BD',
      AppLanguage.english: 'SE Bill Calculator BD',
    },
    'app_subtitle': {
      AppLanguage.bangla: 'বাংলাদেশের বিদ্যুৎ বিলের হিসাব',
      AppLanguage.english: 'Bangladesh Electricity Bill Calculator',
    },
    'tagline': {
      AppLanguage.bangla: 'এ মাসে কত ইউনিট খরচ হয়েছে লিখুন, সাথে সাথেই দেখুন বিল কত আসবে',
      AppLanguage.english: 'Enter your monthly electricity usage and instantly understand your estimated bill.',
    },

    // Navigation Tabs
    'tab_calculate': {
      AppLanguage.bangla: 'হিসাব',
      AppLanguage.english: 'Calculate',
    },
    'tab_history': {
      AppLanguage.bangla: 'ইতিহাস',
      AppLanguage.english: 'History',
    },
    'tab_appliances': {
      AppLanguage.bangla: 'যন্ত্রপাতি',
      AppLanguage.english: 'Appliances',
    },
    'tab_settings': {
      AppLanguage.bangla: 'সেটিংস',
      AppLanguage.english: 'Settings',
    },
    'tab_tools': {
      AppLanguage.bangla: 'টুলস',
      AppLanguage.english: 'Tools',
    },

    // Units and Labels
    'currency_symbol': {
      AppLanguage.bangla: '৳',
      AppLanguage.english: '৳',
    },
    'units': {
      AppLanguage.bangla: 'ইউনিট',
      AppLanguage.english: 'Units',
    },
    'unit_kwh': {
      AppLanguage.bangla: 'kWh',
      AppLanguage.english: 'kWh',
    },
    'load_kw': {
      AppLanguage.bangla: 'kW',
      AppLanguage.english: 'kW',
    },

    // Main Categories
    'cat_residential': {
      AppLanguage.bangla: 'আবাসিক',
      AppLanguage.english: 'Residential',
    },
    'cat_residential_desc': {
      AppLanguage.bangla: 'বাসাবাড়ি ও ফ্ল্যাট · LT-A',
      AppLanguage.english: 'Home & Apartment · LT-A',
    },
    'cat_commercial': {
      AppLanguage.bangla: 'দোকান ও অফিস',
      AppLanguage.english: 'Commercial & Office',
    },
    'cat_commercial_desc': {
      AppLanguage.bangla: 'দোকান, অফিস ও ব্যবসা · LT-E',
      AppLanguage.english: 'Shop, Office, Business · LT-E',
    },
    'cat_irrigation': {
      AppLanguage.bangla: 'সেচ ও কৃষি পাম্প',
      AppLanguage.english: 'Irrigation / Agriculture',
    },
    'cat_irrigation_desc': {
      AppLanguage.bangla: 'কৃষিকাজ ও সেচ পাম্প · LT-B',
      AppLanguage.english: 'Agricultural Pump · LT-B',
    },
    'other_categories': {
      AppLanguage.bangla: 'অন্যান্য সংযোগ',
      AppLanguage.english: 'Other Connections',
    },
    'other_categories_desc': {
      AppLanguage.bangla: 'ছোট কারখানা, মসজিদ-স্কুল, ইভি চার্জিং ইত্যাদি',
      AppLanguage.english: 'Small Industry, Institutional, EV, etc.',
    },
    'category_selection_title': {
      AppLanguage.bangla: 'সংযোগের ধরন বেছে নিন',
      AppLanguage.english: 'Select Connection Category',
    },

    // Commercial & Usage Type
    'usage_type': {
      AppLanguage.bangla: 'রেটের ধরন',
      AppLanguage.english: 'Usage Type',
    },
    'commercial_flat': {
      AppLanguage.bangla: 'একই রেট (ফ্ল্যাট)',
      AppLanguage.english: 'Flat Rate',
    },
    'commercial_tou': {
      AppLanguage.bangla: 'পিক / অফ-পিক',
      AppLanguage.english: 'Peak / Off-Peak',
    },
    'peak_units': {
      AppLanguage.bangla: 'পিক সময়ের ইউনিট',
      AppLanguage.english: 'Peak Usage (Units)',
    },
    'peak_units_hint': {
      AppLanguage.bangla: 'যেমন: ৫০',
      AppLanguage.english: 'e.g. 50',
    },
    'off_peak_units': {
      AppLanguage.bangla: 'অফ-পিক সময়ের ইউনিট',
      AppLanguage.english: 'Off-Peak Usage (Units)',
    },
    'off_peak_units_hint': {
      AppLanguage.bangla: 'যেমন: ১৫০',
      AppLanguage.english: 'e.g. 150',
    },
    'peak_hours_badge': {
      AppLanguage.bangla: 'বিকাল ৫টা থেকে রাত ১১টা পিক সময় ({peak}/ইউনিট), বাকি সময় অফ-পিক ({offpeak}/ইউনিট)',
      AppLanguage.english: 'Peak: 5 PM – 11 PM ({peak}/unit) | Off-Peak: {offpeak}/unit',
    },
    'irrigation_badge': {
      AppLanguage.bangla: 'সেচের জন্য সরকারি ভর্তুকির রেট: প্রতি ইউনিট {rate}',
      AppLanguage.english: 'Subsidized Agricultural Rate: {rate} / unit',
    },

    // Calculator Form
    'calculation_mode': {
      AppLanguage.bangla: 'কীভাবে হিসাব করবেন',
      AppLanguage.english: 'Calculation Mode',
    },
    'mode_simple': {
      AppLanguage.bangla: 'সরাসরি ইউনিট',
      AppLanguage.english: 'Simple Mode',
    },
    'mode_meter_reading': {
      AppLanguage.bangla: 'মিটার রিডিং',
      AppLanguage.english: 'Meter Reading',
    },
    'billing_type': {
      AppLanguage.bangla: 'মিটারের ধরন',
      AppLanguage.english: 'Billing Type',
    },
    'postpaid': {
      AppLanguage.bangla: 'পোস্টপেইড',
      AppLanguage.english: 'Postpaid',
    },
    'prepaid': {
      AppLanguage.bangla: 'প্রিপেইড',
      AppLanguage.english: 'Prepaid',
    },
    'monthly_usage': {
      AppLanguage.bangla: 'মাসে কত ইউনিট খরচ হয়েছে',
      AppLanguage.english: 'Monthly Electricity Usage (Units)',
    },
    'monthly_usage_hint': {
      AppLanguage.bangla: 'যেমন: ২৫০',
      AppLanguage.english: 'e.g. 250',
    },
    'sanctioned_load': {
      AppLanguage.bangla: 'অনুমোদিত লোড (kW)',
      AppLanguage.english: 'Sanctioned Load (kW)',
    },
    'sanctioned_load_hint': {
      AppLanguage.bangla: 'যেমন: ২.০',
      AppLanguage.english: 'e.g. 2.0',
    },
    'previous_reading': {
      AppLanguage.bangla: 'আগের মাসের রিডিং',
      AppLanguage.english: 'Previous Meter Reading',
    },
    'previous_reading_hint': {
      AppLanguage.bangla: 'যেমন: ১০০০',
      AppLanguage.english: 'e.g. 1000',
    },
    'present_reading': {
      AppLanguage.bangla: 'এ মাসের রিডিং',
      AppLanguage.english: 'Present Meter Reading',
    },
    'present_reading_hint': {
      AppLanguage.bangla: 'যেমন: ১২৫০',
      AppLanguage.english: 'e.g. 1250',
    },
    'consumed_units_calc': {
      AppLanguage.bangla: 'এ মাসে খরচ',
      AppLanguage.english: 'Total Consumed Units',
    },
    'calculate_cta': {
      AppLanguage.bangla: 'বিল হিসাব করুন',
      AppLanguage.english: 'Calculate Bill',
    },

    // Advanced Settings
    'advanced_settings': {
      AppLanguage.bangla: 'আরও অপশন',
      AppLanguage.english: 'Advanced Settings',
    },
    'meter_phase': {
      AppLanguage.bangla: 'মিটারের ফেজ',
      AppLanguage.english: 'Meter Phase',
    },
    'single_phase': {
      AppLanguage.bangla: 'সিঙ্গেল ফেজ',
      AppLanguage.english: 'Single Phase (1-Phase)',
    },
    'three_phase': {
      AppLanguage.bangla: 'থ্রি ফেজ',
      AppLanguage.english: 'Three Phase (3-Phase)',
    },
    'meter_rent': {
      AppLanguage.bangla: 'মিটার ভাড়া',
      AppLanguage.english: 'Meter Rent',
    },
    'meter_rent_auto': {
      AppLanguage.bangla: 'নিজে থেকে (মিটার ও কোম্পানি অনুযায়ী)',
      AppLanguage.english: 'Auto (by meter and company)',
    },
    'meter_rent_zero': {
      AppLanguage.bangla: '৳০ (মিটার নিজের কেনা)',
      AppLanguage.english: '৳0 (Owned Meter)',
    },
    'meter_rent_single_default': {
      AppLanguage.bangla: '৳৪০ (সিঙ্গেল ফেজ)',
      AppLanguage.english: '৳40 (Single Phase)',
    },
    'meter_rent_three_default': {
      AppLanguage.bangla: '৳২৫০ (থ্রি ফেজ)',
      AppLanguage.english: '৳250 (Three Phase)',
    },
    'meter_rent_custom': {
      AppLanguage.bangla: 'অন্য পরিমাণ লিখব',
      AppLanguage.english: 'Custom Amount',
    },
    'distributor_company': {
      AppLanguage.bangla: 'বিদ্যুৎ কোম্পানি',
      AppLanguage.english: 'Distribution Company',
    },
    'adjustments_title': {
      AppLanguage.bangla: 'মাশুল ও বকেয়া (দরকার হলে)',
      AppLanguage.english: 'Adjustments & Rebates (Optional)',
    },
    'vat_rate': {
      AppLanguage.bangla: 'ভ্যাট (সাধারণত ৫%)',
      AppLanguage.english: 'VAT (Default 5%)',
    },
    'prepaid_rebate_label': {
      AppLanguage.bangla: 'প্রিপেইড ছাড় (০.৫%)',
      AppLanguage.english: 'Prepaid Rebate (0.5%)',
    },
    'onetime_rebate_label': {
      AppLanguage.bangla: 'এককালীন পরিশোধে ছাড় (৫%)',
      AppLanguage.english: 'One-time Payment Rebate (5%)',
    },
    'late_surcharge_label': {
      AppLanguage.bangla: 'দেরিতে বিল দেওয়ার মাশুল (৫%, একবার)',
      AppLanguage.english: 'Late Payment Surcharge (5%, one-time)',
    },
    'arrears_label': {
      AppLanguage.bangla: 'আগের বকেয়া (থাকলে)',
      AppLanguage.english: 'Arrears / Due Amount (if any)',
    },
    'other_charges_label': {
      AppLanguage.bangla: 'অন্যান্য যোগ-বিয়োগ (+/-)',
      AppLanguage.english: 'Other Adjustments (+/-)',
    },

    // Results Screen
    'estimated_bill': {
      AppLanguage.bangla: 'আনুমানিক বিল',
      AppLanguage.english: 'Estimated Bill',
    },
    'energy_charge': {
      AppLanguage.bangla: 'এনার্জি চার্জ',
      AppLanguage.english: 'Energy Charge',
    },
    'demand_charge': {
      AppLanguage.bangla: 'ডিমান্ড চার্জ',
      AppLanguage.english: 'Demand Charge',
    },
    'subtotal_before_vat': {
      AppLanguage.bangla: 'ভ্যাটের আগে মোট',
      AppLanguage.english: 'Subtotal Before VAT',
    },
    'vat_amount': {
      AppLanguage.bangla: 'ভ্যাট (৫%)',
      AppLanguage.english: 'VAT (5%)',
    },
    'estimated_total': {
      AppLanguage.bangla: 'আনুমানিক মোট বিল',
      AppLanguage.english: 'Total Estimated Bill',
    },
    'how_calculated': {
      AppLanguage.bangla: 'হিসাবটা কীভাবে হলো',
      AppLanguage.english: 'How It Was Calculated',
    },
    'slab_title': {
      AppLanguage.bangla: 'ধাপে ধাপে এনার্জি চার্জ',
      AppLanguage.english: 'Slab-by-Slab Energy Breakdown',
    },
    'step_lifeline': {
      AppLanguage.bangla: 'লাইফলাইন (০–৫০)',
      AppLanguage.english: 'Lifeline (0–50)',
    },
    'step_1': {
      AppLanguage.bangla: '১ম ধাপ (০–৭৫)',
      AppLanguage.english: '1st Slab (0–75)',
    },
    'step_2': {
      AppLanguage.bangla: '২য় ধাপ (৭৬–২০০)',
      AppLanguage.english: '2nd Slab (76–200)',
    },
    'step_3': {
      AppLanguage.bangla: '৩য় ধাপ (২০১–৩০০)',
      AppLanguage.english: '3rd Slab (201–300)',
    },
    'step_4': {
      AppLanguage.bangla: '৪র্থ ধাপ (৩০১–৪০০)',
      AppLanguage.english: '4th Slab (301–400)',
    },
    'step_5': {
      AppLanguage.bangla: '৫ম ধাপ (৪০১–৬০০)',
      AppLanguage.english: '5th Slab (401–600)',
    },
    'step_6': {
      AppLanguage.bangla: '৬ষ্ঠ ধাপ (৬০১+)',
      AppLanguage.english: '6th Slab (601+)',
    },

    // Effective Rate
    'effective_rate_title': {
      AppLanguage.bangla: 'সব মিলিয়ে প্রতি ইউনিটে কত পড়ছে?',
      AppLanguage.english: 'What is the actual rate per unit?',
    },
    'energy_only_rate': {
      AppLanguage.bangla: 'শুধু ইউনিটের রেট',
      AppLanguage.english: 'Energy-only Rate',
    },
    'all_in_rate': {
      AppLanguage.bangla: 'সব চার্জসহ রেট',
      AppLanguage.english: 'All-in Effective Rate',
    },
    'effective_rate_expl': {
      AppLanguage.bangla: 'ডিমান্ড চার্জ, মিটার ভাড়া আর ভ্যাট যোগ হয় বলে প্রতি ইউনিটের আসল খরচ একটু বেশি পড়ে।',
      AppLanguage.english: 'Demand charge, meter rent, and VAT increase your real per-unit cost.',
    },

    // What-If Feature
    'what_if_title': {
      AppLanguage.bangla: 'একটু কম চালালে কত বাঁচবে?',
      AppLanguage.english: 'What if you use less electricity?',
    },
    'what_if_subtitle': {
      AppLanguage.bangla: 'কয়েক ইউনিট কম খরচ করলে মাসের বিল কতটা কমে, দেখুন:',
      AppLanguage.english: 'See how modest conservation cuts your monthly bill:',
    },
    'units_less_10': {
      AppLanguage.bangla: '১০ ইউনিট কম',
      AppLanguage.english: '10 units less',
    },
    'units_less_20': {
      AppLanguage.bangla: '২০ ইউনিট কম',
      AppLanguage.english: '20 units less',
    },
    'units_less_50': {
      AppLanguage.bangla: '৫০ ইউনিট কম',
      AppLanguage.english: '50 units less',
    },
    'potential_savings': {
      AppLanguage.bangla: 'বাঁচবে প্রায়',
      AppLanguage.english: 'Potential Savings',
    },

    // Threshold Warnings & Explanations
    'lifeline_under_warn': {
      AppLanguage.bangla: 'আপনার খরচ ৫০ ইউনিটের মধ্যে, তাই কম দামের লাইফলাইন রেট ({rate}/ইউনিট) পাচ্ছেন।',
      AppLanguage.english: 'You are within 50 units. You enjoy the special Lifeline rate of {rate}/unit.',
    },
    'lifeline_near_warn': {
      AppLanguage.bangla: 'সাবধান: ৫০ ইউনিট পার হলেই লাইফলাইন রেট আর পাবেন না, তখন পুরো বিল সাধারণ ধাপের রেটে হবে।',
      AppLanguage.english: 'Notice: If your consumption exceeds 50 units, regular slab rates will apply from the beginning!',
    },
    'lifeline_over_warn': {
      AppLanguage.bangla: 'খরচ ৫০ ইউনিটের বেশি, তাই লাইফলাইন রেট পাবেন না; প্রথম ইউনিট থেকেই সাধারণ রেট ({rate}/ইউনিট) ধরা হয়েছে।',
      AppLanguage.english: 'You used over 50 units. Entire first tier is calculated at the regular rate ({rate}/unit).',
    },
    'demand_charge_expl': {
      AppLanguage.bangla: 'কত ইউনিট খরচ করলেন তা নয়, ডিমান্ড চার্জ ধরা হয় অনুমোদিত লোডের ওপর (প্রতি kW ৳৪২)।',
      AppLanguage.english: 'Demand charge depends on your approved load, not on consumed units. (৳42 per kW)',
    },

    // Disclaimer
    'disclaimer_title': {
      AppLanguage.bangla: 'দায়মুক্তি ও শর্ত',
      AppLanguage.english: 'Disclaimer & Terms',
    },
    'disclaimer_body': {
      AppLanguage.bangla: 'SE Bill Calculator BD একটি স্বাধীন অ্যাপ, শুধু আনুমানিক হিসাব দেখায়। এটি সরকার বা কোনো বিদ্যুৎ কোম্পানির অফিসিয়াল অ্যাপ নয়। রেটগুলো বিইআরসির প্রকাশিত সরকারি বিজ্ঞপ্তি থেকে নেওয়া, তবে মিটার রিডিং, ডিমান্ড চার্জ, ভ্যাট, ছাড়, বকেয়া, মিটারের চার্জ আর কোম্পানির নিয়মের কারণে আপনার আসল বিল কিছুটা আলাদা হতে পারে। সরকারি তথ্যের জন্য berc.org.bd দেখুন।',
      AppLanguage.english: 'SE Bill Calculator BD is an independent utility estimation app. It is not an official app of any government entity, BERC, or electricity distribution company. Tariff information is based on publicly available BERC regulatory gazette notices. Actual bills may vary based on meter readings, demand charges, VAT, rebates, arrears, and utility rules. For official notices, visit berc.org.bd.',
    },

    // Share & Actions
    'share_cta': {
      AppLanguage.bangla: 'শেয়ার করুন',
      AppLanguage.english: 'Share Calculation',
    },
    'copy_cta': {
      AppLanguage.bangla: 'কপি করুন',
      AppLanguage.english: 'Copy Summary',
    },
    'copied_toast': {
      AppLanguage.bangla: 'কপি হয়েছে',
      AppLanguage.english: 'Copied to clipboard!',
    },
    'save_to_history': {
      AppLanguage.bangla: 'ইতিহাসে রাখুন',
      AppLanguage.english: 'Save to History',
    },
    'saved_to_history_toast': {
      AppLanguage.bangla: 'ইতিহাসে রাখা হয়েছে',
      AppLanguage.english: 'Saved to history successfully!',
    },

    // Prepaid Recharge Calculator
    'prepaid_recharge_tool': {
      AppLanguage.bangla: 'প্রিপেইড রিচার্জ হিসাব',
      AppLanguage.english: 'Prepaid Recharge Calculator',
    },
    'prepaid_recharge_prompt': {
      AppLanguage.bangla: 'রিচার্জ করলে মিটারে আসলে কত টাকা যোগ হবে?',
      AppLanguage.english: 'How much usable energy value will I get when recharging?',
    },
    'recharge_amount': {
      AppLanguage.bangla: 'কত টাকা রিচার্জ করবেন',
      AppLanguage.english: 'Recharge Amount (BDT)',
    },
    'usable_energy_value': {
      AppLanguage.bangla: 'মিটারে যোগ হবে',
      AppLanguage.english: 'Net Usable Energy Value in Meter',
    },
    'approx_units_receive': {
      AppLanguage.bangla: 'আনুমানিক কত ইউনিট পাবেন',
      AppLanguage.english: 'Approximate Usable Units',
    },
    'prepaid_retroactive_note': {
      AppLanguage.bangla: 'খেয়াল রাখুন: মাসে ৫০ ইউনিট পার হলে প্রিপেইড মিটার আগের ইউনিটগুলোর টাকাও সাধারণ রেটে কেটে নিতে পারে।',
      AppLanguage.english: 'Note: If monthly consumption exceeds 50 units, prepaid meters may retroactively adjust previous units to the regular slab rate.',
    },

    // History Screen
    'history_empty_title': {
      AppLanguage.bangla: 'এখনো কোনো হিসাব রাখা হয়নি',
      AppLanguage.english: 'No calculations saved yet',
    },
    'history_empty_subtitle': {
      AppLanguage.bangla: 'বিল হিসাব করে "ইতিহাসে রাখুন" চাপলে সেটা এখানে থাকবে।',
      AppLanguage.english: 'Calculate your bill and tap "Save to History" to view your records here.',
    },
    'this_month': {
      AppLanguage.bangla: 'এই মাস',
      AppLanguage.english: 'This Month',
    },
    'last_month': {
      AppLanguage.bangla: 'গত মাস',
      AppLanguage.english: 'Last Month',
    },
    'comparison_change': {
      AppLanguage.bangla: 'পার্থক্য',
      AppLanguage.english: 'Change',
    },
    'clear_all_history': {
      AppLanguage.bangla: 'সব মুছে ফেলুন',
      AppLanguage.english: 'Clear All History',
    },
    'confirm_delete': {
      AppLanguage.bangla: 'রাখা সব হিসাব মুছে ফেলবেন? এটা আর ফেরত আনা যাবে না।',
      AppLanguage.english: 'Are you sure you want to clear all saved records?',
    },

    // Appliance Estimator
    'appliances_title': {
      AppLanguage.bangla: 'কোন যন্ত্রে কত ইউনিট খরচ হয়?',
      AppLanguage.english: 'Which appliance consumes how many units?',
    },
    'appliances_subtitle': {
      AppLanguage.bangla: 'বাসার যন্ত্রগুলো যোগ করুন, দেখুন কোনটা মাসে কত ইউনিট খরচ করে',
      AppLanguage.english: 'Add household appliances and accurately estimate monthly consumption',
    },
    'total_appliance_units': {
      AppLanguage.bangla: 'সব যন্ত্র মিলিয়ে মাসে খরচ',
      AppLanguage.english: 'Total from Appliances',
    },
    'estimate_bill_from_appliances': {
      AppLanguage.bangla: 'এই খরচে বিল কত আসবে দেখুন',
      AppLanguage.english: 'Estimate Bill from This Usage',
    },
    'wattage': {
      AppLanguage.bangla: 'ওয়াট (W)',
      AppLanguage.english: 'Wattage (W)',
    },
    'quantity': {
      AppLanguage.bangla: 'কয়টি',
      AppLanguage.english: 'Quantity',
    },
    'hours_per_day': {
      AppLanguage.bangla: 'দিনে কত ঘণ্টা',
      AppLanguage.english: 'Hours/day',
    },
    'days_per_month': {
      AppLanguage.bangla: 'মাসে কত দিন',
      AppLanguage.english: 'Days/month',
    },
    'add_appliance': {
      AppLanguage.bangla: 'যন্ত্র যোগ করুন',
      AppLanguage.english: 'Add Appliance',
    },
    'appliance_disclaimer': {
      AppLanguage.bangla: 'ওয়াটের মানগুলো সাধারণ গড় হিসাব। আপনার যন্ত্রের মডেল অনুযায়ী আসল ওয়াট আলাদা হতে পারে।',
      AppLanguage.english: 'Appliance wattages are typical estimates. Actual wattage depends on your specific model.',
    },

    // Tariff Details
    'tariff_title': {
      AppLanguage.bangla: 'বিদ্যুতের রেট তালিকা',
      AppLanguage.english: 'Electricity Tariff Details',
    },
    'tariff_source': {
      AppLanguage.bangla: 'সূত্র: বাংলাদেশ এনার্জি রেগুলেটরি কমিশন (বিইআরসি)',
      AppLanguage.english: 'Source: Bangladesh Energy Regulatory Commission (BERC)',
    },
    'tariff_active_badge': {
      AppLanguage.bangla: 'জুন ২০২৬ এর বিল থেকে চালু',
      AppLanguage.english: 'Effective: June 2026 billing cycle onwards',
    },
    'tariff_structure_notes': {
      AppLanguage.bangla: 'আবাসিক সংযোগে মাসে ৫০ ইউনিট পর্যন্ত লাইফলাইন রেট ধরা হয়; এর বেশি হলে ধাপে ধাপে বাড়তি রেট।',
      AppLanguage.english: 'Residential LT-A applies a lifeline rate for <= 50 units, and progressive regular slabs above 50 units.',
    },

    // Settings
    'appearance': {
      AppLanguage.bangla: 'থিম',
      AppLanguage.english: 'Appearance',
    },
    'theme_system': {
      AppLanguage.bangla: 'অটো',
      AppLanguage.english: 'System Default',
    },
    'theme_light': {
      AppLanguage.bangla: 'লাইট',
      AppLanguage.english: 'Light Mode',
    },
    'theme_dark': {
      AppLanguage.bangla: 'ডার্ক',
      AppLanguage.english: 'Dark Mode',
    },
    'language_setting': {
      AppLanguage.bangla: 'ভাষা',
      AppLanguage.english: 'Language',
    },
    'about_app': {
      AppLanguage.bangla: 'অ্যাপ সম্পর্কে',
      AppLanguage.english: 'About App',
    },
    'version': {
      AppLanguage.bangla: 'সংস্করণ ১.০.০',
      AppLanguage.english: 'Version 1.0.0',
    },

    // Settings & About
    'quick_tools': {
      AppLanguage.bangla: 'দরকারি টুলস',
      AppLanguage.english: 'Helpful Tools',
    },
    'privacy_policy': {
      AppLanguage.bangla: 'গোপনীয়তা নীতি',
      AppLanguage.english: 'Privacy Policy',
    },
    'privacy_policy_title': {
      AppLanguage.bangla: 'গোপনীয়তা নীতি',
      AppLanguage.english: 'Privacy Policy',
    },
    'privacy_policy_summary': {
      AppLanguage.bangla: 'এই অ্যাপ আপনার নাম, ফোন নম্বর বা লোকেশন কিছুই নেয় না, কোথাও পাঠায়ও না। সব হিসাব আপনার ফোনেই হয়, ইন্টারনেট ছাড়াই চলে।',
      AppLanguage.english: 'This application does not collect, transmit, or store any personal information, phone number, or location data. All calculations run strictly on your device. It is 100% offline and secure.',
    },
    'developer_credit': {
      AppLanguage.bangla: 'Built with ❤️ by Shah Emtiaj · Bangladesh',
      AppLanguage.english: 'Built with ❤️ by Shah Emtiaj · Bangladesh',
    },
    'developer_author': {
      AppLanguage.bangla: 'তৈরি করেছেন: শাহ ইমতিয়াজ',
      AppLanguage.english: 'Designed & Built by: Shah Emtiaj',
    },
    'copyright_text': {
      AppLanguage.bangla: '© ২০২৬ শাহ ইমতিয়াজ · সর্বস্বত্ব সংরক্ষিত',
      AppLanguage.english: '© 2026 Shah Emtiaj · All rights reserved',
    },
    'disclaimer_short': {
      AppLanguage.bangla: 'একটি স্বাধীন অ্যাপ; কোনো সরকারি সংস্থা বা বিদ্যুৎ কোম্পানির অফিসিয়াল অ্যাপ নয়। রেটের সূত্র: বিইআরসি (berc.org.bd)।',
      AppLanguage.english: 'An independent utility tool. Not affiliated with or endorsed by any government entity or electricity distributor. Tariff source: BERC (berc.org.bd).',
    },
    'recalculate_btn': {
      AppLanguage.bangla: 'আবার হিসাব করুন',
      AppLanguage.english: 'New Calculation',
    },
    'close': {
      AppLanguage.bangla: 'বন্ধ',
      AppLanguage.english: 'Close',
    },

    // Input Validation
    'err_enter_valid_units': {
      AppLanguage.bangla: 'ঠিকমতো ইউনিট সংখ্যা লিখুন',
      AppLanguage.english: 'Please enter a valid unit number',
    },
    'err_enter_valid_load': {
      AppLanguage.bangla: 'লোড ০-এর বেশি হতে হবে',
      AppLanguage.english: 'Sanctioned load must be greater than 0',
    },
    'err_present_lower_than_previous': {
      AppLanguage.bangla: 'এ মাসের রিডিং আগের মাসের চেয়ে কম হতে পারে না',
      AppLanguage.english: 'Present meter reading cannot be lower than previous reading',
    },
    'err_recharge_positive': {
      AppLanguage.bangla: 'রিচার্জের টাকা ০-এর বেশি লিখুন',
      AppLanguage.english: 'Recharge amount must be greater than 0',
    },
  };

  static String get(String key, AppLanguage lang) {
    final entry = _strings[key];
    if (entry == null) return key;
    return entry[lang] ?? entry[AppLanguage.bangla] ?? key;
  }
}
