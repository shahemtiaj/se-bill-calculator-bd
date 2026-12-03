// Renders the main screens with the real fonts and saves PNGs to
// build/design_screens/ so the redesign can be checked by eye.
// Also works as a layout smoke test: any overflow fails the test.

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
import 'package:se_bill_calculator_bd/main.dart';
import 'package:se_bill_calculator_bd/presentation/screens/calculator_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _shotKey = ValueKey('shot');
final _outDir = Directory('build/design_screens');

Future<void> _loadFonts() async {
  final hind = FontLoader('HindSiliguri');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/HindSiliguri-$w.ttf').readAsBytesSync();
    hind.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await hind.load();

  final poppins = FontLoader('Poppins');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Poppins-$w.ttf').readAsBytesSync();
    poppins.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await poppins.load();

  final root = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/development/flutter';
  final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
    await loader.load();
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    _outDir.createSync(recursive: true);
    File('${_outDir.path}/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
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
      categoryName: 'Residential LT-A',
      categoryNameBn: 'আবাসিক এলটি-এ',
      distributorName: 'DESCO',
    ).toJson());

Future<void> _pumpApp(WidgetTester tester, {ThemeMode theme = ThemeMode.light, AppLanguage lang = AppLanguage.bangla}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(
    key: _shotKey,
    child: SEBillCalculatorApp(initialThemeMode: theme, initialLanguage: lang),
  ));
  await tester.pumpAndSettle();
}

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

  testWidgets('capture light screens (Bangla)', (tester) async {
    await _pumpApp(tester);
    await _shot(tester, '01_home_light');

    await tester.tap(find.text('আরও অপশন'));
    await _shot(tester, '02_more_options_sheet');
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();

    final cta = find.text('বিস্তারিত হিসাব দেখুন');
    await tester.scrollUntilVisible(
      cta,
      200,
      scrollable: find.descendant(of: find.byType(CalculatorScreen), matching: find.byType(Scrollable)).first,
    );
    await tester.ensureVisible(cta);
    await tester.pumpAndSettle();
    await tester.tap(cta);
    await _shot(tester, '03_result_top');
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await _shot(tester, '04_result_bottom');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ইতিহাস').last);
    await _shot(tester, '05_history');
    await tester.tap(find.text('টুলস'));
    await _shot(tester, '06_tools');
    await tester.tap(find.text('সেটিংস').last);
    await _shot(tester, '07_settings');
  });

  testWidgets('capture dark and English home', (tester) async {
    await _pumpApp(tester, theme: ThemeMode.dark);
    await _shot(tester, '08_home_dark');
    await tester.tap(find.text('বাণিজ্যিক'));
    await _shot(tester, '09_commercial_dark');
  });

  testWidgets('capture English home', (tester) async {
    await _pumpApp(tester, lang: AppLanguage.english);
    await _shot(tester, '10_home_english');
  });
}
