// Tests for the v1.2.0 correctness release.
// Official source: BERC retail tariff notice, June 2026
// (ref. বিইআরসি.০১.০০০০.০১২.০৮.০০০.২৬.২৫২১), as published by DESCO.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:se_bill_calculator_bd/core/constants/app_info.dart';
import 'package:se_bill_calculator_bd/data/models/bill_calculation.dart';
import 'package:se_bill_calculator_bd/data/models/bill_history_item.dart';
import 'package:se_bill_calculator_bd/data/models/distributor_company.dart';
import 'package:se_bill_calculator_bd/data/models/tariff_plan.dart';
import 'package:se_bill_calculator_bd/data/repositories/history_repository.dart';
import 'package:se_bill_calculator_bd/data/repositories/tariff_repository.dart';
import 'package:se_bill_calculator_bd/domain/calculators/electricity_bill_calculator.dart';
import 'package:se_bill_calculator_bd/domain/calculators/prepaid_recharge_calculator.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final repo = TariffRepository.instance;
  final calc = ElectricityBillCalculator.instance;

  group('Official June 2026 LT tariff table', () {
    // category: [flat, peak, offPeak, superOffPeak, demand]
    final expected = <TariffCategory, List<double?>>{
      TariffCategory.ltB_Irrigation: [6.04, null, null, null, 42],
      TariffCategory.ltC_SmallIndustry: [12.73, 15.27, 11.45, null, 48],
      TariffCategory.ltC2_Construction: [18.09, null, null, null, 120],
      TariffCategory.ltD_Institutional: [9.05, null, null, null, 60],
      TariffCategory.ltD2_StreetLight: [11.46, null, null, null, 90],
      TariffCategory.ltD3_EV: [11.36, 14.20, 10.22, 9.09, 90],
      TariffCategory.ltE_Commercial: [15.36, 18.43, 13.82, null, 90],
      TariffCategory.ltT_Temporary: [23.81, null, null, null, 120],
    };

    expected.forEach((category, v) {
      test('$category rates and demand charge', () {
        final plan = repo.getPlanByCategory(category);
        expect(plan.category, category, reason: 'plan missing from catalog');
        expect(plan.energyRates.first.rate, v[0]);
        if (plan.timeOfUseRules != null) {
          expect(plan.timeOfUseRules!.flatRate, v[0]);
        }
        if (v[1] != null) {
          expect(plan.timeOfUseRules!.peakRate, v[1]);
          expect(plan.timeOfUseRules!.offPeakRate, v[2]);
          expect(plan.timeOfUseRules!.superOffPeakRate, v[3]);
        }
        expect(plan.demandCharge, v[4]);
        expect(plan.vatRate, 5.0);
        expect(plan.prepaidRebateRate, 0.5);
      });
    });

    test('Residential LT-A slabs, lifeline and demand charge', () {
      final plan = TariffRepository.defaultResidentialTariff;
      expect(plan.lifelineSlab!.rate, 4.63);
      expect(plan.lifelineThreshold, 50);
      expect(plan.energyRates.map((s) => s.rate).toList(), [5.26, 8.50, 9.10, 9.62, 15.01, 17.35]);
      expect(plan.energyRates.map((s) => s.maxUnits).toList(), [75.0, 200.0, 300.0, 400.0, 600.0, null]);
      expect(plan.demandCharge, 42);
    });

    test('Catalog has every LT category exactly once', () {
      final cats = repo.getAllPlans().map((p) => p.category).toList();
      expect(cats.toSet().length, cats.length);
      expect(cats.length, 9);
    });
  });

  group('Bills for the corrected categories (100 units, 5 kW, single phase)', () {
    final totals = <TariffCategory, double>{
      TariffCategory.ltC_SmallIndustry: 1630.65,
      TariffCategory.ltC2_Construction: 2571.45,
      TariffCategory.ltD_Institutional: 1307.25,
      TariffCategory.ltD2_StreetLight: 1717.80,
      TariffCategory.ltD3_EV: 1707.30,
      TariffCategory.ltT_Temporary: 3172.05,
    };
    totals.forEach((category, total) {
      test('$category total', () {
        final res = calc.calculate(BillCalculationInput(
          units: 100,
          sanctionedLoadKw: 5,
          tariffPlan: repo.getPlanByCategory(category),
        ));
        expect(res.estimatedTotal, total);
        expect(res.educationalNotes, isNotEmpty);
        expect(res.educationalNotesBn, isNotEmpty);
      });
    });
  });

  group('Compatibility with data saved by v1.1.1', () {
    // Exact plan IDs and names shipped in v1.1.1. History finds a plan by name,
    // so these must never change.
    const shipped = {
      'lt_a_residential_2026_06': 'Residential LT-A (Effective June 2026)',
      'lt_e_commercial_2026_06': 'Commercial & Office LT-E',
      'lt_b_irrigation_2026_06': 'Irrigation & Agricultural Pump LT-B',
      'lt_c1_small_industry_2026_06': 'Small Industry LT-C1',
      'lt_d1_institutional_2026_06': 'Institutional LT-D1 (Mosque, School, Charitable)',
      'lt_d3_ev_charging_2026_06': 'EV Charging Station LT-D3',
      'lt_t_temporary_2026_06': 'Temporary Connection LT-T',
    };

    test('Shipped plan IDs and English names are unchanged', () {
      shipped.forEach((id, name) {
        final plan = repo.getPlanById(id);
        expect(plan, isNotNull, reason: id);
        expect(plan!.name, name);
      });
    });

    test('A v1.1.1 history record still decodes and finds its plan', () {
      const raw =
          '{"id":"1759600000000_1","date":"2026-10-05T10:00:00.000","monthLabel":"October 2026",'
          '"units":120.0,"sanctionedLoadKw":3.0,"meterPhase":"singlePhase","billingType":"prepaid",'
          '"energyCharge":700.0,"demandCharge":135.0,"meterRent":40.0,"vat":43.75,'
          '"estimatedTotal":918.75,"effectiveRate":7.66,"isLifelineApplied":false,'
          '"categoryName":"Institutional LT-D1 (Mosque, School, Charitable)",'
          '"categoryNameBn":"x","distributorName":"DESCO"}';
      final item = BillHistoryItem.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      expect(item.meterPhase, MeterPhase.singlePhase);
      expect(item.billingType, BillingType.prepaid);
      final plan = repo.getAllPlans().firstWhere((p) => p.name == item.categoryName);
      expect(plan.category, TariffCategory.ltD_Institutional);
      expect(plan.energyRates.first.rate, 9.05);
    });

    test('History key is unchanged and old records load; comparison uses months', () async {
      String rec(String date, double total, double units) => jsonEncode({
            'id': date,
            'date': date,
            'monthLabel': 'x',
            'units': units,
            'sanctionedLoadKw': 2.0,
            'meterPhase': 'singlePhase',
            'billingType': 'postpaid',
            'energyCharge': 0.0,
            'demandCharge': 0.0,
            'meterRent': 0.0,
            'vat': 0.0,
            'estimatedTotal': total,
            'effectiveRate': 0.0,
            'isLifelineApplied': false,
          });
      SharedPreferences.setMockInitialValues({
        'se_bill_calculator_history_v1': [
          rec('2026-11-20T10:00:00.000', 1250.0, 160), // latest
          rec('2026-11-02T10:00:00.000', 999.0, 120), // same month: must be skipped
          rec('2026-10-15T10:00:00.000', 1000.0, 130), // previous month
        ],
      });
      final history = await HistoryRepository.getInstance();
      expect(history.getAllItems().length, 3);
      final comp = history.getMonthlyComparison();
      expect(comp.hasComparison, true);
      expect(comp.previousMonth!.estimatedTotal, 1000.0);
      expect(comp.billDifference, 250.0);
      expect(comp.percentageChange, 25.0); // v1.1.1 showed 2.5
    });
  });

  group('Prepaid recharge unit estimate', () {
    final plan = TariffRepository.defaultResidentialTariff;
    double est(double v) =>
        ElectricityBillCalculator.roundMoney(PrepaidRechargeCalculator.estimateUnitsForBalance(v, plan));

    test('Lifeline range', () {
      expect(est(100), 21.6); // 100 / 4.63
      expect(est(231.5), 50.0);
    });
    test('Between lifeline limit and 51st unit stays at 50 units', () {
      expect(est(240), 50.0);
    });
    test('Slab walk', () {
      expect(est(268.26), 51.0);
      expect(est(394.5), 75.0);
      expect(est(1457.0), 200.0);
    });
  });

  group('Hotlines and version', () {
    test('Distributor hotlines', () {
      final byId = {for (final d in DistributorCompany.distributors) d.id: d.hotline};
      expect(byId, {
        'desco': '16120',
        'dpdc': '16116',
        'breb': '16899',
        'bpdb': '16200',
        'nesco': '16603',
        'wzpdcl': '16117',
      });
      expect(DistributorCompany.sharedHotline, '16999');
    });

    test('AppInfo.version matches pubspec.yaml', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final match = RegExp(r'^version:\s*([0-9.]+)\+', multiLine: true).firstMatch(pubspec);
      expect(match, isNotNull);
      expect(AppInfo.version, match!.group(1));
    });
  });
}
