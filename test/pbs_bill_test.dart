// Checks the calculator against a real Palli Bidyut Samity (BREB) bill:
// Habiganj PBS, LT-A residential, postpaid, November 2026, 195 units.
// The bill shows: energy 1,414.50 · demand 84 · meter rent 10 · VAT 75 · total 1,584.

import 'package:flutter_test/flutter_test.dart';
import 'package:se_bill_calculator_bd/data/models/bill_calculation.dart';
import 'package:se_bill_calculator_bd/data/models/distributor_company.dart';
import 'package:se_bill_calculator_bd/data/repositories/tariff_repository.dart';
import 'package:se_bill_calculator_bd/domain/calculators/electricity_bill_calculator.dart';

DistributorCompany _company(String id) => DistributorCompany.distributors.firstWhere((d) => d.id == id);

BillCalculationResult _calc({
  double units = 195,
  double load = 1,
  MeterPhase phase = MeterPhase.singlePhase,
  BillingType billing = BillingType.postpaid,
  DistributorCompany? company,
}) {
  return ElectricityBillCalculator.instance.calculate(BillCalculationInput(
    units: units,
    sanctionedLoadKw: load,
    meterPhase: phase,
    billingType: billing,
    tariffPlan: TariffRepository.defaultResidentialTariff,
    distributor: company,
  ));
}

void main() {
  group('automatic meter rent', () {
    test('Palli Bidyut postpaid single-phase meter: ৳10', () {
      expect(_calc(company: _company('breb')).meterRent, 10.0);
    });

    test('Palli Bidyut prepaid single-phase meter stays ৳40', () {
      expect(_calc(company: _company('breb'), billing: BillingType.prepaid).meterRent, 40.0);
    });

    test('Palli Bidyut three-phase meter stays ৳250', () {
      expect(_calc(company: _company('breb'), phase: MeterPhase.threePhase).meterRent, 250.0);
    });

    test('city companies and no company selected stay ৳40', () {
      expect(_calc(company: _company('desco')).meterRent, 40.0);
      expect(_calc(company: _company('dpdc')).meterRent, 40.0);
      expect(_calc().meterRent, 40.0);
    });
  });

  test('matches the real Habiganj PBS bill (195 units, demand billed as 2 kW)', () {
    final r = _calc(load: 2, company: _company('breb'));
    expect(r.energyCharge, 1414.50);
    expect(r.demandCharge, 84.0);
    expect(r.meterRent, 10.0);
    expect(r.subtotalBeforeVat, 1508.50);
    // The bill rounds to whole taka: VAT 75, total 1,584.
    expect(r.estimatedTotal, closeTo(1584, 1.0));
  });
}
