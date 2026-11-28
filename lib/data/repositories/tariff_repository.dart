import '../models/tariff_plan.dart';

class TariffRepository {
  TariffRepository._();

  static final TariffRepository instance = TariffRepository._();

  /// 1. Default active Residential LT-A tariff effective June 2026
  static final TariffPlan defaultResidentialTariff = TariffPlan(
    id: 'lt_a_residential_2026_06',
    name: 'Residential LT-A (Effective June 2026)',
    nameBn: 'আবাসিক এলটি-এ (বাসা ও ফ্ল্যাট)',
    category: TariffCategory.ltA_Residential,
    voltageLevel: '230V / 400V Low Tension',
    effectiveFrom: DateTime(2026, 6, 1),
    effectiveTo: null, // Currently active
    lifelineThreshold: 50.0,
    lifelineSlab: const TariffSlab(
      minUnits: 0,
      maxUnits: 50,
      rate: 4.63,
      label: '0–50',
      isLifeline: true,
    ),
    energyRates: const [
      TariffSlab(minUnits: 0, maxUnits: 75, rate: 5.26, label: '0–75'),
      TariffSlab(minUnits: 76, maxUnits: 200, rate: 8.50, label: '76–200'),
      TariffSlab(minUnits: 201, maxUnits: 300, rate: 9.10, label: '201–300'),
      TariffSlab(minUnits: 301, maxUnits: 400, rate: 9.62, label: '301–400'),
      TariffSlab(minUnits: 401, maxUnits: 600, rate: 15.01, label: '401–600'),
      TariffSlab(minUnits: 601, maxUnits: null, rate: 17.35, label: '601+'),
    ],
    demandCharge: 42.0, // ৳42 per kW per month
    vatRate: 5.0, // 5% VAT
    prepaidRebateRate: 0.5, // 0.5% prepaid rebate
    oneTimePaymentRebateRate: 0.0, // BERC defines no such rebate (kept for compatibility)
    latePaymentSurchargeRate: 5.0, // 5% late surcharge
    meterRentRules: const MeterRentRules(
      singlePhaseDefault: 40.0,
      threePhaseDefault: 250.0,
    ),
    notes: const [
      'Lifeline rule: If monthly usage <= 50 units, entire consumption is billed at ৳4.63/unit.',
      'If monthly usage > 50 units, the lifeline rate does NOT apply. Calculation starts from slab 1 (0–75 units at ৳5.26/unit).',
      'Demand charge is based on your approved sanctioned load in kW, not on consumed energy units.',
      '5% VAT is applied to the subtotal of Energy Charge, Demand Charge, and Meter Rent.',
    ],
    notesBn: const [
      'লাইফলাইন: মাসে ৫০ ইউনিট বা তার কম খরচ হলে পুরো বিলই প্রতি ইউনিট ৳৪.৬৩ রেটে হয়।',
      '৫০ ইউনিটের বেশি হলে লাইফলাইন রেট পাবেন না; প্রথম ইউনিট থেকেই ১ম ধাপ (০–৭৫ ইউনিট, প্রতি ইউনিট ৳৫.২৬) ধরে হিসাব হয়।',
      'ডিমান্ড চার্জ কত ইউনিট খরচ হলো তার ওপর নয়, অনুমোদিত লোডের ওপর ধরা হয় (প্রতি kW ৳৪২)।',
      'এনার্জি চার্জ, ডিমান্ড চার্জ আর মিটার ভাড়া যোগ করে তার ওপর ৫% ভ্যাট বসে।',
    ],
    sourceLabel: 'Based on BERC Published Tariff Gazette (June 2026)',
    sourceLabelBn: 'বিইআরসির গেজেট অনুযায়ী (জুন ২০২৬)',
  );

  /// 2. Commercial & Office LT-E (Effective June 2026)
  static final TariffPlan commercialTariff = TariffPlan(
    id: 'lt_e_commercial_2026_06',
    name: 'Commercial & Office LT-E',
    nameBn: 'বাণিজ্যিক ও অফিস এলটি-ই (দোকান, অফিস, ব্যবসা)',
    category: TariffCategory.ltE_Commercial,
    voltageLevel: '230V / 400V Low Tension',
    effectiveFrom: DateTime(2026, 6, 1),
    effectiveTo: null,
    lifelineThreshold: 0,
    energyRates: const [
      TariffSlab(minUnits: 0, maxUnits: null, rate: 15.36, label: 'Flat'),
    ],
    demandCharge: 90.0, // ৳90 per kW per month
    vatRate: 5.0,
    prepaidRebateRate: 0.5,
    meterRentRules: const MeterRentRules(singlePhaseDefault: 40.0, threePhaseDefault: 250.0),
    timeOfUseRules: const TimeOfUseRules(
      hasTimeOfUse: true,
      flatRate: 15.36,
      peakRate: 18.43,
      offPeakRate: 13.82,
      peakStartTime: '17:00',
      peakEndTime: '23:00',
    ),
    notes: const [
      'Flat commercial rate: ৳15.36 per unit.',
      'Time-of-Use (Peak: 17:00 to 23:00): Peak rate ৳18.43/unit, Off-Peak rate ৳13.82/unit.',
      'Demand charge is ৳90 per kW per month.',
    ],
    notesBn: const [
      'বাণিজ্যিক একই রেট: প্রতি ইউনিট ৳১৫.৩৬।',
      'সময় অনুযায়ী রেট নিলে বিকাল ৫টা থেকে রাত ১১টা (পিক) প্রতি ইউনিট ৳১৮.৪৩, বাকি সময় (অফ-পিক) ৳১৩.৮২।',
      'ডিমান্ড চার্জ প্রতি কিলোওয়াট অনুমোদিত লোডে মাসে ৳৯০।',
    ],
    sourceLabel: 'Based on BERC Published Commercial Tariff Gazette',
    sourceLabelBn: 'বিইআরসির গেজেট অনুযায়ী (জুন ২০২৬)',
  );

  /// 3. Irrigation / Agriculture LT-B (Effective June 2026)
  static final TariffPlan irrigationTariff = TariffPlan(
    id: 'lt_b_irrigation_2026_06',
    name: 'Irrigation & Agricultural Pump LT-B',
    nameBn: 'সেচ / কৃষি পাম্প এলটি-বি (কৃষি ও সেচ পাম্প)',
    category: TariffCategory.ltB_Irrigation,
    voltageLevel: '230V / 400V Low Tension',
    effectiveFrom: DateTime(2026, 6, 1),
    effectiveTo: null,
    lifelineThreshold: 0,
    energyRates: const [
      TariffSlab(minUnits: 0, maxUnits: null, rate: 6.04, label: 'Flat'),
    ],
    demandCharge: 42.0, // ৳42 per kW per month
    vatRate: 5.0,
    prepaidRebateRate: 0.5,
    meterRentRules: const MeterRentRules(singlePhaseDefault: 40.0, threePhaseDefault: 250.0),
    timeOfUseRules: const TimeOfUseRules(
      hasTimeOfUse: false,
      flatRate: 6.04,
    ),
    notes: const [
      'Subsidized agricultural energy rate: ৳6.04 per unit.',
      'Demand charge is ৳42 per kW per month.',
    ],
    notesBn: const [
      'সেচ ও কৃষির জন্য সরকারি ভর্তুকির রেট: প্রতি ইউনিট ৳৬.০৪।',
      'ডিমান্ড চার্জ অনুমোদিত লোডের প্রতি kW মাসে ৳৪২।',
    ],
    sourceLabel: 'Based on BERC Published Agricultural Tariff Gazette',
    sourceLabelBn: 'বিইআরসির গেজেট অনুযায়ী (জুন ২০২৬)',
  );

  /// 4. Small Industry LT-C1 (Effective June 2026)
  static final TariffPlan smallIndustryTariff = TariffPlan(
    id: 'lt_c1_small_industry_2026_06',
    name: 'Small Industry LT-C1',
    nameBn: 'ক্ষুদ্র শিল্প এলটি-সি১',
    category: TariffCategory.ltC_SmallIndustry,
    voltageLevel: '230V / 400V Low Tension',
    effectiveFrom: DateTime(2026, 6, 1),
    effectiveTo: null,
    lifelineThreshold: 0,
    energyRates: const [
      TariffSlab(minUnits: 0, maxUnits: null, rate: 12.73, label: 'Flat'),
    ],
    demandCharge: 48.0,
    vatRate: 5.0,
    prepaidRebateRate: 0.5,
    meterRentRules: const MeterRentRules(singlePhaseDefault: 40.0, threePhaseDefault: 250.0),
    timeOfUseRules: const TimeOfUseRules(
      hasTimeOfUse: true,
      flatRate: 12.73,
      peakRate: 15.27,
      offPeakRate: 11.45,
      peakStartTime: '17:00',
      peakEndTime: '23:00',
    ),
    notes: const [
      'Flat rate ৳12.73/unit. Peak (5 PM–11 PM) ৳15.27/unit, Off-peak ৳11.45/unit.',
      'Demand charge is ৳48 per kW per month.',
    ],
    notesBn: const [
      'একই রেটে প্রতি ইউনিট ৳১২.৭৩। সময় অনুযায়ী নিলে পিক (বিকাল ৫টা – রাত ১১টা) ৳১৫.২৭, অফ-পিক ৳১১.৪৫।',
      'ডিমান্ড চার্জ অনুমোদিত লোডের প্রতি kW মাসে ৳৪৮।',
    ],
    sourceLabel: 'Based on BERC Retail Tariff Notice (June 2026)',
    sourceLabelBn: 'বিইআরসি খুচরা মূল্যহার বিজ্ঞপ্তি অনুযায়ী (জুন ২০২৬)',
  );

  /// 5. Construction LT-C2 (Effective June 2026)
  static final TariffPlan constructionTariff = TariffPlan(
    id: 'lt_c2_construction_2026_06',
    name: 'Construction LT-C2',
    nameBn: 'নির্মাণ এলটি-সি২',
    category: TariffCategory.ltC2_Construction,
    voltageLevel: '230V / 400V Low Tension',
    effectiveFrom: DateTime(2026, 6, 1),
    effectiveTo: null,
    lifelineThreshold: 0,
    energyRates: const [
      TariffSlab(minUnits: 0, maxUnits: null, rate: 18.09, label: 'Flat'),
    ],
    demandCharge: 120.0,
    vatRate: 5.0,
    prepaidRebateRate: 0.5,
    meterRentRules: const MeterRentRules(singlePhaseDefault: 40.0, threePhaseDefault: 250.0),
    timeOfUseRules: const TimeOfUseRules(
      hasTimeOfUse: false,
      flatRate: 18.09,
    ),
    notes: const ['Construction flat rate ৳18.09/unit, Demand charge ৳120/kW/month.'],
    notesBn: const ['নির্মাণকাজের সংযোগে প্রতি ইউনিট ৳১৮.০৯, ডিমান্ড চার্জ প্রতি kW মাসে ৳১২০।'],
    sourceLabel: 'Based on BERC Retail Tariff Notice (June 2026)',
    sourceLabelBn: 'বিইআরসি খুচরা মূল্যহার বিজ্ঞপ্তি অনুযায়ী (জুন ২০২৬)',
  );

  /// 6. Education, Religious, Charitable & Hospital LT-D1 (Effective June 2026)
  static final TariffPlan institutionalTariff = TariffPlan(
    id: 'lt_d1_institutional_2026_06',
    // Keep name/nameBn unchanged: saved history finds its plan by these strings.
    name: 'Institutional LT-D1 (Mosque, School, Charitable)',
    nameBn: 'দাতব্য ও শিক্ষা প্রতিষ্ঠান এলটি-ডি১ (মসজিদ, স্কুল, হাসপাতাল)',
    category: TariffCategory.ltD_Institutional,
    voltageLevel: '230V / 400V Low Tension',
    effectiveFrom: DateTime(2026, 6, 1),
    effectiveTo: null,
    lifelineThreshold: 0,
    energyRates: const [
      TariffSlab(minUnits: 0, maxUnits: null, rate: 9.05, label: 'Flat'),
    ],
    demandCharge: 60.0,
    vatRate: 5.0,
    prepaidRebateRate: 0.5,
    meterRentRules: const MeterRentRules(singlePhaseDefault: 40.0, threePhaseDefault: 250.0),
    timeOfUseRules: const TimeOfUseRules(
      hasTimeOfUse: false,
      flatRate: 9.05,
    ),
    notes: const [
      'Rate ৳9.05/unit for educational, religious and charitable institutions and hospitals.',
      'Demand charge is ৳60 per kW per month.',
    ],
    notesBn: const [
      'স্কুল-কলেজ, মসজিদ-মন্দির, দাতব্য প্রতিষ্ঠান ও হাসপাতালে প্রতি ইউনিট ৳৯.০৫।',
      'ডিমান্ড চার্জ অনুমোদিত লোডের প্রতি kW মাসে ৳৬০।',
    ],
    sourceLabel: 'Based on BERC Retail Tariff Notice (June 2026)',
    sourceLabelBn: 'বিইআরসি খুচরা মূল্যহার বিজ্ঞপ্তি অনুযায়ী (জুন ২০২৬)',
  );

  /// 7. Street Light & Water Pump LT-D2 (Effective June 2026)
  static final TariffPlan streetLightTariff = TariffPlan(
    id: 'lt_d2_street_light_2026_06',
    name: 'Street Light & Water Pump LT-D2',
    nameBn: 'রাস্তার বাতি ও পানির পাম্প এলটি-ডি২',
    category: TariffCategory.ltD2_StreetLight,
    voltageLevel: '230V / 400V Low Tension',
    effectiveFrom: DateTime(2026, 6, 1),
    effectiveTo: null,
    lifelineThreshold: 0,
    energyRates: const [
      TariffSlab(minUnits: 0, maxUnits: null, rate: 11.46, label: 'Flat'),
    ],
    demandCharge: 90.0,
    vatRate: 5.0,
    prepaidRebateRate: 0.5,
    meterRentRules: const MeterRentRules(singlePhaseDefault: 40.0, threePhaseDefault: 250.0),
    timeOfUseRules: const TimeOfUseRules(
      hasTimeOfUse: false,
      flatRate: 11.46,
    ),
    notes: const ['Street light and water pump flat rate ৳11.46/unit, Demand charge ৳90/kW/month.'],
    notesBn: const ['রাস্তার বাতি ও পানির পাম্পে প্রতি ইউনিট ৳১১.৪৬, ডিমান্ড চার্জ প্রতি kW মাসে ৳৯০।'],
    sourceLabel: 'Based on BERC Retail Tariff Notice (June 2026)',
    sourceLabelBn: 'বিইআরসি খুচরা মূল্যহার বিজ্ঞপ্তি অনুযায়ী (জুন ২০২৬)',
  );

  /// 8. EV & Battery Charging Station LT-D3 (Effective June 2026)
  static final TariffPlan evChargingTariff = TariffPlan(
    id: 'lt_d3_ev_charging_2026_06',
    // Keep name/nameBn unchanged: saved history finds its plan by these strings.
    name: 'EV Charging Station LT-D3',
    nameBn: 'ইভি ও ব্যাটারি চার্জিং স্টেশন এলটি-ডি৩',
    category: TariffCategory.ltD3_EV,
    voltageLevel: '230V / 400V Low Tension',
    effectiveFrom: DateTime(2026, 6, 1),
    effectiveTo: null,
    lifelineThreshold: 0,
    energyRates: const [
      TariffSlab(minUnits: 0, maxUnits: null, rate: 11.36, label: 'Flat'),
    ],
    demandCharge: 90.0,
    vatRate: 5.0,
    prepaidRebateRate: 0.5,
    meterRentRules: const MeterRentRules(singlePhaseDefault: 40.0, threePhaseDefault: 250.0),
    timeOfUseRules: const TimeOfUseRules(
      hasTimeOfUse: true,
      flatRate: 11.36,
      peakRate: 14.20,
      offPeakRate: 10.22,
      superOffPeakRate: 9.09,
      peakStartTime: '17:00',
      peakEndTime: '23:00',
    ),
    notes: const [
      'Flat ৳11.36/unit. Peak (5 PM–11 PM) ৳14.20/unit, Off-peak ৳10.22/unit, Super off-peak (5 AM–9 AM) ৳9.09/unit.',
      'Demand charge is ৳90 per kW per month.',
    ],
    notesBn: const [
      'একই রেটে প্রতি ইউনিট ৳১১.৩৬। সময় অনুযায়ী নিলে পিক (বিকাল ৫টা – রাত ১১টা) ৳১৪.২০, অফ-পিক ৳১০.২২, আর ভোর ৫টা – সকাল ৯টা ৳৯.০৯।',
      'ডিমান্ড চার্জ অনুমোদিত লোডের প্রতি kW মাসে ৳৯০।',
    ],
    sourceLabel: 'Based on BERC Retail Tariff Notice (June 2026)',
    sourceLabelBn: 'বিইআরসি খুচরা মূল্যহার বিজ্ঞপ্তি অনুযায়ী (জুন ২০২৬)',
  );

  /// 9. Temporary Connection LT-T (Effective June 2026)
  static final TariffPlan temporaryTariff = TariffPlan(
    id: 'lt_t_temporary_2026_06',
    name: 'Temporary Connection LT-T',
    nameBn: 'অস্থায়ী সংযোগ এলটি-টি',
    category: TariffCategory.ltT_Temporary,
    voltageLevel: '230V / 400V Low Tension',
    effectiveFrom: DateTime(2026, 6, 1),
    effectiveTo: null,
    lifelineThreshold: 0,
    energyRates: const [
      TariffSlab(minUnits: 0, maxUnits: null, rate: 23.81, label: 'Flat'),
    ],
    demandCharge: 120.0,
    vatRate: 5.0,
    prepaidRebateRate: 0.5,
    meterRentRules: const MeterRentRules(singlePhaseDefault: 40.0, threePhaseDefault: 250.0),
    timeOfUseRules: const TimeOfUseRules(
      hasTimeOfUse: false,
      flatRate: 23.81,
    ),
    notes: const ['Temporary connection flat rate ৳23.81/unit, Demand charge ৳120/kW/month.'],
    notesBn: const ['মেলা, প্রদর্শনী বা অল্প দিনের কাজের সংযোগে প্রতি ইউনিট ৳২৩.৮১, ডিমান্ড চার্জ প্রতি kW মাসে ৳১২০।'],
    sourceLabel: 'Based on BERC Retail Tariff Notice (June 2026)',
    sourceLabelBn: 'বিইআরসি খুচরা মূল্যহার বিজ্ঞপ্তি অনুযায়ী (জুন ২০২৬)',
  );

  /// All plans catalog
  final List<TariffPlan> _allPlans = [
    defaultResidentialTariff,
    commercialTariff,
    irrigationTariff,
    smallIndustryTariff,
    constructionTariff,
    institutionalTariff,
    streetLightTariff,
    evChargingTariff,
    temporaryTariff,
  ];

  List<TariffPlan> getAllPlans() => List.unmodifiable(_allPlans);

  TariffPlan getActiveResidentialTariff() {
    return defaultResidentialTariff;
  }

  TariffPlan getCommercialTariff() {
    return commercialTariff;
  }

  TariffPlan getIrrigationTariff() {
    return irrigationTariff;
  }

  TariffPlan? getPlanById(String id) {
    try {
      return _allPlans.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  TariffPlan getPlanByCategory(TariffCategory category) {
    return _allPlans.firstWhere(
      (p) => p.category == category,
      orElse: () => defaultResidentialTariff,
    );
  }
}
