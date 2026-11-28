import 'dart:math';
import '../../data/models/bill_calculation.dart';
import '../../data/models/tariff_plan.dart';
import '../../data/repositories/tariff_repository.dart';
import 'electricity_bill_calculator.dart';

class PrepaidRechargeResult {
  final double rechargeAmount;
  final double meterRent;
  final double demandCharge;
  final double fixedChargesSubtotal;
  final double fixedVat;
  final double energyVat;
  final double totalVat;
  final double prepaidRebate;
  final double usableEnergyValue;
  final double estimatedUnits;
  final List<String> notes;
  final List<String> notesBn;

  const PrepaidRechargeResult({
    required this.rechargeAmount,
    required this.meterRent,
    required this.demandCharge,
    required this.fixedChargesSubtotal,
    required this.fixedVat,
    required this.energyVat,
    required this.totalVat,
    required this.prepaidRebate,
    required this.usableEnergyValue,
    required this.estimatedUnits,
    required this.notes,
    required this.notesBn,
  });
}

class PrepaidRechargeCalculator {
  const PrepaidRechargeCalculator._();

  static const PrepaidRechargeCalculator instance = PrepaidRechargeCalculator._();

  PrepaidRechargeResult calculate({
    required double rechargeAmount,
    required double sanctionedLoadKw,
    MeterPhase meterPhase = MeterPhase.singlePhase,
    double? customMeterRent,
    TariffPlan? tariffPlan,
    bool isFirstRechargeOfMonth = true,
  }) {
    if (rechargeAmount <= 0) {
      throw ArgumentError('Recharge amount must be positive');
    }

    final plan = tariffPlan ?? TariffRepository.defaultResidentialTariff;

    final double meterRent;
    if (isFirstRechargeOfMonth) {
      meterRent = customMeterRent ??
          (meterPhase == MeterPhase.singlePhase
              ? plan.meterRentRules.singlePhaseDefault
              : plan.meterRentRules.threePhaseDefault);
    } else {
      meterRent = 0.0;
    }

    final demandCharge = isFirstRechargeOfMonth
        ? ElectricityBillCalculator.roundMoney(sanctionedLoadKw * plan.demandCharge)
        : 0.0;

    final fixedChargesSubtotal = ElectricityBillCalculator.roundMoney(meterRent + demandCharge);
    final fixedVat = ElectricityBillCalculator.roundMoney(fixedChargesSubtotal * (plan.vatRate / 100.0));
    final totalFixedDeduction = fixedChargesSubtotal + fixedVat;

    final remainingForEnergy = max(0.0, rechargeAmount - totalFixedDeduction);

    // Energy portion before VAT: Remaining = E + (E * 0.05) => E = Remaining / 1.05
    final netEnergyBase = remainingForEnergy > 0
        ? ElectricityBillCalculator.roundMoney(remainingForEnergy / (1.0 + (plan.vatRate / 100.0)))
        : 0.0;
    final energyVat = ElectricityBillCalculator.roundMoney(remainingForEnergy - netEnergyBase);
    final totalVat = ElectricityBillCalculator.roundMoney(fixedVat + energyVat);

    // 0.5% prepaid government rebate added onto energy balance
    final prepaidRebate = ElectricityBillCalculator.roundMoney(
      netEnergyBase * (plan.prepaidRebateRate / 100.0),
    );

    final usableEnergyValue = ElectricityBillCalculator.roundMoney(netEnergyBase + prepaidRebate);

    // Units this balance buys, assuming it is the month's first recharge
    // and no units have been used yet this month.
    final estimatedUnits = ElectricityBillCalculator.roundMoney(
      estimateUnitsForBalance(usableEnergyValue, plan),
    );

    final isResidential = plan.category == TariffCategory.ltA_Residential;
    final notes = <String>[
      'Fixed charges (Meter rent: ৳${meterRent.toStringAsFixed(2)}, Demand charge: ৳${demandCharge.toStringAsFixed(2)}) are deducted automatically on your first recharge of the billing month.',
      'A 0.5% prepaid rebate is added to your net energy balance.',
      if (isResidential)
        'Important Lifeline Rule: If monthly consumption exceeds 50 units, the prepaid meter will retroactively adjust earlier units from the lifeline rate (৳${_fmt(plan.lifelineSlab?.rate ?? 0)}) to the regular first slab rate (৳${_fmt(plan.energyRates.isNotEmpty ? plan.energyRates.first.rate : 0)}).',
    ];

    final notesBn = <String>[
      'মাসের প্রথম রিচার্জ থেকে মিটার ভাড়া (৳${_fmt(bn: true, meterRent)}) আর ডিমান্ড চার্জ (৳${_fmt(bn: true, demandCharge)}) নিজে থেকেই কেটে নেয়।',
      'বাকি টাকার সাথে ০.৫% প্রিপেইড ছাড় যোগ হয়।',
      if (isResidential)
        'খেয়াল রাখুন: মাসে ৫০ ইউনিট পার হলে মিটার আগের ইউনিটগুলোও লাইফলাইন রেটের (৳${_fmt(bn: true, plan.lifelineSlab?.rate ?? 0)}) বদলে ১ম ধাপের রেটে (৳${_fmt(bn: true, plan.energyRates.isNotEmpty ? plan.energyRates.first.rate : 0)}) হিসাব করে টাকা কেটে নিতে পারে।',
    ];

    return PrepaidRechargeResult(
      rechargeAmount: rechargeAmount,
      meterRent: meterRent,
      demandCharge: demandCharge,
      fixedChargesSubtotal: fixedChargesSubtotal,
      fixedVat: fixedVat,
      energyVat: energyVat,
      totalVat: totalVat,
      prepaidRebate: prepaidRebate,
      usableEnergyValue: usableEnergyValue,
      estimatedUnits: estimatedUnits,
      notes: notes,
      notesBn: notesBn,
    );
  }

  /// How many units [balance] (energy value, VAT already removed) buys under [plan].
  ///
  /// Residential: if the whole month stays at or under the lifeline limit, every
  /// unit costs the lifeline rate. Past the limit, the meter re-bills from unit 0
  /// on the normal slabs, so a balance between the two limits still buys exactly
  /// the lifeline limit (the next unit would re-price everything).
  static double estimateUnitsForBalance(double balance, TariffPlan plan) {
    if (balance <= 0 || plan.energyRates.isEmpty) return 0.0;

    final lifeline = plan.lifelineSlab;
    final limit = plan.lifelineThreshold;
    if (lifeline != null && limit > 0) {
      if (balance <= limit * lifeline.rate) {
        return balance / lifeline.rate;
      }
      return max(limit, _unitsOnSlabs(balance, plan.energyRates));
    }

    if (plan.energyRates.length == 1) {
      final flat = plan.timeOfUseRules?.flatRate ?? plan.energyRates.first.rate;
      return balance / flat;
    }
    return _unitsOnSlabs(balance, plan.energyRates);
  }

  static double _unitsOnSlabs(double balance, List<TariffSlab> slabs) {
    var remaining = balance;
    var units = 0.0;
    var previousLimit = 0.0;
    for (final slab in slabs) {
      final capacity = slab.maxUnits != null ? slab.maxUnits! - previousLimit : double.infinity;
      final costOfSlab = capacity * slab.rate;
      if (remaining <= costOfSlab) {
        return units + remaining / slab.rate;
      }
      units += capacity;
      remaining -= costOfSlab;
      if (slab.maxUnits != null) previousLimit = slab.maxUnits!;
    }
    return units;
  }

  static String _fmt(double value, {bool bn = false}) {
    final text = value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
    if (!bn) return text;
    const digits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    return text.replaceAllMapped(RegExp(r'[0-9]'), (m) => digits[int.parse(m[0]!)]);
  }
}
