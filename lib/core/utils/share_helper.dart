import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/bill_calculation.dart';
import '../localization/app_locale.dart';

class ShareHelper {
  ShareHelper._();

  static String generateSummaryText({
    required BillCalculationResult result,
    required AppLocaleController locale,
  }) {
    final buffer = StringBuffer();
    final isBn = locale.isBangla;

    buffer.writeln(isBn ? '⚡ SE Bill Calculator BD' : '⚡ SE Bill Calculator BD');
    buffer.writeln(isBn ? '-----------------------------' : '-----------------------------');
    buffer.writeln('${isBn ? "ব্যবহার" : "Usage"}: ${locale.formatUnits(result.units)}');
    buffer.writeln('${isBn ? "অনুমোদিত লোড" : "Sanctioned Load"}: ${locale.formatLoad(result.sanctionedLoadKw)}');
    buffer.writeln('${isBn ? "মিটার" : "Billing"}: ${result.billingType == BillingType.prepaid ? (isBn ? "প্রিপেইড" : "Prepaid") : (isBn ? "পোস্টপেইড" : "Postpaid")}');
    buffer.writeln('');
    buffer.writeln('${isBn ? "এনার্জি চার্জ" : "Energy Charge"}: ${locale.formatCurrency(result.energyCharge)}');
    buffer.writeln('${isBn ? "ডিমান্ড চার্জ" : "Demand Charge"}: ${locale.formatCurrency(result.demandCharge)}');
    buffer.writeln('${isBn ? "মিটার ভাড়া" : "Meter Rent"}: ${locale.formatCurrency(result.meterRent)}');
    final vatPct = locale.formatDigits(result.vatRate % 1 == 0 ? result.vatRate.toStringAsFixed(0) : result.vatRate.toStringAsFixed(1));
    buffer.writeln('${isBn ? "ভ্যাট ($vatPct%)" : "VAT ($vatPct%)"}: ${locale.formatCurrency(result.vat)}');

    if (result.prepaidRebate > 0) {
      buffer.writeln('${isBn ? "প্রিপেইড ছাড়" : "Prepaid Rebate"}: -${locale.formatCurrency(result.prepaidRebate)}');
    }
    if (result.oneTimePaymentRebate > 0) {
      buffer.writeln('${isBn ? "এককালীন ছাড়" : "One-time Rebate"}: -${locale.formatCurrency(result.oneTimePaymentRebate)}');
    }
    if (result.latePaymentSurcharge > 0) {
      buffer.writeln('${isBn ? "দেরির মাশুল" : "Late Surcharge"}: +${locale.formatCurrency(result.latePaymentSurcharge)}');
    }
    if (result.arrears > 0) {
      buffer.writeln('${isBn ? "আগের বকেয়া" : "Arrears"}: +${locale.formatCurrency(result.arrears)}');
    }

    buffer.writeln(isBn ? '-----------------------------' : '-----------------------------');
    buffer.writeln('${isBn ? "আনুমানিক মোট বিল" : "Estimated Total"}: ${locale.formatCurrency(result.estimatedTotal)}');
    buffer.writeln('${isBn ? "সব চার্জসহ প্রতি ইউনিট" : "Effective Unit Rate"}: ${locale.formatCurrency(result.effectiveRatePerUnit)}/${isBn ? "ইউনিট" : "unit"}');
    buffer.writeln('');
    buffer.writeln(isBn
        ? '⚠️ এটি একটি আনুমানিক হিসাব — অফিসিয়াল বিল নয়।'
        : '⚠️ This is an estimated calculation — not an official bill.');
    buffer.writeln('https://play.google.com/store/apps/details?id=com.se.billcalculatorbd');

    return buffer.toString();
  }

  static Future<void> copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }

  static Future<void> shareText(String text) async {
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: 'SE Bill Calculator BD - Estimated Bill Summary',
      ),
    );
  }
}
