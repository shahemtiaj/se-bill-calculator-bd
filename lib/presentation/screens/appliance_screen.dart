import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_locale.dart';
import '../../data/models/appliance.dart';
import '../../data/models/bill_calculation.dart';
import '../../data/repositories/appliance_repository.dart';
import '../../data/repositories/tariff_repository.dart';
import '../../domain/calculators/electricity_bill_calculator.dart';
import 'result_screen.dart';

class ApplianceScreen extends StatefulWidget {
  const ApplianceScreen({super.key});

  @override
  State<ApplianceScreen> createState() => _ApplianceScreenState();
}

class _ApplianceScreenState extends State<ApplianceScreen> {
  late List<ApplianceItem> _appliances;

  @override
  void initState() {
    super.initState();
    _appliances = ApplianceRepository.instance.getDefaultAppliances();
  }

  double get _totalMonthlyUnits {
    return _appliances.fold(0.0, (sum, item) => sum + item.monthlyKwh);
  }

  double get _estimatedBill {
    final units = _totalMonthlyUnits;
    if (units <= 0) return 0.0;
    final plan = TariffRepository.defaultResidentialTariff;
    final input = BillCalculationInput(
      units: units,
      sanctionedLoadKw: 2.0,
      tariffPlan: plan,
    );
    return ElectricityBillCalculator.instance.calculate(input).estimatedTotal;
  }

  void _showEditDialog(ApplianceItem item) {
    final locale = AppLocaleScope.of(context);
    final wattageCtrl = TextEditingController(text: item.wattage.toStringAsFixed(0));
    final qtyCtrl = TextEditingController(text: item.quantity.toString());
    final hoursCtrl = TextEditingController(text: item.hoursPerDay.toStringAsFixed(1));
    final daysCtrl = TextEditingController(text: item.daysPerMonth.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(locale.isBangla ? item.nameBn : item.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: wattageCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: locale.tr('wattage'),
                  suffixText: 'W',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: locale.tr('quantity'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hoursCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: locale.tr('hours_per_day'),
                  suffixText: locale.isBangla ? 'ঘণ্টা' : 'hrs',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: daysCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: locale.tr('days_per_month'),
                  suffixText: locale.isBangla ? 'দিন' : 'days',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(locale.isBangla ? 'বাতিল' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final w = double.tryParse(AppLocaleController.toEnglishDigits(wattageCtrl.text)) ?? item.wattage;
              final q = int.tryParse(AppLocaleController.toEnglishDigits(qtyCtrl.text)) ?? item.quantity;
              final h = double.tryParse(AppLocaleController.toEnglishDigits(hoursCtrl.text)) ?? item.hoursPerDay;
              final d = int.tryParse(AppLocaleController.toEnglishDigits(daysCtrl.text)) ?? item.daysPerMonth;

              setState(() {
                item.wattage = w;
                item.quantity = q;
                item.hoursPerDay = h;
                item.daysPerMonth = d;
              });
              Navigator.pop(ctx);
            },
            child: Text(locale.isBangla ? 'সেভ করুন' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _showAddCustomApplianceDialog() {
    final locale = AppLocaleScope.of(context);
    final nameCtrl = TextEditingController();
    final wattageCtrl = TextEditingController(text: '100');
    final qtyCtrl = TextEditingController(text: '1');
    final hoursCtrl = TextEditingController(text: '2.0');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(locale.tr('add_appliance')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: locale.isBangla ? 'যন্ত্রের নাম' : 'Appliance Name',
                  hintText: locale.isBangla ? 'যেমন: ওয়াটার হিটার' : 'e.g. Water Heater',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: wattageCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: locale.tr('wattage'),
                  suffixText: 'W',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: locale.tr('quantity'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hoursCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: locale.tr('hours_per_day'),
                  suffixText: locale.isBangla ? 'ঘণ্টা' : 'hrs',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(locale.isBangla ? 'বাতিল' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              final w = double.tryParse(AppLocaleController.toEnglishDigits(wattageCtrl.text)) ?? 100.0;
              final q = int.tryParse(AppLocaleController.toEnglishDigits(qtyCtrl.text)) ?? 1;
              final h = double.tryParse(AppLocaleController.toEnglishDigits(hoursCtrl.text)) ?? 2.0;

              setState(() {
                _appliances.add(
                  ApplianceItem(
                    id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    nameBn: name,
                    wattage: w,
                    quantity: q,
                    hoursPerDay: h,
                    daysPerMonth: 30,
                    isEnabled: true,
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: Text(locale.isBangla ? 'যোগ করুন' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _calculateBillFromAppliances() {
    final units = _totalMonthlyUnits;
    final plan = TariffRepository.defaultResidentialTariff;
    final input = BillCalculationInput(
      units: units,
      sanctionedLoadKw: 2.0,
      tariffPlan: plan,
    );
    final result = ElectricityBillCalculator.instance.calculate(input);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(input: input, result: result),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.tr('tab_appliances')),
        actions: [
          IconButton(
            tooltip: locale.tr('add_appliance'),
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: _showAddCustomApplianceDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Header info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locale.tr('appliances_title'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  locale.tr('appliances_subtitle'),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Appliances List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              itemCount: _appliances.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = _appliances[index];
                return _buildApplianceCard(item, locale, isDark);
              },
            ),
          ),

          // Bottom Summary Bar
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 50 : 15),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            locale.tr('total_appliance_units'),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            locale.formatUnits(_totalMonthlyUnits),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            locale.tr('estimated_bill'),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            locale.formatCurrency(_estimatedBill),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _totalMonthlyUnits > 0 ? _calculateBillFromAppliances : null,
                    icon: const Icon(Icons.calculate_outlined),
                    label: Text(locale.tr('estimate_bill_from_appliances')),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplianceCard(ApplianceItem item, AppLocaleController locale, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isEnabled
              ? (isDark ? AppColors.primary.withAlpha(80) : AppColors.primaryContainer)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: item.isEnabled ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: item.isEnabled,
            onChanged: (val) {
              setState(() => item.isEnabled = val ?? false);
            },
          ),
          const SizedBox(width: 6),
          Expanded(
            child: InkWell(
              onTap: () => _showEditDialog(item),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        locale.isBangla ? item.nameBn : item.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: item.isEnabled
                              ? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)
                              : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                        ),
                      ),
                      const Icon(Icons.edit_outlined, size: 16, color: AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${locale.formatDigits(item.quantity.toString())}টি • ${locale.formatDigits(item.wattage.toStringAsFixed(0))}W • ${locale.formatDigits(item.hoursPerDay.toStringAsFixed(1))}h/day',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                locale.formatUnits(item.monthlyKwh, includeUnitName: false),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: item.isEnabled ? AppColors.primary : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                ),
              ),
              Text(
                locale.tr('units'),
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
