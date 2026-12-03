import 'dart:math';
import '../../data/models/bill_calculation.dart';
import '../../data/models/tariff_plan.dart';

class ElectricityBillCalculator {
  const ElectricityBillCalculator._();

  static const ElectricityBillCalculator instance = ElectricityBillCalculator._();

  /// Decimal-safe rounding to 2 decimal places to eliminate floating-point drift
  static double roundMoney(double value) {
    return (value * 100.0).roundToDouble() / 100.0;
  }

  /// Calculates the complete bill result based on the provided inputs
  BillCalculationResult calculate(BillCalculationInput input) {
    if (input.units < 0) {
      throw ArgumentError('Units consumed cannot be negative: ${input.units}');
    }
    if (input.peakUnits < 0 || input.offPeakUnits < 0) {
      throw ArgumentError('Peak or Off-Peak units cannot be negative.');
    }
    if (input.sanctionedLoadKw < 0) {
      throw ArgumentError('Sanctioned load cannot be negative: ${input.sanctionedLoadKw}');
    }

    final plan = input.tariffPlan;
    final loadKw = input.sanctionedLoadKw;
    final double totalUnits = input.isTimeOfUse
        ? roundMoney(input.peakUnits + input.offPeakUnits)
        : input.units;

    // 1. Calculate Slab / Energy Charge according to Category
    final slabRows = <SlabBreakdownRow>[];
    double energyCharge = 0.0;
    bool isLifelineApplied = false;

    if (plan.category == TariffCategory.ltA_Residential) {
      // --- RESIDENTIAL LT-A ---
      if (totalUnits <= plan.lifelineThreshold && plan.lifelineSlab != null) {
        // Lifeline applies
        isLifelineApplied = true;
        final lifelineRate = plan.lifelineSlab!.rate;
        final slabAmount = roundMoney(totalUnits * lifelineRate);
        energyCharge = slabAmount;

        slabRows.add(SlabBreakdownRow(
          slabIndex: 1,
          slabLabel: 'Lifeline (0–50)',
          slabLabelBn: 'লাইফলাইন (০–৫০)',
          unitsInSlab: totalUnits,
          ratePerUnit: lifelineRate,
          slabAmount: slabAmount,
          isLifeline: true,
        ));
      } else {
        // Normal slab progression applies from unit 0
        final slabs = plan.energyRates;
        double remainingUnits = totalUnits;
        double previousLimit = 0.0;

        for (int i = 0; i < slabs.length; i++) {
          final slab = slabs[i];
          final slabMax = slab.maxUnits;
          final slabCapacity = slabMax != null ? (slabMax - previousLimit) : double.infinity;

          final unitsInThisSlab = min(remainingUnits, slabCapacity);

          if (unitsInThisSlab > 0) {
            final slabAmount = roundMoney(unitsInThisSlab * slab.rate);
            energyCharge += slabAmount;

            final slabNumberBn = _getBanglaOrdinal(i + 1);
            slabRows.add(SlabBreakdownRow(
              slabIndex: i + 1,
              slabLabel: 'Slab ${i + 1} (${slab.label})',
              slabLabelBn: '$slabNumberBn ধাপ (${_bnDigits(slab.label)})',
              unitsInSlab: unitsInThisSlab,
              ratePerUnit: slab.rate,
              slabAmount: slabAmount,
              isLifeline: false,
            ));

            remainingUnits -= unitsInThisSlab;
          }

          if (slabMax != null) {
            previousLimit = slabMax;
          }
          if (remainingUnits <= 0) break;
        }
        energyCharge = roundMoney(energyCharge);
      }
    } else if (plan.category == TariffCategory.ltE_Commercial) {
      // --- COMMERCIAL & OFFICE LT-E ---
      if (input.isTimeOfUse && plan.timeOfUseRules != null) {
        final flatFallback = plan.timeOfUseRules!.flatRate ?? plan.energyRates.first.rate;
        final offPeakRate = plan.timeOfUseRules!.offPeakRate ?? flatFallback;
        final peakRate = plan.timeOfUseRules!.peakRate ?? flatFallback;
        final offPeakCost = roundMoney(input.offPeakUnits * offPeakRate);
        final peakCost = roundMoney(input.peakUnits * peakRate);

        energyCharge = roundMoney(offPeakCost + peakCost);

        if (input.offPeakUnits > 0 || input.peakUnits == 0) {
          slabRows.add(SlabBreakdownRow(
            slabIndex: 1,
            slabLabel: 'Off-Peak (11 PM–5 PM)',
            slabLabelBn: 'অফ-পিক (রাত ১১টা – বিকাল ৫টা)',
            unitsInSlab: input.offPeakUnits,
            ratePerUnit: offPeakRate,
            slabAmount: offPeakCost,
          ));
        }
        if (input.peakUnits > 0) {
          slabRows.add(SlabBreakdownRow(
            slabIndex: 2,
            slabLabel: 'Peak (5 PM–11 PM)',
            slabLabelBn: 'পিক (বিকাল ৫টা – রাত ১১টা)',
            unitsInSlab: input.peakUnits,
            ratePerUnit: peakRate,
            slabAmount: peakCost,
          ));
        }
      } else {
        // Flat commercial rate
        final rate = plan.timeOfUseRules?.flatRate ?? plan.energyRates.first.rate;
        energyCharge = roundMoney(totalUnits * rate);
        slabRows.add(SlabBreakdownRow(
          slabIndex: 1,
          slabLabel: 'Commercial Flat',
          slabLabelBn: 'বাণিজ্যিক একই রেট',
          unitsInSlab: totalUnits,
          ratePerUnit: rate,
          slabAmount: energyCharge,
        ));
      }
    } else if (plan.category == TariffCategory.ltB_Irrigation) {
      // --- IRRIGATION / AGRICULTURE LT-B ---
      final rate = plan.energyRates.first.rate; // 6.04
      energyCharge = roundMoney(totalUnits * rate);
      slabRows.add(SlabBreakdownRow(
        slabIndex: 1,
        slabLabel: 'Agricultural Rate',
        slabLabelBn: 'সেচ ও কৃষি রেট',
        unitsInSlab: totalUnits,
        ratePerUnit: rate,
        slabAmount: energyCharge,
      ));
    } else {
      // --- OTHER PLANS (Industry, Institutional, EV, Temporary, etc.) ---
      if (input.isTimeOfUse && plan.timeOfUseRules?.hasTimeOfUse == true) {
        final offPeakRate = plan.timeOfUseRules!.offPeakRate ?? plan.energyRates.first.rate;
        final peakRate = plan.timeOfUseRules!.peakRate ?? plan.energyRates.first.rate;
        final offPeakCost = roundMoney(input.offPeakUnits * offPeakRate);
        final peakCost = roundMoney(input.peakUnits * peakRate);

        energyCharge = roundMoney(offPeakCost + peakCost);
        slabRows.add(SlabBreakdownRow(
          slabIndex: 1,
          slabLabel: 'Off-Peak',
          slabLabelBn: 'অফ-পিক',
          unitsInSlab: input.offPeakUnits,
          ratePerUnit: offPeakRate,
          slabAmount: offPeakCost,
        ));
        slabRows.add(SlabBreakdownRow(
          slabIndex: 2,
          slabLabel: 'Peak',
          slabLabelBn: 'পিক',
          unitsInSlab: input.peakUnits,
          ratePerUnit: peakRate,
          slabAmount: peakCost,
        ));
      } else if (plan.energyRates.length > 1) {
        // General slab logic
        double remainingUnits = totalUnits;
        double previousLimit = 0.0;
        for (int i = 0; i < plan.energyRates.length; i++) {
          final slab = plan.energyRates[i];
          final slabMax = slab.maxUnits;
          final slabCapacity = slabMax != null ? (slabMax - previousLimit) : double.infinity;
          final unitsInThisSlab = min(remainingUnits, slabCapacity);
          if (unitsInThisSlab > 0) {
            final slabAmount = roundMoney(unitsInThisSlab * slab.rate);
            energyCharge += slabAmount;
            slabRows.add(SlabBreakdownRow(
              slabIndex: i + 1,
              slabLabel: 'Slab ${i + 1} (${slab.label})',
              slabLabelBn: '${_getBanglaOrdinal(i + 1)} ধাপ (${_bnDigits(slab.label)})',
              unitsInSlab: unitsInThisSlab,
              ratePerUnit: slab.rate,
              slabAmount: slabAmount,
            ));
            remainingUnits -= unitsInThisSlab;
          }
          if (slabMax != null) previousLimit = slabMax;
          if (remainingUnits <= 0) break;
        }
        energyCharge = roundMoney(energyCharge);
      } else {
        final rate = plan.energyRates.first.rate;
        energyCharge = roundMoney(totalUnits * rate);
        slabRows.add(SlabBreakdownRow(
          slabIndex: 1,
          slabLabel: plan.name,
          slabLabelBn: plan.nameBn,
          unitsInSlab: totalUnits,
          ratePerUnit: rate,
          slabAmount: energyCharge,
        ));
      }
    }

    // 2. Demand Charge (sanctioned load * demand rate)
    final demandCharge = roundMoney(loadKw * plan.demandCharge);

    // 3. Meter Rent
    final double meterRent;
    switch (input.meterRentOption) {
      case MeterRentOption.auto:
        meterRent = autoMeterRent(input);
        break;
      case MeterRentOption.zero:
        meterRent = 0.0;
        break;
      case MeterRentOption.singleDefault40:
        meterRent = 40.0;
        break;
      case MeterRentOption.threeDefault250:
        meterRent = 250.0;
        break;
      case MeterRentOption.custom:
        meterRent = max(0.0, input.customMeterRent);
        break;
    }

    // 4. Subtotal Before VAT
    final subtotalBeforeVat = roundMoney(energyCharge + demandCharge + meterRent);

    // 5. Prepaid Rebate: BERC June 2026 notice, clause 4 — 0.5% on the net bill
    // excluding VAT (energy + demand charge + meter rent).
    double prepaidRebate = 0.0;
    if (input.billingType == BillingType.prepaid && input.prepaidRebateEnabled) {
      prepaidRebate = roundMoney(subtotalBeforeVat * (plan.prepaidRebateRate / 100.0));
    }

    // 6. One-time Payment Rebate (if selected by user)
    // No such rebate exists in the BERC tariff. v1.1.1 misread the "one-time" (এককালীন)
    // 5% late-payment surcharge in BERC order 2024/22, terms clause 1, as a rebate.
    // Always 0; the input flag is kept only so older call sites still compile.
    const double oneTimeRebate = 0.0;

    // 7. VAT (5% on subtotal before VAT)
    final vatRate = input.customVatRate ?? plan.vatRate;
    final vat = roundMoney(subtotalBeforeVat * (vatRate / 100.0));

    // 8. Late Payment Surcharge (if enabled)
    double lateSurcharge = 0.0;
    if (input.latePaymentEnabled) {
      // BERC order 2024/22, terms clause 1: one-time 5% late-payment surcharge on the bill
      // (taken here as the bill before VAT), with no further surcharge on the surcharge.
      lateSurcharge = roundMoney(subtotalBeforeVat * (plan.latePaymentSurchargeRate / 100.0));
    }

    // 9. Arrears & Other Adjustments
    final arrears = roundMoney(input.arrears);
    final otherCharges = roundMoney(input.otherAdjustments);

    // 10. Estimated Total
    final rawTotal = subtotalBeforeVat -
        prepaidRebate -
        oneTimeRebate +
        vat +
        lateSurcharge +
        arrears +
        otherCharges;
    final estimatedTotal = max(0.0, roundMoney(rawTotal));

    // 11. Effective Rates
    final energyOnlyRate = totalUnits > 0 ? roundMoney(energyCharge / totalUnits) : 0.0;
    final effectiveRate = totalUnits > 0 ? roundMoney(estimatedTotal / totalUnits) : 0.0;

    // 12. Educational Notes & Explanations
    final notes = <String>[];
    final notesBn = <String>[];

    if (plan.category == TariffCategory.ltA_Residential) {
      if (isLifelineApplied) {
        notes.add(
          'You used 50 units or less, so the cheaper lifeline rate (৳${_fmt(plan.lifelineSlab!.rate)}/unit) applies.',
        );
        notesBn.add(
          'মাসে ৫০ ইউনিট বা তার কম খরচ হয়েছে, তাই কম দামের লাইফলাইন রেট (৳${_fmt(plan.lifelineSlab!.rate, bn: true)}/ইউনিট) ধরা হয়েছে।',
        );
      } else if (totalUnits > 50) {
        notes.add(
          'You used more than 50 units, so the lifeline rate doesn\'t apply. Billing starts at the 1st slab rate (৳${_fmt(plan.energyRates.first.rate)}/unit) and goes up slab by slab.',
        );
        notesBn.add(
          'মাসে ৫০ ইউনিটের বেশি খরচ হয়েছে, তাই লাইফলাইন রেট পাবেন না। প্রথম ইউনিট থেকেই ১ম ধাপের রেট (৳${_fmt(plan.energyRates.first.rate, bn: true)}/ইউনিট) ধরে, ধাপে ধাপে হিসাব হয়েছে।',
        );
      }
      notes.add(
        'Demand charge is based on your sanctioned load (${_fmt(loadKw)} kW), not the units you use: ৳${_fmt(plan.demandCharge)} per kW.',
      );
      notesBn.add(
        'ডিমান্ড চার্জ কত ইউনিট খরচ হলো তার ওপর নয়, আপনার অনুমোদিত লোডের (${_fmt(loadKw, bn: true)} kW) ওপর ধরা হয়: প্রতি kW ৳${_fmt(plan.demandCharge, bn: true)}।',
      );
    } else if (plan.category == TariffCategory.ltE_Commercial) {
      final tou = plan.timeOfUseRules;
      final flat = tou?.flatRate ?? plan.energyRates.first.rate;
      if (input.isTimeOfUse) {
        final peak = tou?.peakRate ?? flat;
        final off = tou?.offPeakRate ?? flat;
        notes.add(
          'Commercial Peak rate is ৳${_fmt(peak)}/unit (5 PM to 11 PM) and Off-Peak rate is ৳${_fmt(off)}/unit.',
        );
        notesBn.add(
          'বিকাল ৫টা থেকে রাত ১১টা পিক সময়ে প্রতি ইউনিট ৳${_fmt(peak, bn: true)}, বাকি সময়ে (অফ-পিক) ৳${_fmt(off, bn: true)}।',
        );
      } else {
        notes.add('Flat commercial rate is ৳${_fmt(flat)}/unit.');
        notesBn.add('বাণিজ্যিক সংযোগে সব ইউনিট একই রেটে: প্রতি ইউনিট ৳${_fmt(flat, bn: true)}।');
      }
      notes.add(
        'Demand charge is ৳${_fmt(plan.demandCharge)} per kW a month on your sanctioned load (${_fmt(loadKw)} kW).',
      );
      notesBn.add(
        'ডিমান্ড চার্জ অনুমোদিত লোডের (${_fmt(loadKw, bn: true)} kW) ওপর, প্রতি kW মাসে ৳${_fmt(plan.demandCharge, bn: true)}।',
      );
    } else if (plan.category == TariffCategory.ltB_Irrigation) {
      final rate = plan.energyRates.first.rate;
      notes.add('Subsidized agricultural energy rate is ৳${_fmt(rate)}/unit.');
      notesBn.add('সেচ ও কৃষি পাম্পের জন্য সরকারি ভর্তুকির রেট: প্রতি ইউনিট ৳${_fmt(rate, bn: true)}।');
      notes.add(
        'Demand charge is ৳${_fmt(plan.demandCharge)} per kW a month on your sanctioned load (${_fmt(loadKw)} kW).',
      );
      notesBn.add(
        'ডিমান্ড চার্জ অনুমোদিত লোডের (${_fmt(loadKw, bn: true)} kW) ওপর, প্রতি kW মাসে ৳${_fmt(plan.demandCharge, bn: true)}।',
      );
    } else {
      // Other categories: show the plan's own notes, which hold its current rates.
      notes.addAll(plan.notes);
      notesBn.addAll(plan.notesBn);
    }

    return BillCalculationResult(
      units: totalUnits,
      sanctionedLoadKw: loadKw,
      meterPhase: input.meterPhase,
      billingType: input.billingType,
      energyCharge: energyCharge,
      demandCharge: demandCharge,
      meterRent: meterRent,
      subtotalBeforeVat: subtotalBeforeVat,
      prepaidRebate: prepaidRebate,
      oneTimePaymentRebate: oneTimeRebate,
      vatRate: vatRate,
      vat: vat,
      latePaymentSurcharge: lateSurcharge,
      arrears: arrears,
      otherCharges: otherCharges,
      estimatedTotal: estimatedTotal,
      effectiveRatePerUnit: effectiveRate,
      energyOnlyRatePerUnit: energyOnlyRate,
      isLifelineApplied: isLifelineApplied,
      slabBreakdown: slabRows,
      educationalNotes: notes,
      educationalNotesBn: notesBn,
      calculationTime: DateTime.now(),
      isTimeOfUse: input.isTimeOfUse,
      peakUnits: input.peakUnits,
      offPeakUnits: input.offPeakUnits,
      distributor: input.distributor,
      category: plan.category,
      categoryName: plan.name,
      categoryNameBn: plan.nameBn,
    );
  }

  /// Formats a rate for notes: 18.43 -> "18.43", 90.0 -> "90". Bangla digits when [bn].
  /// Palli Bidyut Samity postpaid bills charge ৳10 a month for a
  /// single-phase meter owned by the samity (see real LT-A PBS bills from
  /// 2026), not the ৳40 that prepaid and city-company meters carry.
  static const double pbsPostpaidSinglePhaseMeterRent = 10.0;

  /// Meter rent used when the user leaves it on "auto".
  static double autoMeterRent(BillCalculationInput input) {
    final plan = input.tariffPlan;
    if (input.meterPhase != MeterPhase.singlePhase) {
      return plan.meterRentRules.threePhaseDefault;
    }
    if (input.distributor?.id == 'breb' && input.billingType == BillingType.postpaid) {
      return pbsPostpaidSinglePhaseMeterRent;
    }
    return plan.meterRentRules.singlePhaseDefault;
  }

  static String _bnDigits(String text) {
    const digits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    return text.replaceAllMapped(RegExp(r'[0-9]'), (m) => digits[int.parse(m[0]!)]);
  }

  static String _fmt(double value, {bool bn = false}) {
    final text = value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
    if (!bn) return text;
    const digits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    return text.replaceAllMapped(RegExp(r'[0-9]'), (m) => digits[int.parse(m[0]!)]);
  }

  static String _getBanglaOrdinal(int number) {
    switch (number) {
      case 1:
        return '১ম';
      case 2:
        return '২য়';
      case 3:
        return '৩য়';
      case 4:
        return '৪র্থ';
      case 5:
        return '৫ম';
      case 6:
        return '৬ষ্ঠ';
      default:
        return '$number-তম';
    }
  }
}
