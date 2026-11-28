import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_info.dart';
import '../../core/localization/app_locale.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../widgets/app_logo.dart';
import 'disclaimer_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isBangla ? 'অ্যাপ সম্পর্কে' : 'About App'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          // App Logo & Header
          Center(
            child: Column(
              children: [
                const AppLogo(size: 72, borderRadius: 18),
                const SizedBox(height: 14),
                const Text(
                  'SE Bill Calculator BD',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Version ${AppInfo.version}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  locale.isBangla
                      ? 'বাংলাদেশের বিদ্যুৎ বিল হিসাবের একটি স্বাধীন অ্যাপ।'
                      : 'An independent electricity bill estimation tool for Bangladesh.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Independence Statement Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.shield_outlined, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      locale.isBangla ? 'এটি সরকারি অ্যাপ নয়' : 'Independence Disclosure',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  locale.isBangla
                      ? 'কোনো সরকারি সংস্থা, বিইআরসি বা বিদ্যুৎ কোম্পানির (ডেসকো, ডিপিডিসি, বিপিডিবি, পল্লী বিদ্যুৎ ইত্যাদি) সাথে এই অ্যাপের কোনো সম্পর্ক নেই, তাদের অনুমোদিতও নয়।'
                      : 'Not affiliated with or endorsed by any government entity, BERC, or electricity distribution company (DESCO, DPDC, BPDB, BREB, NESCO, WZPDCL).',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Government Tariff Information Source Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.account_balance_outlined, color: AppColors.secondary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      locale.isBangla ? 'রেট কোথা থেকে নেওয়া:' : 'Tariff Information Sources:',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  locale.isBangla
                      ? '• বিদ্যুৎ বিভাগ\n• বাংলাদেশ এনার্জি রেগুলেটরি কমিশন (বিইআরসি)'
                      : '• Official Government Source — Power Division\n• Bangladesh Energy Regulatory Commission (BERC)',
                  style: const TextStyle(fontSize: 13, height: 1.5, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () => UrlLauncherHelper.openPowerDivision(context),
                        icon: const Icon(Icons.open_in_new_rounded, size: 15),
                        label: Text(locale.isBangla ? 'বিদ্যুৎ বিভাগ' : 'Power Division'),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => UrlLauncherHelper.openBercNotices(context),
                        icon: const Icon(Icons.list_alt_rounded, size: 15),
                        label: Text(locale.isBangla ? 'বিইআরসি পোর্টাল' : 'BERC Portal'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Navigation to Full Disclaimer
          ListTile(
            tileColor: isDark ? AppColors.darkSurface : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            leading: const Icon(Icons.info_outline_rounded, color: AppColors.warning),
            title: Text(
              locale.isBangla ? 'পুরো দায়মুক্তি ও শর্ত পড়ুন' : 'Full Disclaimer & Details',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DisclaimerScreen()),
              );
            },
          ),
          const SizedBox(height: 32),

          // Developer Credit
          Center(
            child: Column(
              children: [
                Text(
                  locale.tr('developer_credit'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  locale.tr('copyright_text'),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
