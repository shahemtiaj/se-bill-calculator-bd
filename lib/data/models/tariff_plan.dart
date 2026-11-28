// ignore_for_file: constant_identifier_names

enum TariffCategory {
  ltA_Residential,
  ltB_Irrigation,
  ltC_SmallIndustry,
  ltC2_Construction,
  ltD_Institutional,
  ltD2_StreetLight,
  ltD3_EV,
  ltE_Commercial,
  ltT_Temporary,
  mt,
  ht,
  eht,
}

class TariffSlab {
  final double minUnits;
  final double? maxUnits; // null means unbounded (e.g. 601+)
  final double rate;
  final String label;
  final bool isLifeline;

  const TariffSlab({
    required this.minUnits,
    this.maxUnits,
    required this.rate,
    required this.label,
    this.isLifeline = false,
  });

  bool contains(double units) {
    if (units < minUnits) return false;
    if (maxUnits != null && units > maxUnits!) return false;
    return true;
  }
}

class MeterRentRules {
  final double singlePhaseDefault;
  final double threePhaseDefault;

  const MeterRentRules({
    this.singlePhaseDefault = 40.0,
    this.threePhaseDefault = 250.0,
  });
}

class TimeOfUseRules {
  final bool hasTimeOfUse;
  final double? flatRate;
  final double? peakRate;
  final double? offPeakRate;
  final double? superOffPeakRate;
  final String? peakStartTime;
  final String? peakEndTime;

  const TimeOfUseRules({
    this.hasTimeOfUse = false,
    this.flatRate,
    this.peakRate,
    this.offPeakRate,
    this.superOffPeakRate,
    this.peakStartTime = '17:00',
    this.peakEndTime = '23:00',
  });
}

class TariffPlan {
  final String id;
  final String name;
  final String nameBn;
  final TariffCategory category;
  final String voltageLevel;
  final DateTime effectiveFrom;
  final DateTime? effectiveTo;
  final List<TariffSlab> energyRates;
  final TariffSlab? lifelineSlab;
  final double lifelineThreshold;
  final double demandCharge; // per kW per month
  final double vatRate; // in percent, e.g. 5.0
  final double prepaidRebateRate; // in percent, e.g. 0.5
  final double oneTimePaymentRebateRate; // not used: BERC defines no such rebate
  final double latePaymentSurchargeRate; // in percent, e.g. 5.0
  final MeterRentRules meterRentRules;
  final TimeOfUseRules? timeOfUseRules;
  final List<String> notes;
  final List<String> notesBn;
  final String sourceLabel;
  final String sourceLabelBn;
  final String source;
  final String sourceUrl;
  final String sourceNoticeUrl;
  final String sourceTitle;
  final String effectiveDate;
  final String lastVerifiedDate;

  const TariffPlan({
    required this.id,
    required this.name,
    required this.nameBn,
    required this.category,
    required this.voltageLevel,
    required this.effectiveFrom,
    this.effectiveTo,
    required this.energyRates,
    this.lifelineSlab,
    this.lifelineThreshold = 50.0,
    required this.demandCharge,
    this.vatRate = 5.0,
    this.prepaidRebateRate = 0.5,
    this.oneTimePaymentRebateRate = 0.0,
    this.latePaymentSurchargeRate = 5.0,
    this.meterRentRules = const MeterRentRules(),
    this.timeOfUseRules,
    this.notes = const [],
    this.notesBn = const [],
    required this.sourceLabel,
    required this.sourceLabelBn,
    this.source = 'Bangladesh Energy Regulatory Commission (BERC)',
    this.sourceUrl = 'https://berc.org.bd/pages/notices',
    this.sourceNoticeUrl = 'https://berc.org.bd/pages/notices/%E0%A6%AC%E0%A6%BF%E0%A6%A6%E0%A7%8D%E0%A6%AF%E0%A7%81%E0%A6%A4%E0%A7%87%E0%A6%B0-%E0%A6%96%E0%A7%81%E0%A6%9A%E0%A6%B0%E0%A6%BE-%E0%A6%AE%E0%A7%82%E0%A6%B2%E0%A7%8D%E0%A6%AF%E0%A6%B9%E0%A6%BE%E0%A6%B0-%E0%A6%B8%E0%A6%82%E0%A6%B6%E0%A7%8B%E0%A6%A7%E0%A6%A8-%E0%A6%AC%E0%A6%BF%E0%A6%9C%E0%A7%8D%E0%A6%9E%E0%A6%AA%E0%A7%8D%E0%A6%A4%E0%A6%BF-y9pupl-6a21604d265639b451fd0775',
    this.sourceTitle = 'Bangladesh Energy Regulatory Commission (BERC) Electricity Tariff Notices',
    this.effectiveDate = '2026-06',
    this.lastVerifiedDate = '2026-11-28',
  });

  bool get isActive => effectiveTo == null || effectiveTo!.isAfter(DateTime.now());
}
