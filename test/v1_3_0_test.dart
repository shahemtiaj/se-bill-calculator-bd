// Tests for the v1.3.0 redesign: nothing here may change saved data formats.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:se_bill_calculator_bd/core/localization/app_locale.dart';
import 'package:se_bill_calculator_bd/core/localization/translations.dart';
import 'package:se_bill_calculator_bd/core/preferences/app_preferences.dart';
import 'package:se_bill_calculator_bd/core/theme/app_palette.dart';
import 'package:se_bill_calculator_bd/core/theme/app_theme.dart';
import 'package:se_bill_calculator_bd/core/theme/theme_controller.dart';
import 'package:se_bill_calculator_bd/data/models/bill_calculation.dart';
import 'package:se_bill_calculator_bd/data/repositories/history_repository.dart';
import 'package:se_bill_calculator_bd/data/repositories/tariff_repository.dart';
import 'package:se_bill_calculator_bd/domain/calculators/electricity_bill_calculator.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('saved preferences', () {
    test('unknown or missing values fall back to defaults', () {
      expect(AppLocaleController.parse(null), AppLanguage.bangla);
      expect(AppLocaleController.parse('xx'), AppLanguage.bangla);
      expect(AppLocaleController.parse('en'), AppLanguage.english);
      expect(ThemeController.parse(null), ThemeMode.system);
      expect(ThemeController.parse('dark'), ThemeMode.dark);
      expect(ThemeController.parse('light'), ThemeMode.light);
      expect(ThemeController.parse('weird'), ThemeMode.system);
    });

    test('changing theme and language writes the new keys only', () async {
      ThemeController().setThemeMode(ThemeMode.dark);
      AppLocaleController().setLanguage(AppLanguage.english);
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(AppPreferences.themeModeKey), 'dark');
      expect(prefs.getString(AppPreferences.languageKey), 'en');
      expect(prefs.getKeys(), {AppPreferences.themeModeKey, AppPreferences.languageKey});
    });
  });

  test('history Undo puts the item back in the same place', () async {
    final repo = await HistoryRepository.getInstance();
    await repo.clearAll();
    final calc = ElectricityBillCalculator.instance;
    for (final units in [100.0, 200.0, 300.0]) {
      await repo.saveCalculation(calc.calculate(BillCalculationInput(
        units: units,
        sanctionedLoadKw: 2,
        meterPhase: MeterPhase.singlePhase,
        billingType: BillingType.postpaid,
        tariffPlan: TariffRepository.defaultResidentialTariff,
      )));
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    final before = repo.getAllItems();
    expect(before.map((i) => i.units), [300.0, 200.0, 100.0]);

    final middle = before[1];
    await repo.deleteItem(middle.id);
    expect(repo.getAllItems().length, 2);

    await repo.restoreItem(middle);
    final after = repo.getAllItems();
    expect(after.map((i) => i.id), before.map((i) => i.id));
    expect(after[1].toJson(), middle.toJson());
  });

  test('both themes carry the palette and bundled font', () {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      expect(theme.extension<AppPalette>(), isNotNull);
      expect(theme.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
    }
    expect(AppTheme.lightTheme.extension<AppPalette>()!.accent, const Color(0xFF2563EB));
  });
}
