import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_info.dart';
import '../../core/localization/app_locale.dart';
import '../../core/localization/translations.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../../data/repositories/tariff_repository.dart';
import 'about_screen.dart';
import 'disclaimer_screen.dart';
import '../widgets/app_logo.dart';
import '../widgets/ui/app_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showPrivacyPolicyDialog(BuildContext context, AppLocaleController locale, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.privacy_tip_outlined, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(locale.tr('privacy_policy')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                locale.tr('privacy_policy_summary'),
                style: const TextStyle(fontSize: 14, height: 1.45),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                locale.isBangla
                    ? '• কোনো অ্যাকাউন্ট লাগে না, বিজ্ঞাপন নেই\n• অ্যাপে ইন্টারনেটের অনুমতিই নেই\n• ইতিহাস মুছতে চাইলে ইতিহাস পাতা থেকে মুছে দিন, বা অ্যাপ আনইনস্টল করুন\n• প্রশ্ন থাকলে: ${UrlLauncherHelper.supportEmail}'
                    : '• No account, no ads, no tracking\n• The app has no internet permission at all\n• To delete your history, clear it on the History tab or uninstall the app\n• Questions: ${UrlLauncherHelper.supportEmail}',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(locale.tr('close')),
          ),
          FilledButton.tonal(
            onPressed: () {
              Navigator.pop(ctx);
              UrlLauncherHelper.openPrivacyPolicy(context);
            },
            child: Text(locale.isBangla ? 'পুরো নীতি পড়ুন' : 'Read full policy'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final theme = ThemeScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final p = AppPalette.of(context);
    final bn = locale.isBangla;
    final plan = TariffRepository.defaultResidentialTariff;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          AppLargeTitleBar(title: locale.tr('tab_settings')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            sliver: SliverList.list(
              children: [
                AppSectionLabel(locale.tr('language_setting')),
                AppSegmented<AppLanguage>(
                  segments: const [
                    AppSegment(AppLanguage.bangla, 'বাংলা'),
                    AppSegment(AppLanguage.english, 'English'),
                  ],
                  selected: locale.language,
                  onChanged: locale.setLanguage,
                ),
                const SizedBox(height: 16),
                AppSectionLabel(locale.tr('appearance')),
                AppSegmented<ThemeMode>(
                  segments: [
                    AppSegment(ThemeMode.system, locale.tr('theme_system'), icon: Icons.brightness_auto_rounded),
                    AppSegment(ThemeMode.light, locale.tr('theme_light'), icon: Icons.light_mode_rounded),
                    AppSegment(ThemeMode.dark, locale.tr('theme_dark'), icon: Icons.dark_mode_rounded),
                  ],
                  selected: theme.themeMode,
                  onChanged: theme.setThemeMode,
                ),
                const SizedBox(height: 16),

                AppSectionLabel(locale.tr('tariff_title')),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              bn ? 'এখন যে রেট চলছে' : 'Rates in use',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.muted),
                            ),
                          ),
                          AppPill(
                            label: bn ? 'জুন ২০২৬ থেকে' : 'From June 2026',
                            background: p.goodBg,
                            foreground: p.goodInk,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        bn ? plan.nameBn : plan.name,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        bn ? plan.sourceLabelBn : plan.sourceLabel,
                        style: TextStyle(fontSize: 12, height: 1.4, color: p.muted),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => UrlLauncherHelper.openBercNotices(context),
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: Text(bn ? 'বিইআরসির সরকারি বিজ্ঞপ্তি' : 'BERC official notices'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                AppSectionLabel(bn ? 'তথ্যের উৎস ও শর্ত' : 'Transparency & legal'),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      AppListRow(
                        icon: Icons.info_outline_rounded,
                        title: bn ? 'রেটের সরকারি উৎস ও দায়মুক্তি' : 'Rate sources & disclaimer',
                        subtitle: bn ? 'এটি সরকারি অ্যাপ নয় · বিইআরসির লিংক' : 'Not a government app · BERC links',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const DisclaimerScreen()),
                        ),
                      ),
                      const AppRowDivider(),
                      AppListRow(
                        icon: Icons.corporate_fare_rounded,
                        title: bn ? 'অ্যাপ সম্পর্কে' : 'About',
                        subtitle: bn ? 'সংস্করণ, যোগাযোগ ও সোর্স কোড' : 'Version, contact and source code',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AboutScreen()),
                        ),
                      ),
                      const AppRowDivider(),
                      AppListRow(
                        icon: Icons.security_rounded,
                        title: locale.tr('privacy_policy_title'),
                        subtitle: bn ? 'কোনো তথ্য নেওয়া হয় না, ইন্টারনেট লাগে না' : 'Nothing collected · works offline',
                        onTap: () => _showPrivacyPolicyDialog(context, locale, isDark),
                      ),
                      const AppRowDivider(),
                      AppListRow(
                        icon: Icons.description_outlined,
                        title: bn ? 'ওপেন সোর্স লাইসেন্স' : 'Open-source licences',
                        onTap: () => showLicensePage(
                          context: context,
                          applicationName: locale.tr('app_name'),
                          applicationVersion: AppInfo.version,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                AppCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const AppLogo(size: 48, borderRadius: 12),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  locale.tr('app_name'),
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink),
                                ),
                                Text(
                                  bn
                                      ? 'সংস্করণ ${locale.formatDigits(AppInfo.version)}'
                                      : 'Version ${AppInfo.version}',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.accentInk),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        bn
                            ? 'কোনো সরকারি সংস্থা বা বিদ্যুৎ কোম্পানির সাথে এই অ্যাপের সম্পর্ক নেই।'
                            : 'Not an official app of the government or any electricity company.',
                        style: TextStyle(fontSize: 12, height: 1.4, color: p.muted),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Text(
                        locale.tr('developer_credit'),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.accentInk),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        locale.tr('copyright_text'),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: p.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
