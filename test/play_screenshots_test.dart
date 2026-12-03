// Builds the Google Play phone screenshots (1080 × 1920) in Bangla and
// English straight from the real app, with the bundled fonts.
//
//   flutter test test/play_screenshots_test.dart
//
// Raw app captures go to build/play_raw/<lang>/, finished store images to
// build/play_screens/<lang>/. Copy those into store_assets/ when happy.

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
import 'package:se_bill_calculator_bd/presentation/screens/prepaid_recharge_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _shotKey = ValueKey('shot');
const _navy = Color(0xFF0B1F4D);
const _soft = Color(0xFF9DB9F6);
const _muted = Color(0xFFC7D4F2);

/// One store image: headline (two lines, the second in light blue), a short
/// line under it, and which raw capture sits in the phone.
class _Slide {
  const _Slide(this.file, this.raw, this.line1, this.line2, this.sub);
  final String file;
  final String raw;
  final String line1;
  final String line2;
  final String sub;
}

const _slides = {
  'bn': [
    _Slide('01-bill-estimate', 's1_home', 'এ মাসে বিল কত আসবে?', 'ইউনিট লিখলেই জানবেন', 'মিটারে যত ইউনিট উঠেছে লিখুন, পুরো বিল সঙ্গে সঙ্গে।\nবিইআরসির জুন ২০২৬ রেটে হিসাব।'),
    _Slide('02-breakdown', 's2_result_top', 'টাকাটা যাচ্ছে', 'কোথায় কোথায়?', 'এনার্জি চার্জ, ডিমান্ড চার্জ, মিটার ভাড়া, ভ্যাট।\nসব আলাদা করে দেখুন।'),
    _Slide('03-slabs', 's3_result_slabs', 'বেশি ইউনিটে', 'রেট বাড়ে কেন?', 'কোন ধাপে কত ইউনিট, কোন রেটে,\nএক নজরেই বুঝে যাবেন।'),
    _Slide('04-history', 's4_history', 'গত মাসের চেয়ে', 'বাড়ল, না কমল?', 'প্রতি মাসের হিসাব রেখে দিন,\nপাশাপাশি মিলিয়ে দেখুন।'),
    _Slide('05-prepaid', 's5_prepaid', '১০০০ টাকা রিচার্জে', 'মিটারে কত ঢুকবে?', 'মিটার ভাড়া, ডিমান্ড চার্জ আর ভ্যাট কেটে\nআসলে কত থাকে, দেখে নিন।'),
    _Slide('06-language-theme', 's6_settings_dark', 'বাংলায় চলে,', 'ইন্টারনেট লাগে না', 'চাইলে ইংরেজি, চাইলে ডার্ক মোড।\nকোনো অ্যাকাউন্ট নেই, বিজ্ঞাপন নেই।'),
  ],
  'en': [
    _Slide('01-bill-estimate', 's1_home', "What will this month's", 'bill be?', 'Type the units on your meter and see the full bill.\nWorked out with the June 2026 BERC rates.'),
    _Slide('02-breakdown', 's2_result_top', 'Where does', 'the money go?', 'Energy charge, demand charge, meter rent and VAT,\neach on its own line.'),
    _Slide('03-slabs', 's3_result_slabs', 'Why does the rate', 'go up?', 'See every slab: how many units\nand what each one costs.'),
    _Slide('04-history', 's4_history', 'Up or down from', 'last month?', 'Save each bill and compare\nmonth by month.'),
    _Slide('05-prepaid', 's5_prepaid', 'Recharge ৳1,000.', 'How much is left?', "What's left after meter rent,\ndemand charge and VAT."),
    _Slide('06-language-theme', 's6_settings_dark', 'Bangla or English.', 'No internet needed.', 'Dark mode too.\nNo account, no ads.'),
  ],
};

Future<void> _loadFonts() async {
  final families = <String, FontLoader>{};
  for (final f in Directory('assets/fonts').listSync().whereType<File>().where((f) => f.path.endsWith('.ttf'))) {
    final family = f.uri.pathSegments.last.split('-').first;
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
      meterRent: 10,
      vat: 0,
      estimatedTotal: total,
      effectiveRate: total / units,
      isLifelineApplied: false,
      categoryName: 'Residential LT-A (Effective June 2026)',
      categoryNameBn: 'আবাসিক এলটি-এ (বাসা ও ফ্ল্যাট)',
      distributorName: 'BREB / Palli Bidyut',
    ).toJson());

Future<Uint8List> _capture(WidgetTester tester, {double pixelRatio = 3}) async {
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  late Uint8List bytes;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = data!.buffer.asUint8List();
  });
  return bytes;
}

Future<void> _save(String path, Uint8List bytes) async {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}

Future<void> _pumpApp(WidgetTester tester, AppLanguage lang, ThemeMode theme) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  // A fresh key per theme so the app starts over with the new initial theme.
  await tester.pumpWidget(RepaintBoundary(
    key: _shotKey,
    child: SEBillCalculatorApp(key: ValueKey(theme), initialThemeMode: theme, initialLanguage: lang),
  ));
  await tester.pumpAndSettle();
}

Future<void> _captureRaw(WidgetTester tester, String lang) async {
  final bn = lang == 'bn';
  final language = bn ? AppLanguage.bangla : AppLanguage.english;
  final dir = 'build/play_raw/$lang';

  await _pumpApp(tester, language, ThemeMode.light);
  await _save('$dir/s1_home.png', await _capture(tester));

  final cta = find.text(bn ? 'বিস্তারিত হিসাব দেখুন' : 'See full breakdown');
  await tester.scrollUntilVisible(
    cta,
    200,
    scrollable: find.descendant(of: find.byType(CalculatorScreen), matching: find.byType(Scrollable)).first,
  );
  await tester.ensureVisible(cta);
  await tester.pumpAndSettle();
  await tester.tap(cta);
  await tester.pumpAndSettle();
  await _save('$dir/s2_result_top.png', await _capture(tester));
  await tester.drag(find.byType(ListView), const Offset(0, -520));
  await _save('$dir/s3_result_slabs.png', await _capture(tester));
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();

  final tabs = find.byType(NavigationDestination);
  await tester.tap(tabs.at(1));
  await _save('$dir/s4_history.png', await _capture(tester));

  final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
  nav.push(MaterialPageRoute<void>(builder: (_) => const PrepaidRechargeScreen()));
  await tester.pumpAndSettle();
  await tester.dragFrom(const Offset(195, 600), const Offset(0, -590));
  await _save('$dir/s5_prepaid.png', await _capture(tester));
  nav.pop();
  await tester.pumpAndSettle();

  await _pumpApp(tester, language, ThemeMode.dark);
  await tester.tap(find.byType(NavigationDestination).at(3));
  await _save('$dir/s6_settings_dark.png', await _capture(tester));
}

class _StoreImage extends StatelessWidget {
  const _StoreImage({required this.slide, required this.screen, required this.bn});
  final _Slide slide;
  final Uint8List screen;
  final bool bn;

  @override
  Widget build(BuildContext context) {
    final family = bn ? 'HindSiliguri' : 'Poppins';
    const fallback = ['HindSiliguri', 'Poppins'];
    final headline = TextStyle(
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontSize: bn ? 88 : 76,
      height: bn ? 1.2 : 1.15,
      fontWeight: FontWeight.w700,
      letterSpacing: bn ? 0 : -1.2,
      color: Colors.white,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 1080,
        height: 1920,
        child: ColoredBox(
          color: _navy,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // Soft glow behind the phone, same blue family as the app.
              Positioned(
                left: 40,
                top: 520,
                child: Container(
                  width: 1000,
                  height: 1000,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [Color(0x332563EB), Color(0x002563EB)]),
                  ),
                ),
              ),
              Positioned(
                left: 80,
                top: 96,
                width: 920,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 24, 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bolt_rounded, size: 30, color: _soft),
                          SizedBox(width: 8),
                          Text(
                            'SE Bill Calculator BD',
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 25, fontWeight: FontWeight.w600, color: _muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '${slide.line1}\n'),
                        TextSpan(text: slide.line2, style: const TextStyle(color: _soft)),
                      ]),
                      style: headline,
                    ),
                    const SizedBox(height: 22),
                    Text(
                      slide.sub,
                      style: TextStyle(
                        fontFamily: family,
                        fontFamilyFallback: fallback,
                        fontSize: bn ? 36 : 32,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
              ),
              // Phone: dark bezel, screen bleeding off the bottom edge.
              Positioned(
                left: 120,
                top: 640,
                child: Container(
                  width: 840,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF050B1A),
                    borderRadius: BorderRadius.circular(96),
                    border: Border.all(color: const Color(0xFF26324D), width: 2),
                    boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 80, offset: Offset(0, 40))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(76),
                    child: ColoredBox(
                      color: slide.raw.contains('dark') ? const Color(0xFF0B1220) : const Color(0xFFF2F4F8),
                      child: Column(
                        children: [
                          const SizedBox(
                            height: 56,
                            child: Center(
                              child: SizedBox(
                                width: 15,
                                height: 15,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(color: Color(0xFF0A0F1C), shape: BoxShape.circle),
                                ),
                              ),
                            ),
                          ),
                          Image.memory(screen, width: 796, height: 1723, fit: BoxFit.fill, filterQuality: FilterQuality.high),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  setUpAll(_loadFonts);

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'se_bill_calculator_history_v1': [
        _item(DateTime(2026, 11, 20), 230, 1856.40),
        _item(DateTime(2026, 10, 18), 185, 1448.70),
        _item(DateTime(2026, 9, 17), 140, 1056.30),
      ],
    });
  });

  for (final lang in ['bn', 'en']) {
    testWidgets('play screenshots ($lang)', (tester) async {
      addTearDown(tester.view.reset);
      await _captureRaw(tester, lang);

      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      for (final slide in _slides[lang]!) {
        final screen = File('build/play_raw/$lang/${slide.raw}.png').readAsBytesSync();
        await tester.pumpWidget(RepaintBoundary(
          key: _shotKey,
          child: _StoreImage(slide: slide, screen: screen, bn: lang == 'bn'),
        ));
        await tester.runAsync(() async {
          final codec = await ui.instantiateImageCodec(screen);
          await codec.getNextFrame();
          await precacheImage(MemoryImage(screen), tester.element(find.byType(_StoreImage)));
        });
        await tester.pump();
        await _save('build/play_screens/$lang/${slide.file}.png', await _capture(tester, pixelRatio: 1));
      }
    });
  }
}
