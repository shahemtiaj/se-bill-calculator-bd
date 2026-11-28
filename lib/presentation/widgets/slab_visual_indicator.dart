import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_locale.dart';

class SlabVisualIndicator extends StatelessWidget {
  final double units;

  const SlabVisualIndicator({
    super.key,
    required this.units,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final thresholds = [
      {'label': '৫০', 'labelEn': '50', 'value': 50.0, 'color': AppColors.tierLifeline},
      {'label': '৭৫', 'labelEn': '75', 'value': 75.0, 'color': AppColors.tierFirst},
      {'label': '২০০', 'labelEn': '200', 'value': 200.0, 'color': AppColors.tierSecond},
      {'label': '৩০০', 'labelEn': '300', 'value': 300.0, 'color': AppColors.tierThird},
      {'label': '৪০০', 'labelEn': '400', 'value': 400.0, 'color': AppColors.tierFourth},
      {'label': '৬০০', 'labelEn': '600', 'value': 600.0, 'color': AppColors.tierFifth},
    ];

    // Determine current active tier color and title
    Color activeColor;
    String tierTitleBn;
    String tierTitleEn;

    if (units <= 50) {
      activeColor = AppColors.tierLifeline;
      tierTitleBn = 'লাইফলাইন স্ল্যাব (০–৫০)';
      tierTitleEn = 'Lifeline Slab (0–50)';
    } else if (units <= 75) {
      activeColor = AppColors.tierFirst;
      tierTitleBn = '১ম স্ল্যাব (০–৭৫)';
      tierTitleEn = '1st Slab (0–75)';
    } else if (units <= 200) {
      activeColor = AppColors.tierSecond;
      tierTitleBn = '২য় স্ল্যাব (৭৬–২০০)';
      tierTitleEn = '2nd Slab (76–200)';
    } else if (units <= 300) {
      activeColor = AppColors.tierThird;
      tierTitleBn = '৩য় স্ল্যাব (২০১–৩০০)';
      tierTitleEn = '3rd Slab (201–300)';
    } else if (units <= 400) {
      activeColor = AppColors.tierFourth;
      tierTitleBn = '৪র্থ স্ল্যাব (৩০১–৪০০)';
      tierTitleEn = '4th Slab (301–400)';
    } else if (units <= 600) {
      activeColor = AppColors.tierFifth;
      tierTitleBn = '৫ম স্ল্যাব (৪০১–৬০০)';
      tierTitleEn = '5th Slab (401–600)';
    } else {
      activeColor = AppColors.tierSixth;
      tierTitleBn = 'সর্বোচ্চ স্ল্যাব (৬০১+)';
      tierTitleEn = 'Top Slab (601+)';
    }

    // Clamp progress up to 600 units
    final progress = (units / 600.0).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: activeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    locale.isBangla ? tierTitleBn : tierTitleEn,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: activeColor,
                    ),
                  ),
                ],
              ),
              Text(
                locale.formatUnits(units),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Custom progress bar with ticks
          Stack(
            children: [
              Container(
                height: 8,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: thresholds.map((t) {
              final isPassed = units >= (t['value'] as double);
              return Text(
                locale.isBangla ? (t['label'] as String) : (t['labelEn'] as String),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isPassed ? FontWeight.w700 : FontWeight.w500,
                  color: isPassed
                      ? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)
                      : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
