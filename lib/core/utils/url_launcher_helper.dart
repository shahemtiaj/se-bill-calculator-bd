import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlLauncherHelper {
  UrlLauncherHelper._();

  static const String bercHomeUrl = 'https://berc.org.bd/';
  static const String bercNoticesUrl = 'https://berc.org.bd/pages/notices';
  static const String bercRetailNoticeUrl =
      'https://berc.org.bd/pages/notices/%E0%A6%AC%E0%A6%BF%E0%A6%A6%E0%A7%8D%E0%A6%AF%E0%A7%81%E0%A6%A4%E0%A7%87%E0%A6%B0-%E0%A6%96%E0%A7%81%E0%A6%9A%E0%A6%B0%E0%A6%BE-%E0%A6%AE%E0%A7%82%E0%A6%B2%E0%A7%8D%E0%A6%AF%E0%A6%B9%E0%A6%BE%E0%A6%B0-%E0%A6%B8%E0%A6%82%E0%A6%B6%E0%A7%8B%E0%A6%A7%E0%A6%A8-%E0%A6%AC%E0%A6%BF%E0%A6%9C%E0%A7%8D%E0%A6%9E%E0%A6%AA%E0%A7%8D%E0%A6%A4%E0%A6%BF-y9pupl-6a21604d265639b451fd0775';

  static Future<bool> openUrl(BuildContext context, String urlString) async {
    try {
      final uri = Uri.parse(urlString);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Couldn\'t open $urlString'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return launched;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Couldn\'t open $urlString'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return false;
    }
  }

  static const String privacyPolicyUrl = 'https://shahemtiaj.github.io/se-bill-calculator-bd/privacy-policy/';
  static const String sourceCodeUrl = 'https://github.com/shahemtiaj/se-bill-calculator-bd';
  static const String developerWebsiteUrl = 'https://shahemtiaj.com/';
  static const String playStoreUrl = 'https://play.google.com/store/apps/details?id=com.se.billcalculatorbd';
  static const String supportEmail = 'shahemtiajahmed@gmail.com';

  static Future<bool> openPrivacyPolicy(BuildContext context) => openUrl(context, privacyPolicyUrl);
  static Future<bool> openSourceCode(BuildContext context) => openUrl(context, sourceCodeUrl);
  static Future<bool> openDeveloperWebsite(BuildContext context) => openUrl(context, developerWebsiteUrl);
  static Future<bool> openPlayStore(BuildContext context) => openUrl(context, playStoreUrl);

  /// Opens the mail app with the support address and a subject line filled in.
  static Future<bool> emailSupport(BuildContext context, {String subject = 'SE Bill Calculator BD'}) {
    final uri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: 'subject=${Uri.encodeComponent(subject)}',
    );
    return openUrl(context, uri.toString());
  }

  static const String powerDivisionUrl =
      'https://powerdivision.gov.bd/pages/static-pages/694032a035ce18e1c055f992';

  static Future<bool> openPowerDivision(BuildContext context) {
    return openUrl(context, powerDivisionUrl);
  }

  static Future<bool> openBercNotices(BuildContext context) {
    return openUrl(context, bercNoticesUrl);
  }

  static Future<bool> openBercRetailNotice(BuildContext context) {
    return openUrl(context, bercRetailNoticeUrl);
  }

  static Future<bool> openBercHome(BuildContext context) {
    return openUrl(context, bercHomeUrl);
  }
}
