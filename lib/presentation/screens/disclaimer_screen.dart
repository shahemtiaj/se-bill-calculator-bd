import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_locale.dart';
import '../../core/utils/url_launcher_helper.dart';

class DisclaimerScreen extends StatelessWidget {
  const DisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isBangla ? 'দায়মুক্তি ও তথ্যের উৎস' : 'Disclaimer & Source'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        children: [
          // 1. Prominent Independence Notice Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? const Color(0xFFEF4444).withAlpha(100) : const Color(0xFFFECACA),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withAlpha(30),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.info_outline_rounded, color: Color(0xFFDC2626), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        locale.isBangla ? 'এটি সরকারি অ্যাপ নয়' : 'Independent App Notice',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  locale.isBangla
                      ? 'SE Bill Calculator BD স্বাধীনভাবে বানানো একটি অ্যাপ, শুধু আনুমানিক বিল দেখায়। এটি বাংলাদেশ সরকার, বিইআরসি, ডেসকো, ডিপিডিসি, বিপিডিবি, পল্লী বিদ্যুৎ, নেসকো, ওজোপাডিকো বা অন্য কোনো বিদ্যুৎ কোম্পানির অফিসিয়াল বা অনুমোদিত অ্যাপ নয়।'
                      : 'SE Bill Calculator BD is an independent utility estimation app. It is not affiliated with, endorsed by, or an official application of the Government of Bangladesh, Bangladesh Energy Regulatory Commission (BERC), DESCO, DPDC, BPDB, BREB/Palli Bidyut, NESCO, WZPDCL, or any other government or electricity distribution entity.',
                  style: const TextStyle(fontSize: 14, height: 1.55, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 10),
                Text(
                  locale.isBangla
                      ? 'রেটগুলো সরকারের প্রকাশ করা তথ্য থেকে নেওয়া। তবু আপনার আসল বিল মিটার রিডিং, ডিমান্ড চার্জ, ভ্যাট, ছাড়, বকেয়া, মিটারের চার্জ আর আপনার বিদ্যুৎ কোম্পানির নিয়মের কারণে কিছুটা আলাদা হতে পারে।'
                      : 'While the tariff structure is based on publicly available regulatory publications, actual electricity bills may vary due to sanctioned load adjustments, meter rents, minimum charges, power factor surcharges, rebates, late payment fees, arrears, and individual distribution authority policies.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Official Government Source Card (Power Division & BERC)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.account_balance_rounded, color: AppColors.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            locale.isBangla ? 'ট্যারিফ তথ্যের সরকারি উৎস' : 'Government Tariff Sources',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            locale.isBangla
                                ? 'বিদ্যুৎ বিভাগ ও বাংলাদেশ এনার্জি রেগুলেটরি কমিশন'
                                : 'Power Division & BERC, Bangladesh',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  locale.isBangla
                      ? 'এই অ্যাপের রেটগুলো সরকার ও বিইআরসির প্রকাশ করা তথ্য থেকে নেওয়া। নিজে মিলিয়ে দেখতে চাইলে নিচের সরকারি লিংকগুলো খুলুন।'
                      : 'Electricity tariff information used in this app is prepared based on relevant public information published by government and regulatory authorities. To verify original information, please refer to the official sources below.',
                  style: const TextStyle(fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 14),

                // Source 1: Power Division
                Text(
                  locale.isBangla
                      ? 'বিদ্যুৎ বিভাগের ওয়েবসাইট:'
                      : 'Official Government Source — Power Division:',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => UrlLauncherHelper.openPowerDivision(context),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(
                      locale.isBangla
                          ? 'বিদ্যুৎ বিভাগের গেজেট পেজ খুলুন'
                          : 'View Power Division Page',
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const SelectableText(
                    'https://powerdivision.gov.bd/pages/static-pages/694032a035ce18e1c055f992',
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Source 2: BERC
                Text(
                  locale.isBangla
                      ? 'বাংলাদেশ এনার্জি রেগুলেটরি কমিশন (বিইআরসি) এর নোটিশ:'
                      : 'Bangladesh Energy Regulatory Commission (BERC) — Official Notices:',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => UrlLauncherHelper.openBercNotices(context),
                    icon: const Icon(Icons.link_rounded, size: 18),
                    label: Text(
                      locale.isBangla
                          ? 'বিইআরসির নোটিশগুলো খুলুন'
                          : 'Official BERC Notices Portal',
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const SelectableText(
                    'https://berc.org.bd/pages/notices',
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 3. Independent Calculation Purpose Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locale.isBangla ? 'হিসাব নিয়ে কিছু কথা' : 'Calculation Transparency',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Text(
                  locale.isBangla
                      ? '• নিজের বিদ্যুৎ খরচ সহজে বোঝার জন্যই এই অ্যাপ বানানো।\n• এখান থেকে বিল দেওয়া বা কোনো টাকা-পয়সার লেনদেন করা যায় না।\n• বিদ্যুতের রেট বদলালে অ্যাপও আপডেট করা হবে।'
                      : '• This tool is designed strictly for educational and estimation purposes to help consumers understand their electricity consumption.\n• No payments, billing transactions, banking, or financial services are conducted through this application.\n• Whenever BERC revises official tariffs, the app configuration is updated accordingly.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Developer Credit
          Center(
            child: Text(
              'Built with ❤️ by Shah Emtiaj · © 2026 Shah Emtiaj',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
