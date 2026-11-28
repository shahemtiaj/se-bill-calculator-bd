import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'translations.dart';
import '../preferences/app_preferences.dart';

class AppLocaleScope extends InheritedNotifier<AppLocaleController> {
  const AppLocaleScope({
    super.key,
    required AppLocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppLocaleController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLocaleScope>();
    assert(scope != null, 'No AppLocaleScope found in context');
    return scope!.notifier!;
  }
}

class AppLocaleController extends ChangeNotifier {
  AppLocaleController({AppLanguage initial = AppLanguage.bangla}) : _language = initial;

  AppLanguage _language;

  /// Parses the saved value; anything unknown falls back to Bangla.
  static AppLanguage parse(String? saved) => saved == 'en' ? AppLanguage.english : AppLanguage.bangla;

  AppLanguage get language => _language;
  bool get isBangla => _language == AppLanguage.bangla;

  void setLanguage(AppLanguage lang) {
    if (_language != lang) {
      _language = lang;
      notifyListeners();
      AppPreferences.saveLanguage(lang == AppLanguage.english ? 'en' : 'bn');
    }
  }

  void toggleLanguage() {
    setLanguage(_language == AppLanguage.bangla ? AppLanguage.english : AppLanguage.bangla);
  }

  String tr(String key) {
    return Translations.get(key, _language);
  }

  /// Like [tr], but replaces `{name}` placeholders with [args].
  /// Use it for strings that show tariff numbers, so rates come from TariffPlan.
  String trArgs(String key, Map<String, String> args) {
    var text = tr(key);
    args.forEach((name, value) => text = text.replaceAll('{$name}', value));
    return text;
  }

  /// Formats a per-unit rate like ৳8.50 (Bangla digits in Bangla mode).
  String formatRate(double rate) => formatCurrency(rate);

  /// Converts English numeric string to Bengali digits if current language is Bangla
  String formatDigits(String input) {
    if (!isBangla) return input;
    const englishDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const bengaliDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    String result = input;
    for (int i = 0; i < englishDigits.length; i++) {
      result = result.replaceAll(englishDigits[i], bengaliDigits[i]);
    }
    return result;
  }

  /// Parses Bengali digits to English digits for standard parsing
  static String toEnglishDigits(String input) {
    const englishDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const bengaliDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    String result = input;
    for (int i = 0; i < bengaliDigits.length; i++) {
      result = result.replaceAll(bengaliDigits[i], englishDigits[i]);
    }
    return result;
  }

  /// Formats currency with Taka symbol ৳ and standard two decimal places
  String formatCurrency(double amount, {bool includeSymbol = true, bool showDecimals = true}) {
    final formatter = NumberFormat(showDecimals ? '#,##0.00' : '#,##0');
    final formatted = formatter.format(amount);
    final localizedDigits = formatDigits(formatted);
    return includeSymbol ? '৳$localizedDigits' : localizedDigits;
  }

  /// Formats energy units (e.g. "250 ইউনিট" or "250 Units")
  String formatUnits(double units, {bool includeUnitName = true}) {
    final isInt = units % 1 == 0;
    final formatted = isInt ? units.toInt().toString() : units.toStringAsFixed(1);
    final localized = formatDigits(formatted);
    if (!includeUnitName) return localized;
    return '$localized ${tr('units')}';
  }

  /// Formats power load (e.g. "2.0 kW")
  String formatLoad(double loadKw) {
    final isInt = loadKw % 1 == 0;
    final formatted = isInt ? loadKw.toInt().toString() : loadKw.toStringAsFixed(1);
    return '${formatDigits(formatted)} ${tr('load_kw')}';
  }
}
