import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_locale.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/bill_calculation.dart';
import '../../data/repositories/tariff_repository.dart';
import '../../domain/calculators/prepaid_recharge_calculator.dart';
import '../widgets/animated_number.dart';

class PrepaidRechargeScreen extends StatefulWidget {
  const PrepaidRechargeScreen({super.key});

  @override
  State<PrepaidRechargeScreen> createState() => _PrepaidRechargeScreenState();
}

class _PrepaidRechargeScreenState extends State<PrepaidRechargeScreen> {
  final _amountController = TextEditingController(text: '1000');
  final _loadController = TextEditingController(text: '2.0');
  final MeterPhase _meterPhase = MeterPhase.singlePhase;
  bool _isFirstRecharge = true;
  PrepaidRechargeResult? _result;

  @override
  void initState() {
    super.initState();
    _recalculate();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _loadController.dispose();
    super.dispose();
  }

  void _recalculate() {
    final rawAmount = AppLocaleController.toEnglishDigits(_amountController.text.trim());
    final rawLoad = AppLocaleController.toEnglishDigits(_loadController.text.trim());

    final amount = double.tryParse(rawAmount);
    final load = double.tryParse(rawLoad) ?? 2.0;

    if (amount != null && amount > 0) {
      final res = PrepaidRechargeCalculator.instance.calculate(
        rechargeAmount: amount,
        sanctionedLoadKw: load,
        meterPhase: _meterPhase,
        tariffPlan: TariffRepository.defaultResidentialTariff,
        isFirstRechargeOfMonth: _isFirstRecharge,
      );
      setState(() => _result = res);
    } else {
      setState(() => _result = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.tr('prepaid_recharge_tool')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Intro Callout
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E3A8A).withAlpha(50) : AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      locale.tr('prepaid_recharge_prompt'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Input Card
            Container(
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
                  Text(
                    locale.tr('recharge_amount'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.payments_outlined, color: AppColors.primary),
                      hintText: locale.formatDigits('1000'),
                      suffixText: 'BDT',
                    ),
                    onChanged: (_) => _recalculate(),
                  ),
                  const SizedBox(height: 12),
                  // Quick presets
                  Wrap(
                    spacing: 8,
                    children: [500, 1000, 1500, 2000, 3000].map((amt) {
                      return ActionChip(
                        label: Text(locale.formatCurrency(amt.toDouble(), showDecimals: false)),
                        onPressed: () {
                          _amountController.text = amt.toString();
                          _recalculate();
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    locale.tr('sanctioned_load'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _loadController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.speed_rounded, color: AppColors.primary),
                      hintText: locale.formatDigits('2.0'),
                      suffixText: 'kW',
                    ),
                    onChanged: (_) => _recalculate(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            locale.isBangla ? 'এ মাসের প্রথম রিচার্জ?' : 'First recharge of month?',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            locale.isBangla
                                ? 'তাহলে ডিমান্ড চার্জ ও মিটার ভাড়া কেটে নেবে'
                                : 'Fixed monthly charges apply',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: _isFirstRecharge,
                        onChanged: (val) {
                          setState(() => _isFirstRecharge = val);
                          _recalculate();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Results Card
            if (_result != null) ...[
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  // Same navy hero as the bill result screen.
                  color: AppPalette.of(context).hero,
                  borderRadius: BorderRadius.circular(AppPalette.radius + 4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locale.tr('usable_energy_value'),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedMoneyText(
                      value: _result!.usableEnergyValue,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '≈ ${locale.formatUnits(_result!.estimatedUnits)} (${locale.tr('approx_units_receive')})',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Deductions Breakdown
              Container(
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
                    Text(
                      locale.isBangla ? 'কোথায় কত টাকা কাটল' : 'Deductions & Rebate Breakdown',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _row(
                      title: locale.isBangla ? 'রিচার্জের পরিমাণ' : 'Recharge Amount',
                      value: locale.formatCurrency(_result!.rechargeAmount),
                      isDark: isDark,
                    ),
                    if (_isFirstRecharge) ...[
                      _row(
                        title: locale.tr('meter_rent'),
                        value: '-${locale.formatCurrency(_result!.meterRent)}',
                        valueColor: AppColors.error,
                        isDark: isDark,
                      ),
                      _row(
                        title: locale.tr('demand_charge'),
                        value: '-${locale.formatCurrency(_result!.demandCharge)}',
                        valueColor: AppColors.error,
                        isDark: isDark,
                      ),
                    ],
                    _row(
                      title: locale.tr('vat_amount'),
                      value: '-${locale.formatCurrency(_result!.totalVat)}',
                      valueColor: AppColors.error,
                      isDark: isDark,
                    ),
                    _row(
                      title: locale.tr('prepaid_rebate_label'),
                      value: '+${locale.formatCurrency(_result!.prepaidRebate)}',
                      valueColor: AppColors.success,
                      isDark: isDark,
                    ),
                    const Divider(height: 20),
                    _row(
                      title: locale.tr('usable_energy_value'),
                      value: locale.formatCurrency(_result!.usableEnergyValue),
                      isBold: true,
                      valueColor: isDark ? AppColors.primaryLight : AppColors.primary,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Retroactive Lifeline Note
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF78350F).withAlpha(40) : AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.warning.withAlpha(80) : const Color(0xFFFDE68A),
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.warning,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        locale.tr('prepaid_retroactive_note'),
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.onWarningContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row({
    required String title,
    required String value,
    bool isBold = false,
    Color? valueColor,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
