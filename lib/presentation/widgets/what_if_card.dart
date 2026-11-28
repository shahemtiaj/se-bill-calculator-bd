import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_locale.dart';
import '../../data/models/bill_calculation.dart';
import '../../domain/calculators/electricity_bill_calculator.dart';

class WhatIfSavingsCard extends StatefulWidget {
  final BillCalculationInput originalInput;
  final BillCalculationResult originalResult;

  const WhatIfSavingsCard({
    super.key,
    required this.originalInput,
    required this.originalResult,
  });

  @override
  State<WhatIfSavingsCard> createState() => _WhatIfSavingsCardState();
}

class _WhatIfSavingsCardState extends State<WhatIfSavingsCard> {
  int _selectedReduction = 20;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final originalUnits = widget.originalResult.units;
    if (originalUnits <= 10) return const SizedBox.shrink();

    final reducedUnits = (originalUnits - _selectedReduction).clamp(0.0, originalUnits);

    final BillCalculationInput reducedInput;
    if (widget.originalInput.isTimeOfUse) {
      final totalTou = widget.originalInput.peakUnits + widget.originalInput.offPeakUnits;
      final peakRatio = totalTou > 0 ? (widget.originalInput.peakUnits / totalTou) : 0.5;
      final offPeakRatio = 1.0 - peakRatio;
      reducedInput = widget.originalInput.copyWith(
        units: reducedUnits,
        peakUnits: max(0.0, widget.originalInput.peakUnits - (_selectedReduction * peakRatio)),
        offPeakUnits: max(0.0, widget.originalInput.offPeakUnits - (_selectedReduction * offPeakRatio)),
      );
    } else {
      reducedInput = widget.originalInput.copyWith(units: reducedUnits);
    }

    final reducedResult = ElectricityBillCalculator.instance.calculate(reducedInput);
    final savings = (widget.originalResult.estimatedTotal - reducedResult.estimatedTotal).clamp(0.0, double.infinity);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(20),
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
                  color: AppColors.successContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.eco_rounded,
                  color: AppColors.onSuccessContainer,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locale.tr('what_if_title'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      locale.tr('what_if_subtitle'),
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
          const SizedBox(height: 16),
          // Presets row: -10, -20, -50
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [10, 20, 50].map((amount) {
              final isSelected = _selectedReduction == amount;
              return ChoiceChip(
                label: Text(
                  locale.isBangla
                      ? '${locale.formatDigits(amount.toString())} ইউনিট কম'
                      : '$amount units less',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                  ),
                ),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: isDark ? AppColors.darkSurfaceVariant : const Color(0xFFF1F5F9),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _selectedReduction = amount;
                    });
                  }
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF064E3B).withAlpha(50)
                  : const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.success.withAlpha(80) : const Color(0xFFA7F3D0),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${locale.formatUnits(reducedUnits)} (${locale.tr('estimated_bill')})',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      locale.formatCurrency(reducedResult.estimatedTotal),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      locale.tr('potential_savings'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '+${locale.formatCurrency(savings)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
