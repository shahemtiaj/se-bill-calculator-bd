import 'package:flutter/material.dart';
import '../../core/constants/app_info.dart';
import '../../core/localization/app_locale.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../widgets/app_logo.dart';
import '../widgets/ui/app_ui.dart';
import 'disclaimer_screen.dart';

/// About: what the app is, who made it, how to get in touch, where the rates
/// come from. Contact details here also satisfy Play's "developer contact
/// inside the app" expectation.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final p = AppPalette.of(context);
    final bn = locale.isBangla;

    return Scaffold(
      appBar: AppBar(title: Text(bn ? 'অ্যাপ সম্পর্কে' : 'About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Center(
            child: Column(
              children: [
                const AppLogo(size: 76, borderRadius: 20),
                const SizedBox(height: 14),
                Text(
                  'SE Bill Calculator BD',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.ink),
                ),
                const SizedBox(height: 6),
                AppPill(
                  label: bn ? 'সংস্করণ ${locale.formatDigits(AppInfo.version)}' : 'Version ${AppInfo.version}',
                ),
                const SizedBox(height: 12),
                Text(
                  bn
                      ? 'মাসে কত ইউনিট খরচ হলো লিখলেই বিদ্যুৎ বিলের হিসাব দেখায়, বিইআরসির রেট অনুযায়ী।'
                      : 'Type in your units and see your electricity bill, worked out with BERC rates.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.45, color: p.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          AppCard(
            color: p.warnBg,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, color: p.warnInk, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bn ? 'এটি সরকারি অ্যাপ নয়' : 'Not a government app',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.warnInk),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bn
                            ? 'সরকার, বিইআরসি বা কোনো বিদ্যুৎ কোম্পানির (ডেসকো, ডিপিডিসি, বিপিডিবি, পল্লী বিদ্যুৎ, নেসকো, ওজোপাডিকো) সাথে এই অ্যাপের কোনো সম্পর্ক নেই। আসল বিল আপনার কোম্পানিই দেবে।'
                            : 'Not made or approved by the government, BERC or any electricity company (DESCO, DPDC, BPDB, Palli Bidyut, NESCO, WZPDCL). Your company\'s bill is the final word.',
                        style: TextStyle(fontSize: 13, height: 1.5, color: p.ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          AppSectionLabel(bn ? 'যোগাযোগ' : 'Get in touch'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AppListRow(
                  icon: Icons.mail_outline_rounded,
                  title: bn ? 'ইমেইল করুন' : 'Email the developer',
                  subtitle: UrlLauncherHelper.supportEmail,
                  onTap: () => UrlLauncherHelper.emailSupport(context),
                ),
                const AppRowDivider(),
                AppListRow(
                  icon: Icons.star_outline_rounded,
                  title: bn ? 'গুগল প্লেতে রেটিং দিন' : 'Rate on Google Play',
                  subtitle: bn ? 'ভালো লাগলে দুই লাইন লিখে দিন' : 'A short review helps others find the app',
                  onTap: () => UrlLauncherHelper.openPlayStore(context),
                ),
                const AppRowDivider(),
                AppListRow(
                  icon: Icons.code_rounded,
                  title: bn ? 'সোর্স কোড' : 'Source code',
                  subtitle: bn ? 'গিটহাবে সবার জন্য খোলা' : 'Open on GitHub',
                  onTap: () => UrlLauncherHelper.openSourceCode(context),
                ),
                const AppRowDivider(),
                AppListRow(
                  icon: Icons.language_rounded,
                  title: bn ? 'নির্মাতার ওয়েবসাইট' : 'Developer website',
                  subtitle: 'shahemtiaj.com',
                  onTap: () => UrlLauncherHelper.openDeveloperWebsite(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          AppSectionLabel(bn ? 'রেট কোথা থেকে নেওয়া' : 'Where the rates come from'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AppListRow(
                  icon: Icons.account_balance_outlined,
                  title: bn ? 'বিদ্যুৎ বিভাগ' : 'Power Division',
                  subtitle: bn ? 'বাংলাদেশ সরকার' : 'Government of Bangladesh',
                  onTap: () => UrlLauncherHelper.openPowerDivision(context),
                ),
                const AppRowDivider(),
                AppListRow(
                  icon: Icons.gavel_rounded,
                  title: bn ? 'বিইআরসির বিজ্ঞপ্তি' : 'BERC notices',
                  subtitle: bn ? 'বাংলাদেশ এনার্জি রেগুলেটরি কমিশন' : 'Bangladesh Energy Regulatory Commission',
                  onTap: () => UrlLauncherHelper.openBercNotices(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AppListRow(
                  icon: Icons.privacy_tip_outlined,
                  title: bn ? 'গোপনীয়তা নীতি' : 'Privacy policy',
                  subtitle: bn ? 'কোনো তথ্য নেওয়া হয় না' : 'Nothing is collected',
                  onTap: () => UrlLauncherHelper.openPrivacyPolicy(context),
                ),
                const AppRowDivider(),
                AppListRow(
                  icon: Icons.info_outline_rounded,
                  title: bn ? 'পুরো দায়মুক্তি পড়ুন' : 'Read the full disclaimer',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const DisclaimerScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          Text(
            locale.tr('developer_credit'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.accentInk),
          ),
          const SizedBox(height: 4),
          Text(
            locale.tr('copyright_text'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: p.muted),
          ),
        ],
      ),
    );
  }
}
