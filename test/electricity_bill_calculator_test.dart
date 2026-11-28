import 'package:flutter_test/flutter_test.dart';
import 'package:se_bill_calculator_bd/data/models/bill_calculation.dart';
import 'package:se_bill_calculator_bd/data/repositories/tariff_repository.dart';
import 'package:se_bill_calculator_bd/domain/calculators/electricity_bill_calculator.dart';
import 'package:se_bill_calculator_bd/domain/calculators/prepaid_recharge_calculator.dart';

void main() {
  final calculator = ElectricityBillCalculator.instance;
  final defaultPlan = TariffRepository.defaultResidentialTariff;

  BillCalculationInput makeInput({
    required double units,
    double load = 2.0,
    MeterPhase phase = MeterPhase.singlePhase,
    BillingType billing = BillingType.postpaid,
    MeterRentOption meterRentOption = MeterRentOption.auto,
    double customMeterRent = 0.0,
    bool prepaidRebate = true,
    bool oneTimeRebate = false,
    bool latePayment = false,
    double arrears = 0.0,
    double otherAdjustments = 0.0,
  }) {
    return BillCalculationInput(
      units: units,
      sanctionedLoadKw: load,
      meterPhase: phase,
      billingType: billing,
      meterRentOption: meterRentOption,
      customMeterRent: customMeterRent,
      prepaidRebateEnabled: prepaidRebate,
      oneTimeRebateEnabled: oneTimeRebate,
      latePaymentEnabled: latePayment,
      arrears: arrears,
      otherAdjustments: otherAdjustments,
      tariffPlan: defaultPlan,
    );
  }

  group('ElectricityBillCalculator Residential LT-A Tests', () {
    test('1. 0 units consumption', () {
      final res = calculator.calculate(makeInput(units: 0));
      expect(res.energyCharge, 0.0);
      expect(res.isLifelineApplied, true);
      expect(res.demandCharge, 84.0); // 2 kW * 42
      expect(res.meterRent, 40.0);
      expect(res.subtotalBeforeVat, 124.0);
      expect(res.vat, 6.20); // 5% of 124.0
      expect(res.estimatedTotal, 130.20);
    });

    test('2. 1 unit consumption (Lifeline)', () {
      final res = calculator.calculate(makeInput(units: 1));
      expect(res.energyCharge, 4.63);
      expect(res.isLifelineApplied, true);
    });

    test('3. 50 units (Lifeline boundary test)', () {
      final res = calculator.calculate(makeInput(units: 50));
      expect(res.isLifelineApplied, true);
      expect(res.energyCharge, 231.50); // 50 * 4.63
      expect(res.demandCharge, 84.0);
      expect(res.meterRent, 40.0);
      expect(res.subtotalBeforeVat, 355.50);
      expect(res.vat, 17.78); // 5% of 355.50 = 17.775 -> 17.78
      expect(res.estimatedTotal, 373.28);
    });

    test('4. 51 units (Threshold jump test from Lifeline to Slab 1)', () {
      final res = calculator.calculate(makeInput(units: 51));
      expect(res.isLifelineApplied, false);
      expect(res.energyCharge, 268.26); // 51 * 5.26 (Normal slab 1 applies from beginning)
      expect(res.slabBreakdown.length, 1);
      expect(res.slabBreakdown.first.ratePerUnit, 5.26);
      expect(res.demandCharge, 84.0);
      expect(res.meterRent, 40.0);
      expect(res.subtotalBeforeVat, 392.26);
      expect(res.vat, 19.61); // 5% of 392.26
      expect(res.estimatedTotal, 411.87);
    });

    test('5. 75 units (Top of Slab 1)', () {
      final res = calculator.calculate(makeInput(units: 75));
      expect(res.isLifelineApplied, false);
      expect(res.energyCharge, 394.50); // 75 * 5.26
      expect(res.slabBreakdown.length, 1);
    });

    test('6. 76 units (Transition to Slab 2)', () {
      final res = calculator.calculate(makeInput(units: 76));
      expect(res.slabBreakdown.length, 2);
      expect(res.slabBreakdown[0].unitsInSlab, 75.0);
      expect(res.slabBreakdown[0].slabAmount, 394.50);
      expect(res.slabBreakdown[1].unitsInSlab, 1.0);
      expect(res.slabBreakdown[1].ratePerUnit, 8.50);
      expect(res.slabBreakdown[1].slabAmount, 8.50);
      expect(res.energyCharge, 403.00); // 394.50 + 8.50
    });

    test('7. 100 units', () {
      final res = calculator.calculate(makeInput(units: 100));
      // 75 * 5.26 (394.50) + 25 * 8.50 (212.50) = 607.00
      expect(res.energyCharge, 607.00);
      expect(res.demandCharge, 84.0);
      expect(res.meterRent, 40.0);
      expect(res.subtotalBeforeVat, 731.00);
      expect(res.vat, 36.55);
      expect(res.estimatedTotal, 767.55);
    });

    test('8. 200 units (Top of Slab 2)', () {
      final res = calculator.calculate(makeInput(units: 200));
      // 75 * 5.26 (394.50) + 125 * 8.50 (1062.50) = 1457.00
      expect(res.energyCharge, 1457.00);
      expect(res.demandCharge, 84.0);
      expect(res.meterRent, 40.0);
      expect(res.subtotalBeforeVat, 1581.00);
      expect(res.vat, 79.05);
      expect(res.estimatedTotal, 1660.05);
    });

    test('9. 201 units (Transition to Slab 3)', () {
      final res = calculator.calculate(makeInput(units: 201));
      // 1457.00 + 1 * 9.10 = 1466.10
      expect(res.slabBreakdown.length, 3);
      expect(res.energyCharge, 1466.10);
    });

    test('10. 300 units (Top of Slab 3)', () {
      final res = calculator.calculate(makeInput(units: 300));
      // 1457.00 + 100 * 9.10 (910.00) = 2367.00
      expect(res.energyCharge, 2367.00);
    });

    test('11. 301 units (Transition to Slab 4)', () {
      final res = calculator.calculate(makeInput(units: 301));
      // 2367.00 + 1 * 9.62 = 2376.62
      expect(res.slabBreakdown.length, 4);
      expect(res.energyCharge, 2376.62);
    });

    test('12. 400 units (Top of Slab 4)', () {
      final res = calculator.calculate(makeInput(units: 400));
      // 2367.00 + 100 * 9.62 (962.00) = 3329.00
      expect(res.energyCharge, 3329.00);
    });

    test('13. 401 units (Transition to Slab 5)', () {
      final res = calculator.calculate(makeInput(units: 401));
      // 3329.00 + 1 * 15.01 = 3344.01
      expect(res.slabBreakdown.length, 5);
      expect(res.energyCharge, 3344.01);
    });

    test('14. 600 units (Top of Slab 5)', () {
      final res = calculator.calculate(makeInput(units: 600));
      // 3329.00 + 200 * 15.01 (3002.00) = 6331.00
      expect(res.energyCharge, 6331.00);
    });

    test('15. 601 units (Transition to Slab 6)', () {
      final res = calculator.calculate(makeInput(units: 601));
      // 6331.00 + 1 * 17.35 = 6348.35
      expect(res.slabBreakdown.length, 6);
      expect(res.energyCharge, 6348.35);
    });

    test('16. Large consumption (1000 units)', () {
      final res = calculator.calculate(makeInput(units: 1000));
      // 6331.00 + 400 * 17.35 (6940.00) = 13271.00
      expect(res.energyCharge, 13271.00);
    });

    test('17. Demand charge calculation with decimal load', () {
      final res = calculator.calculate(makeInput(units: 100, load: 3.5));
      // 3.5 kW * 42 = 147.00
      expect(res.demandCharge, 147.00);
    });

    test('18. VAT calculation test', () {
      final res = calculator.calculate(makeInput(units: 100, load: 2.0));
      expect(res.vat, 36.55);
      expect(res.vatRate, 5.0);
    });

    test('19. Prepaid rebate (0.5% on net bill excluding VAT, BERC June 2026 clause 4)', () {
      final res = calculator.calculate(makeInput(
        units: 100,
        billing: BillingType.prepaid,
        prepaidRebate: true,
      ));
      // Net bill before VAT = 607.00 + 84.00 + 40.00 = 731.00. 0.5% = 3.655 -> 3.66
      expect(res.prepaidRebate, 3.66);
      // Total: subtotal 731.00 - 3.66 + VAT 36.55 = 763.89
      expect(res.estimatedTotal, 763.89);
    });

    test('20. Meter rent variations (Auto single, auto three, custom, zero)', () {
      // Auto single phase -> 40
      final singleRes = calculator.calculate(makeInput(units: 50, phase: MeterPhase.singlePhase));
      expect(singleRes.meterRent, 40.0);

      // Auto three phase -> 250
      final threeRes = calculator.calculate(makeInput(units: 50, phase: MeterPhase.threePhase));
      expect(threeRes.meterRent, 250.0);

      // Zero rent
      final zeroRes = calculator.calculate(makeInput(
        units: 50,
        meterRentOption: MeterRentOption.zero,
      ));
      expect(zeroRes.meterRent, 0.0);

      // Custom rent
      final customRes = calculator.calculate(makeInput(
        units: 50,
        meterRentOption: MeterRentOption.custom,
        customMeterRent: 75.0,
      ));
      expect(customRes.meterRent, 75.0);
    });

    test('21. Sample test case from Section 38 (200 units, 2 kW load, single phase)', () {
      final res = calculator.calculate(makeInput(units: 200, load: 2.0));
      // Slab 1: 75 * 5.26 = 394.50
      // Slab 2: 125 * 8.50 = 1062.50
      // Energy Charge = 1457.00
      // Demand Charge = 2 * 42 = 84.00
      // Meter Rent = 40.00
      // Subtotal before VAT = 1581.00
      // VAT (5%) = 79.05
      // Total = 1660.05
      expect(res.energyCharge, 1457.00);
      expect(res.demandCharge, 84.00);
      expect(res.meterRent, 40.00);
      expect(res.subtotalBeforeVat, 1581.00);
      expect(res.vat, 79.05);
      expect(res.estimatedTotal, 1660.05);
      expect(res.effectiveRatePerUnit, 8.30); // 1660.05 / 200 = 8.30
      expect(res.energyOnlyRatePerUnit, 7.29); // 1457.00 / 200 = 7.285 -> 7.29
    });

    test('22. Combined adjustments (late payment, arrears; no one-time rebate exists)', () {
      final res = calculator.calculate(makeInput(
        units: 200,
        load: 2.0,
        oneTimeRebate: true, // ignored: BERC defines no such rebate
        latePayment: true, // BERC 2024/22 terms §1: 5% of bill before VAT 1581.00 = 79.05
        arrears: 150.0,
        otherAdjustments: 20.0,
      ));
      // subtotal 1581.00 + VAT 79.05 + late 79.05 + arrears 150.00 + other 20.00 = 1909.10
      expect(res.oneTimePaymentRebate, 0.0);
      expect(res.latePaymentSurcharge, 79.05);
      expect(res.estimatedTotal, 1909.10);
    });

    test('23. Invalid input exceptions (Negative units / load)', () {
      expect(() => calculator.calculate(makeInput(units: -5)), throwsArgumentError);
      expect(() => calculator.calculate(makeInput(units: 10, load: -1)), throwsArgumentError);
    });

    test('24. Prepaid Recharge Calculator test', () {
      final prepaidCalc = PrepaidRechargeCalculator.instance;
      final rechargeRes = prepaidCalc.calculate(
        rechargeAmount: 1000.0,
        sanctionedLoadKw: 2.0,
        meterPhase: MeterPhase.singlePhase,
        tariffPlan: defaultPlan,
      );

      expect(rechargeRes.meterRent, 40.0);
      expect(rechargeRes.demandCharge, 84.0);
      expect(rechargeRes.fixedChargesSubtotal, 124.0);
      expect(rechargeRes.usableEnergyValue, 832.52);
      expect(rechargeRes.prepaidRebate, 4.14);
      // 832.52: 75 units x 5.26 = 394.50, then 438.02 / 8.50 = 51.53 -> 126.53 units
      expect(rechargeRes.estimatedUnits, 126.53);
    });

    test('25. Commercial LT-E Flat calculation test (100 units, 5 kW load)', () {
      final commPlan = TariffRepository.commercialTariff;
      final input = BillCalculationInput(
        units: 100,
        sanctionedLoadKw: 5.0,
        tariffPlan: commPlan,
      );
      final res = calculator.calculate(input);

      // Energy: 100 * 15.36 = 1536.00
      // Demand: 5 * 90 = 450.00
      // Meter rent: 40.00
      // Subtotal: 2026.00
      // VAT (5%): 101.30
      // Total: 2127.30
      expect(res.energyCharge, 1536.00);
      expect(res.demandCharge, 450.00);
      expect(res.meterRent, 40.00);
      expect(res.subtotalBeforeVat, 2026.00);
      expect(res.vat, 101.30);
      expect(res.estimatedTotal, 2127.30);
      expect(res.slabBreakdown.length, 1);
    });

    test('26. Commercial LT-E TOU calculation test (Peak 50, Off-Peak 150, 5 kW load)', () {
      final commPlan = TariffRepository.commercialTariff;
      final input = BillCalculationInput(
        units: 200,
        sanctionedLoadKw: 5.0,
        tariffPlan: commPlan,
        isTimeOfUse: true,
        peakUnits: 50,
        offPeakUnits: 150,
      );
      final res = calculator.calculate(input);

      // Off-peak: 150 * 13.82 = 2073.00
      // Peak: 50 * 18.43 = 921.50
      // Energy: 2994.50
      // Demand: 5 * 90 = 450.00
      // Meter rent: 40.00
      // Subtotal: 3484.50
      // VAT (5% of 3484.50 = 174.225 -> 174.23)
      // Total: 3658.73
      expect(res.energyCharge, 2994.50);
      expect(res.demandCharge, 450.00);
      expect(res.meterRent, 40.00);
      expect(res.subtotalBeforeVat, 3484.50);
      expect(res.vat, 174.23);
      expect(res.estimatedTotal, 3658.73);
      expect(res.slabBreakdown.length, 2);
    });

    test('27. Irrigation LT-B calculation test (100 units, 5 kW load)', () {
      final agriPlan = TariffRepository.irrigationTariff;
      final input = BillCalculationInput(
        units: 100,
        sanctionedLoadKw: 5.0,
        tariffPlan: agriPlan,
      );
      final res = calculator.calculate(input);

      // Energy: 100 * 6.04 = 604.00
      // Demand: 5 * 42 = 210.00
      // Meter rent: 40.00
      // Subtotal: 854.00
      // VAT (5%): 42.70
      // Total: 896.70
      expect(res.energyCharge, 604.00);
      expect(res.demandCharge, 210.00);
      expect(res.meterRent, 40.00);
      expect(res.subtotalBeforeVat, 854.00);
      expect(res.vat, 42.70);
      expect(res.estimatedTotal, 896.70);
    });

    test('28. Irrigation LT-B heavy usage test (1000 units, 10 kW load)', () {
      final agriPlan = TariffRepository.irrigationTariff;
      final input = BillCalculationInput(
        units: 1000,
        sanctionedLoadKw: 10.0,
        tariffPlan: agriPlan,
      );
      final res = calculator.calculate(input);

      // Energy: 1000 * 6.04 = 6040.00
      // Demand: 10 * 42 = 420.00
      // Meter rent: 40.00
      // Subtotal: 6500.00
      // VAT (5%): 325.00
      // Total: 6825.00
      expect(res.energyCharge, 6040.00);
      expect(res.demandCharge, 420.00);
      expect(res.vat, 325.00);
      expect(res.estimatedTotal, 6825.00);
    });
  });
}
