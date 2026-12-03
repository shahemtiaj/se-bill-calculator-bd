// High-resolution captures (1170 x 2532) used to build the Play Store
// screenshots. Saved to build/store_screens/.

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
final _outDir = Directory('build/store_screens');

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
    final image = await boundary.toImage(pixelRatio: 3);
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

  testWidgets('store captures (Bangla, light)', (tester) async {
    await _pumpApp(tester);
    await _shot(tester, 's1_home');

    final cta = find.text('বিস্তারিত হিসাব দেখুন');
    await tester.scrollUntilVisible(
      cta,
      200,
      scrollable: find.descendant(of: find.byType(CalculatorScreen), matching: find.byType(Scrollable)).first,
    );
    await tester.ensureVisible(cta);
    await tester.pumpAndSettle();
    await tester.tap(cta);
    await _shot(tester, 's2_result_top');
    await tester.drag(find.byType(ListView), const Offset(0, -560));
    await _shot(tester, 's3_result_slabs');
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await _shot(tester, 's3b_result_whatif');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ইতিহাস').last);
    await _shot(tester, 's4_history');

    await tester.tap(find.text('টুলস'));
    await _shot(tester, 's5_tools');
    await tester.tap(find.text('প্রিপেইড রিচার্জ হিসাব'));
    await tester.pumpAndSettle();
    final chip = find.text('৳১,০০০');
    if (chip.evaluate().isNotEmpty) {
      await tester.tap(chip.first);
    }
    await _shot(tester, 's6_prepaid_top');
    await tester.dragFrom(const Offset(195, 600), const Offset(0, -420));
    await _shot(tester, 's6_prepaid_result');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('বিদ্যুতের রেট তালিকা'));
    await _shot(tester, 's7_tariff');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('সেটিংস').last);
    await _shot(tester, 's8_settings');
  });

  testWidgets('store captures (dark)', (tester) async {
    await _pumpApp(tester, theme: ThemeMode.dark);
    await _shot(tester, 's9_home_dark');
  });

  testWidgets('store captures (English)', (tester) async {
    await _pumpApp(tester, lang: AppLanguage.english);
    await _shot(tester, 's10_home_english');
  });
}
