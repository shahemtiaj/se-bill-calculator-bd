import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/localization/app_locale.dart';
import 'core/localization/translations.dart';
import 'core/preferences/app_preferences.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'presentation/screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bundled font licence shows up in the app's licence page.
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Hind Siliguri'], text);
  });
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL-Poppins.txt');
    yield LicenseEntryWithLineBreaks(const ['Poppins'], text);
  });

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Draw behind the status and navigation bars (Android 15+ does this anyway).
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Restore language and theme before the first frame so nothing flashes.
  final prefs = await SharedPreferences.getInstance();
  final language = AppLocaleController.parse(prefs.getString(AppPreferences.languageKey));
  final themeMode = ThemeController.parse(prefs.getString(AppPreferences.themeModeKey));

  runApp(SEBillCalculatorApp(initialLanguage: language, initialThemeMode: themeMode));
}

class SEBillCalculatorApp extends StatefulWidget {
  const SEBillCalculatorApp({
    super.key,
    this.initialLanguage = AppLanguage.bangla,
    this.initialThemeMode = ThemeMode.system,
  });

  final AppLanguage initialLanguage;
  final ThemeMode initialThemeMode;

  @override
  State<SEBillCalculatorApp> createState() => _SEBillCalculatorAppState();
}

class _SEBillCalculatorAppState extends State<SEBillCalculatorApp> {
  late final ThemeController _themeController = ThemeController(initial: widget.initialThemeMode);
  late final AppLocaleController _localeController = AppLocaleController(initial: widget.initialLanguage);

  @override
  void dispose() {
    _themeController.dispose();
    _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _themeController,
      child: AppLocaleScope(
        controller: _localeController,
        child: AnimatedBuilder(
          animation: Listenable.merge([_themeController, _localeController]),
          builder: (context, _) {
            return MaterialApp(
              title: 'SE Bill Calculator BD',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: _themeController.themeMode,
              builder: (context, child) {
                final dark = Theme.of(context).brightness == Brightness.dark;
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    systemNavigationBarColor: Colors.transparent,
                    systemNavigationBarContrastEnforced: false,
                    statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
                    statusBarBrightness: dark ? Brightness.dark : Brightness.light,
                    systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              home: const MainScreen(),
            );
          },
        ),
      ),
    );
  }
}
