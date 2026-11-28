import 'distributor_company.dart';
import 'tariff_plan.dart';

enum MeterPhase {
  singlePhase,
  threePhase,
}

enum BillingType {
  postpaid,
  prepaid,
}

enum MeterRentOption {
  auto,
  zero,
  singleDefault40,
  threeDefault250,
  custom,
}

class BillCalculationInput {
  final double units;
  final double sanctionedLoadKw;
  final MeterPhase meterPhase;
  final BillingType billingType;
  final MeterRentOption meterRentOption;
  final double customMeterRent;
  final double? customVatRate;
  final bool prepaidRebateEnabled;
  /// Ignored. BERC has no one-time payment rebate (see ElectricityBillCalculator).
  final bool oneTimeRebateEnabled;
  final bool latePaymentEnabled;
  final double arrears;
  final double otherAdjustments;
  final TariffPlan tariffPlan;
  final bool isTimeOfUse;
  final double peakUnits;
  final double offPeakUnits;
  final DistributorCompany? distributor;

  const BillCalculationInput({
    required this.units,
    required this.sanctionedLoadKw,
    this.meterPhase = MeterPhase.singlePhase,
    this.billingType = BillingType.postpaid,
    this.meterRentOption = MeterRentOption.auto,
    this.customMeterRent = 0.0,
    this.customVatRate,
    this.prepaidRebateEnabled = true,
    this.oneTimeRebateEnabled = false,
    this.latePaymentEnabled = false,
    this.arrears = 0.0,
    this.otherAdjustments = 0.0,
    required this.tariffPlan,
    this.isTimeOfUse = false,
    this.peakUnits = 0.0,
    this.offPeakUnits = 0.0,
    this.distributor,
  });

  BillCalculationInput copyWith({
    double? units,
    double? sanctionedLoadKw,
    MeterPhase? meterPhase,
    BillingType? billingType,
    MeterRentOption? meterRentOption,
    double? customMeterRent,
    double? customVatRate,
    bool? prepaidRebateEnabled,
    bool? oneTimeRebateEnabled,
    bool? latePaymentEnabled,
    double? arrears,
    double? otherAdjustments,
    TariffPlan? tariffPlan,
    bool? isTimeOfUse,
    double? peakUnits,
    double? offPeakUnits,
    DistributorCompany? distributor,
  }) {
    return BillCalculationInput(
      units: units ?? this.units,
      sanctionedLoadKw: sanctionedLoadKw ?? this.sanctionedLoadKw,
      meterPhase: meterPhase ?? this.meterPhase,
      billingType: billingType ?? this.billingType,
      meterRentOption: meterRentOption ?? this.meterRentOption,
      customMeterRent: customMeterRent ?? this.customMeterRent,
      customVatRate: customVatRate ?? this.customVatRate,
      prepaidRebateEnabled: prepaidRebateEnabled ?? this.prepaidRebateEnabled,
      oneTimeRebateEnabled: oneTimeRebateEnabled ?? this.oneTimeRebateEnabled,
      latePaymentEnabled: latePaymentEnabled ?? this.latePaymentEnabled,
      arrears: arrears ?? this.arrears,
      otherAdjustments: otherAdjustments ?? this.otherAdjustments,
      tariffPlan: tariffPlan ?? this.tariffPlan,
      isTimeOfUse: isTimeOfUse ?? this.isTimeOfUse,
      peakUnits: peakUnits ?? this.peakUnits,
      offPeakUnits: offPeakUnits ?? this.offPeakUnits,
      distributor: distributor ?? this.distributor,
    );
  }
}

class SlabBreakdownRow {
  final int slabIndex;
  final String slabLabel;
  final String slabLabelBn;
  final double unitsInSlab;
  final double ratePerUnit;
  final double slabAmount;
  final bool isLifeline;

  const SlabBreakdownRow({
    required this.slabIndex,
    required this.slabLabel,
    required this.slabLabelBn,
    required this.unitsInSlab,
    required this.ratePerUnit,
    required this.slabAmount,
    this.isLifeline = false,
  });
}

class BillCalculationResult {
  final double units;
  final double sanctionedLoadKw;
  final MeterPhase meterPhase;
  final BillingType billingType;
  final double energyCharge;
  final double demandCharge;
  final double meterRent;
  final double subtotalBeforeVat;
  final double prepaidRebate;
  final double oneTimePaymentRebate;
  final double vatRate;
  final double vat;
  final double latePaymentSurcharge;
  final double arrears;
  final double otherCharges;
  final double estimatedTotal;
  final double effectiveRatePerUnit;
  final double energyOnlyRatePerUnit;
  final bool isLifelineApplied;
  final List<SlabBreakdownRow> slabBreakdown;
  final List<String> educationalNotes;
  final List<String> educationalNotesBn;
  final DateTime calculationTime;
  final bool isTimeOfUse;
  final double peakUnits;
  final double offPeakUnits;
  final DistributorCompany? distributor;
  final TariffCategory category;
  final String categoryName;
  final String categoryNameBn;

  const BillCalculationResult({
    required this.units,
    required this.sanctionedLoadKw,
    required this.meterPhase,
    required this.billingType,
    required this.energyCharge,
    required this.demandCharge,
    required this.meterRent,
    required this.subtotalBeforeVat,
    required this.prepaidRebate,
    required this.oneTimePaymentRebate,
    required this.vatRate,
    required this.vat,
    required this.latePaymentSurcharge,
    required this.arrears,
    required this.otherCharges,
    required this.estimatedTotal,
    required this.effectiveRatePerUnit,
    required this.energyOnlyRatePerUnit,
    required this.isLifelineApplied,
    required this.slabBreakdown,
    this.educationalNotes = const [],
    this.educationalNotesBn = const [],
    required this.calculationTime,
    this.isTimeOfUse = false,
    this.peakUnits = 0.0,
    this.offPeakUnits = 0.0,
    this.distributor,
    this.category = TariffCategory.ltA_Residential,
    this.categoryName = 'Residential LT-A',
    this.categoryNameBn = 'আবাসিক এলটি-এ',
  });
}
