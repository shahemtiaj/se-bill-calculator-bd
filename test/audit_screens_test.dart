// Full visual audit: every screen, both languages, light + dark, normal and
// large text. Any overflow or exception fails the test. PNGs go to
// build/audit/<config>/ for checking by eye.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:se_bill_calculator_bd/core/localization/translations.dart';
import 'package:se_bill_calculator_bd/data/models/bill_calculation.dart';
import 'package:se_bill_calculator_bd/data/models/bill_history_item.dart';
import 'package:se_bill_calculator_bd/data/repositories/tariff_repository.dart';
import 'package:se_bill_calculator_bd/domain/calculators/electricity_bill_calculator.dart';
import 'package:se_bill_calculator_bd/main.dart';
import 'package:se_bill_calculator_bd/presentation/screens/about_screen.dart';
import 'package:se_bill_calculator_bd/presentation/screens/appliance_screen.dart';
import 'package:se_bill_calculator_bd/presentation/screens/disclaimer_screen.dart';
import 'package:se_bill_calculator_bd/presentation/screens/prepaid_recharge_screen.dart';
import 'package:se_bill_calculator_bd/presentation/screens/result_screen.dart';
import 'package:se_bill_calculator_bd/presentation/screens/tariff_details_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _shotKey = ValueKey('shot');

Future<void> _loadFonts() async {
  final dir = Directory('assets/fonts');
  final families = <String, FontLoader>{};
  for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.ttf'))) {
    final name = f.uri.pathSegments.last.split('-').first;
    final family = name == 'HindSiliguri' ? 'HindSiliguri' : name;
    families.putIfAbsent(family, () => FontLoader(family)).addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
  }
  for (final l in families.values) {
    await l.load();
  }
  final root = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/development/flutter';
  final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
    await loader.load();
  }
}

String _item(DateTime date, double units, double total) => jsonEncode(BillHistoryItem(
      id: '${date.millisecondsSinceEpoch}_1',
      date: date,
      monthLabel: '',
      units: units,
      sanctionedLoadKw: 2,
      meterPhase: MeterPhase.singlePhase,
      billingType: BillingType.postpaid,
      energyCharge: 0,
      demandCharge: 84,
      meterRent: 40,
      vat: 0,
      estimatedTotal: total,
      effectiveRate: total / units,
      isLifelineApplied: false,
      categoryName: 'Residential LT-A (Effective June 2026)',
      categoryNameBn: 'আবাসিক এলটি-এ (বাসা ও ফ্ল্যাট)',
      distributorName: 'DESCO',
    ).toJson());

class _Config {
  const _Config(this.name, this.lang, this.theme, this.scale);
  final String name;
  final AppLanguage lang;
  final ThemeMode theme;
  final double scale;
}

const _configs = [
  _Config('bn_light', AppLanguage.bangla, ThemeMode.light, 1.0),
  _Config('en_light', AppLanguage.english, ThemeMode.light, 1.0),
  _Config('bn_dark', AppLanguage.bangla, ThemeMode.dark, 1.0),
  _Config('en_dark', AppLanguage.english, ThemeMode.dark, 1.0),
  _Config('bn_large', AppLanguage.bangla, ThemeMode.light, 1.35),
  _Config('en_large', AppLanguage.english, ThemeMode.light, 1.35),
];

void main() {
  setUpAll(_loadFonts);

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'se_bill_calculator_history_v1': [
        _item(DateTime(2026, 11, 20), 200, 1660.05),
        _item(DateTime(2026, 10, 18), 160, 1303.00),
        _item(DateTime(2026, 9, 17), 120, 946.00),
      ],
    });
  });

  for (final c in _configs) {
    testWidgets('audit ${c.name}', (tester) async {
      final out = Directory('build/audit/${c.name}')..createSync(recursive: true);
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = c.scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(RepaintBoundary(
        key: _shotKey,
        child: SEBillCalculatorApp(initialThemeMode: c.theme, initialLanguage: c.lang),
      ));
      await tester.pumpAndSettle();

      var n = 0;
      final problems = <String>[];
      Future<void> shot(String name) async {
        await tester.pumpAndSettle();
        final e = tester.takeException();
        if (e != null) {
          // ignore: avoid_print
          print('!!! ${c.name} $name: ${e.toString().split('\n').first}');
          problems.add('$name: $e');
        }
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('${out.path}/${(n++).toString().padLeft(2, '0')}_$name.png').writeAsBytesSync(data!.buffer.asUint8List());
        });
      }

      // Scroll the topmost scrollable down in steps, capturing each step.
      Future<void> scrollShots(String name, {int steps = 4}) async {
        await shot('${name}_0');
        for (var i = 1; i <= steps; i++) {
          final scrollables = find.byType(Scrollable);
          if (scrollables.evaluate().isEmpty) return;
          final s = scrollables.hitTestable();
          if (s.evaluate().isEmpty) return;
          await tester.drag(s.first, const Offset(0, -600), warnIfMissed: false);
          await tester.pumpAndSettle();
          await shot('${name}_$i');
        }
      }

      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      Future<void> open(Widget screen, String name, {int steps = 4}) async {
        nav.push(MaterialPageRoute<void>(builder: (_) => screen));
        await tester.pumpAndSettle();
        await scrollShots(name, steps: steps);
        nav.pop();
        await tester.pumpAndSettle();
      }

      // Tabs
      await scrollShots('calc', steps: 3);
      final tabs = find.byType(NavigationDestination);
      for (var t = 1; t < 4; t++) {
        await tester.tap(tabs.at(t));
        await tester.pumpAndSettle();
        await scrollShots('tab$t', steps: 3);
      }
      await tester.tap(tabs.at(0));
      await tester.pumpAndSettle();

      // Results: residential 195 units BREB-like, and commercial TOU.
      final calc = ElectricityBillCalculator.instance;
      final input = BillCalculationInput(
        units: 195,
        sanctionedLoadKw: 2,
        meterPhase: MeterPhase.singlePhase,
        billingType: BillingType.postpaid,
        tariffPlan: TariffRepository.defaultResidentialTariff,
      );
      await open(ResultScreen(input: input, result: calc.calculate(input)), 'result', steps: 6);
      final big = BillCalculationInput(
        units: 750,
        sanctionedLoadKw: 5,
        meterPhase: MeterPhase.threePhase,
        billingType: BillingType.prepaid,
        latePaymentEnabled: true,
        arrears: 1250,
        tariffPlan: TariffRepository.defaultResidentialTariff,
      );
      await open(ResultScreen(input: big, result: calc.calculate(big)), 'result_big', steps: 6);

      await open(const PrepaidRechargeScreen(), 'prepaid');
      await open(const ApplianceScreen(), 'appliance', steps: 5);
      await open(const TariffDetailsScreen(), 'tariff', steps: 8);
      await open(const DisclaimerScreen(), 'disclaimer');
      await open(const AboutScreen(), 'about');
      expect(problems, isEmpty);
    });
  }
}
