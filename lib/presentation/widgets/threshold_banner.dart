import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_locale.dart';
import '../../data/repositories/tariff_repository.dart';

class ThresholdBanner extends StatelessWidget {
  final double units;

  const ThresholdBanner({
    super.key,
    required this.units,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (units <= 0) return const SizedBox.shrink();

    final Color bgColor;
    final Color borderColor;
    final Color iconColor;
    final IconData icon;
    final String message;
    final residential = TariffRepository.defaultResidentialTariff;

    if (units <= 45) {
      bgColor = isDark ? const Color(0xFF064E3B).withAlpha(80) : AppColors.successContainer;
      borderColor = isDark ? AppColors.success.withAlpha(100) : const Color(0xFFA7F3D0);
      iconColor = AppColors.success;
      icon = Icons.check_circle_outline_rounded;
      message = locale.trArgs('lifeline_under_warn', {'rate': locale.formatRate(residential.lifelineSlab?.rate ?? 0)});
    } else if (units <= 50) {
      bgColor = isDark ? const Color(0xFF78350F).withAlpha(80) : AppColors.warningContainer;
      borderColor = isDark ? AppColors.warning.withAlpha(100) : const Color(0xFFFDE68A);
      iconColor = AppColors.warning;
      icon = Icons.warning_amber_rounded;
      message = locale.tr('lifeline_near_warn');
    } else {
      bgColor = isDark ? const Color(0xFF1E3A8A).withAlpha(60) : AppColors.infoContainer;
      borderColor = isDark ? AppColors.info.withAlpha(80) : const Color(0xFFBFDBFE);
      iconColor = AppColors.info;
      icon = Icons.info_outline_rounded;
      message = locale.trArgs('lifeline_over_warn', {'rate': locale.formatRate(residential.energyRates.first.rate)});
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
