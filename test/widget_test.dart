import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:se_bill_calculator_bd/core/localization/translations.dart';
import 'package:se_bill_calculator_bd/main.dart';
import 'package:se_bill_calculator_bd/presentation/screens/calculator_screen.dart';
import 'package:se_bill_calculator_bd/presentation/screens/result_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('v1.3 home, 4-tab navigation and result flow', (WidgetTester tester) async {
    await tester.pumpWidget(const SEBillCalculatorApp());
    await tester.pumpAndSettle();

    // Large title on the home tab
    expect(find.text('বিদ্যুৎ বিল'), findsWidgets);

    // Four tabs: Calculate, History, Tools, Settings
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.text('ইতিহাস'), findsWidgets);
    expect(find.text('টুলস'), findsOneWidget);
    expect(find.text('সেটিংস'), findsWidgets);

    // Category segmented control
    expect(find.text('আবাসিক'), findsOneWidget);
    expect(find.text('বাণিজ্যিক'), findsOneWidget);
    expect(find.text('সেচ'), findsOneWidget);
    expect(find.text('অন্যান্য'), findsOneWidget);

    // Live estimate is shown for the default 250 units
    expect(find.text('আনুমানিক মোট বিল'), findsOneWidget);

    await tester.tap(find.text('বাণিজ্যিক'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('সেচ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('আবাসিক'));
    await tester.pumpAndSettle();

    // CTA opens the result screen
    final cta = find.text('বিস্তারিত হিসাব দেখুন');
    await tester.scrollUntilVisible(
      cta,
      200,
      scrollable: find.descendant(of: find.byType(CalculatorScreen), matching: find.byType(Scrollable)).first,
    );
    await tester.ensureVisible(cta);
    await tester.pumpAndSettle();
    await tester.tap(cta);
    await tester.pumpAndSettle();
    expect(find.byType(ResultScreen), findsOneWidget);
    expect(find.text('বিলের ভাঙন'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ResultScreen), findsNothing);

    await tester.tap(find.text('টুলস'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('সেটিংস').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ইতিহাস').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('হিসাব').first);
    await tester.pumpAndSettle();
  });

  testWidgets('language toggle switches to English and is remembered', (WidgetTester tester) async {
    await tester.pumpWidget(const SEBillCalculatorApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Electricity bill'), findsWidgets);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_language'), 'en');
  });

  testWidgets('saved English language is restored on start', (WidgetTester tester) async {
    await tester.pumpWidget(const SEBillCalculatorApp(initialLanguage: AppLanguage.english));
    await tester.pumpAndSettle();
    expect(find.text('Electricity bill'), findsWidgets);
    expect(find.text('Tools'), findsOneWidget);
  });
}
