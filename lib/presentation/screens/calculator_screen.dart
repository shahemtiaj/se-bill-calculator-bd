import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_locale.dart';
import '../../core/localization/translations.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/bill_calculation.dart';
import '../../data/models/distributor_company.dart';
import '../../data/models/tariff_plan.dart';
import '../../data/repositories/tariff_repository.dart';
import '../../domain/calculators/electricity_bill_calculator.dart';
import '../widgets/distributor_info_sheet.dart';
import '../widgets/ui/app_ui.dart';
import 'result_screen.dart';
import 'tariff_details_screen.dart';

class CalculatorScreen extends StatefulWidget {
  final double? initialUnits;

  const CalculatorScreen({
    super.key,
    this.initialUnits,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // Selected Category
  TariffCategory _selectedCategory = TariffCategory.ltA_Residential;
  TariffPlan _selectedPlan = TariffRepository.defaultResidentialTariff;

  // Commercial mode: 0 = Flat, 1 = Peak/Off-Peak (TOU)
  int _commercialUsageMode = 0;

  // Residential modes
  int _residentialInputMode = 0; // 0 = Simple units, 1 = Meter reading
  BillingType _billingType = BillingType.postpaid;

  // Common options
  MeterPhase _meterPhase = MeterPhase.singlePhase;
  MeterRentOption _meterRentOption = MeterRentOption.auto;
  DistributorCompany _selectedDistributor = DistributorCompany.distributors[2]; // Default: BREB / Palli Bidyut

  // Controllers
  late final TextEditingController _unitsController;
  late final TextEditingController _loadController;
  final TextEditingController _prevReadingController = TextEditingController();
  final TextEditingController _presentReadingController = TextEditingController();
  final TextEditingController _peakUnitsController = TextEditingController(text: '50');
  final TextEditingController _offPeakUnitsController = TextEditingController(text: '150');
  final TextEditingController _customMeterRentController = TextEditingController();
  final TextEditingController _arrearsController = TextEditingController();
  final TextEditingController _otherAdjustmentsController = TextEditingController();

  // Advanced toggles
  bool _latePaymentEnabled = false;

  // Realtime units state
  double _currentUnits = 250.0;
  String? _readingError;

  @override
  void initState() {
    super.initState();
    final startUnits = widget.initialUnits ?? 250.0;
    _currentUnits = startUnits;
    _unitsController = TextEditingController(text: startUnits.toStringAsFixed(startUnits % 1 == 0 ? 0 : 1));
    _loadController = TextEditingController(text: '2.0');
    _updatePlanForCategory(_selectedCategory);
  }

  @override
  void dispose() {
    _unitsController.dispose();
    _loadController.dispose();
    _prevReadingController.dispose();
    _presentReadingController.dispose();
    _peakUnitsController.dispose();
    _offPeakUnitsController.dispose();
    _customMeterRentController.dispose();
    _arrearsController.dispose();
    _otherAdjustmentsController.dispose();
    super.dispose();
  }

  void _updatePlanForCategory(TariffCategory category) {
    setState(() {
      _selectedCategory = category;
      _selectedPlan = TariffRepository.instance.getPlanByCategory(category);
      if (category == TariffCategory.ltA_Residential) {
        if (_loadController.text == '5.0') _loadController.text = '2.0';
      } else {
        if (_loadController.text == '2.0') _loadController.text = '5.0';
      }
    });
  }

  void _onUnitsChanged(String val) {
    final parsed = double.tryParse(AppLocaleController.toEnglishDigits(val.trim()));
    if (parsed != null && parsed >= 0) {
      setState(() {
        _currentUnits = parsed;
      });
    }
  }

  void _onReadingChanged() {
    final prevStr = AppLocaleController.toEnglishDigits(_prevReadingController.text.trim());
    final presStr = AppLocaleController.toEnglishDigits(_presentReadingController.text.trim());

    final prev = double.tryParse(prevStr);
    final pres = double.tryParse(presStr);

    setState(() {
      if (prev != null && pres != null) {
        if (pres < prev) {
          _readingError = 'err_present_lower_than_previous';
        } else {
          _readingError = null;
          _currentUnits = pres - prev;
          _unitsController.text = _currentUnits.toStringAsFixed(_currentUnits % 1 == 0 ? 0 : 1);
        }
      } else {
        _readingError = null;
      }
    });
  }

  /// Builds the calculation input from the form, or returns the key of the
  /// first validation error. Shared by the live estimate and the CTA.
  ({BillCalculationInput? input, String? error}) _buildInput() {
    if (_selectedCategory == TariffCategory.ltA_Residential && _residentialInputMode == 1 && _readingError != null) {
      return (input: null, error: _readingError);
    }

    final rawLoad = AppLocaleController.toEnglishDigits(_loadController.text.trim());
    final load = double.tryParse(rawLoad);
    if (load == null || load <= 0) {
      return (input: null, error: 'err_enter_valid_load');
    }

    final isCommercialTOU = _isCommercialTou;

    double unitsToUse = _currentUnits;
    double peak = 0.0;
    double offPeak = 0.0;

    if (isCommercialTOU) {
      final peakVal = double.tryParse(AppLocaleController.toEnglishDigits(_peakUnitsController.text.trim())) ?? 0.0;
      final offPeakVal = double.tryParse(AppLocaleController.toEnglishDigits(_offPeakUnitsController.text.trim())) ?? 0.0;
      if (peakVal < 0 || offPeakVal < 0) {
        return (input: null, error: 'err_enter_valid_units');
      }
      peak = peakVal;
      offPeak = offPeakVal;
      unitsToUse = peak + offPeak;
    } else if (_currentUnits < 0) {
      return (input: null, error: 'err_enter_valid_units');
    }

    final customRent = double.tryParse(AppLocaleController.toEnglishDigits(_customMeterRentController.text.trim())) ?? 0.0;
    final arrears = double.tryParse(AppLocaleController.toEnglishDigits(_arrearsController.text.trim())) ?? 0.0;
    final other = double.tryParse(AppLocaleController.toEnglishDigits(_otherAdjustmentsController.text.trim())) ?? 0.0;

    return (
      input: BillCalculationInput(
        units: unitsToUse,
        sanctionedLoadKw: load,
        meterPhase: _meterPhase,
        billingType: _billingType,
        meterRentOption: _meterRentOption,
        customMeterRent: customRent,
        prepaidRebateEnabled: _billingType == BillingType.prepaid,
        latePaymentEnabled: _latePaymentEnabled,
        arrears: arrears,
        otherAdjustments: other,
        tariffPlan: _selectedPlan,
        isTimeOfUse: isCommercialTOU,
        peakUnits: peak,
        offPeakUnits: offPeak,
        distributor: _selectedDistributor,
      ),
      error: null,
    );
  }

  bool get _isCommercialTou => _selectedCategory == TariffCategory.ltE_Commercial && _commercialUsageMode == 1;

  void _onCalculate() {
    final locale = AppLocaleScope.of(context);
    final built = _buildInput();
    if (built.input == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(locale.tr(built.error ?? 'err_enter_valid_units')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final input = built.input!;
    final result = ElectricityBillCalculator.instance.calculate(input);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(input: input, result: result),
      ),
    );
  }

  void _showOtherCategoriesSheet() {
    final locale = AppLocaleScope.of(context);
    final p = AppPalette.of(context);
    final allPlans = TariffRepository.instance.getAllPlans();
    final otherPlans = allPlans.where((p) =>
        p.category != TariffCategory.ltA_Residential &&
        p.category != TariffCategory.ltE_Commercial &&
        p.category != TariffCategory.ltB_Irrigation).toList();

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      locale.tr('other_categories'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: ListView.separated(
                    itemCount: otherPlans.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (ctx, idx) {
                      final plan = otherPlans[idx];
                      final isSelected = _selectedCategory == plan.category;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? p.accent : p.border,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        tileColor: isSelected ? p.accentSoft : null,
                        title: Text(
                          locale.isBangla ? plan.nameBn : plan.name,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        subtitle: Text(
                          '${locale.isBangla ? "ডিমান্ড" : "Demand"}: ${locale.formatCurrency(plan.demandCharge, showDecimals: false)}/kW · ${locale.isBangla ? "রেট" : "Rate"}: ${locale.formatRate(plan.energyRates.first.rate)}/${locale.tr("units")}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: isSelected ? Icon(Icons.check_circle_rounded, color: p.accent) : null,
                        onTap: () {
                          _updatePlanForCategory(plan.category);
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static const _mainCategories = [
    TariffCategory.ltA_Residential,
    TariffCategory.ltE_Commercial,
    TariffCategory.ltB_Irrigation,
  ];

  /// 0–2 = the three main categories, 3 = any "other" connection.
  int get _categoryIndex {
    final i = _mainCategories.indexOf(_selectedCategory);
    return i < 0 ? 3 : i;
  }

  void _onCategoryPicked(int index) {
    if (index < 3) {
      _updatePlanForCategory(_mainCategories[index]);
    } else {
      _showOtherCategoriesSheet();
    }
  }

  void _stepLoad(double delta) {
    final current = double.tryParse(AppLocaleController.toEnglishDigits(_loadController.text.trim())) ?? 0;
    final next = ((current + delta) * 2).round() / 2;
    if (next < 0.5) return;
    setState(() {
      _loadController.text = next.toStringAsFixed(1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final p = AppPalette.of(context);
    final bn = locale.isBangla;

    final built = _buildInput();
    final preview = built.input == null ? null : ElectricityBillCalculator.instance.calculate(built.input!);

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            AppLargeTitleBar(
              title: bn ? 'বিদ্যুৎ বিল' : 'Electricity bill',
              actions: [
                _LanguageToggle(locale: locale),
                IconButton(
                  tooltip: bn ? 'রেট তালিকা' : 'Rate chart',
                  icon: const Icon(Icons.info_outline_rounded),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TariffDetailsScreen()),
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverList.list(
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppPill(
                      icon: Icons.verified_rounded,
                      label: bn ? 'বিইআরসির রেট · জুন ২০২৬ থেকে চালু' : 'BERC tariff · effective from June 2026',
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppSegmented<int>(
                    segments: [
                      AppSegment(0, bn ? 'আবাসিক' : 'Home'),
                      AppSegment(1, bn ? 'বাণিজ্যিক' : 'Shop'),
                      AppSegment(2, bn ? 'সেচ' : 'Irrigation'),
                      AppSegment(3, bn ? 'অন্যান্য' : 'Other'),
                    ],
                    selected: _categoryIndex,
                    onChanged: _onCategoryPicked,
                  ),
                  const SizedBox(height: 12),
                  _buildUsageCard(context, locale, p, preview),
                  const SizedBox(height: 12),
                  _buildLoadCard(locale, p),
                  const SizedBox(height: 12),
                  _buildBillingCard(locale, p),
                  const SizedBox(height: 12),
                  _buildMoreOptionsRow(locale, p, preview),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _onCalculate,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    child: Text(bn ? 'বিস্তারিত হিসাব দেখুন' : 'See full breakdown'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Usage card ────────────────────────────────────────────────────────────

  Widget _buildUsageCard(BuildContext context, AppLocaleController locale, AppPalette p, BillCalculationResult? preview) {
    final bn = locale.isBangla;
    final isResidential = _selectedCategory == TariffCategory.ltA_Residential;
    final isCommercial = _selectedCategory == TariffCategory.ltE_Commercial;
    final isOther = _categoryIndex == 3;
    final meterMode = isResidential && _residentialInputMode == 1;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isOther) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    bn ? _selectedPlan.nameBn : _selectedPlan.name,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink),
                  ),
                ),
                TextButton(
                  onPressed: _showOtherCategoriesSheet,
                  child: Text(bn ? 'বদলান' : 'Change'),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (isCommercial) ...[
            AppSegmented<int>(
              height: 38,
              fontSize: 13,
              segments: [
                AppSegment(0, bn ? 'ফ্ল্যাট রেট' : 'Flat rate'),
                AppSegment(1, bn ? 'পিক / অফ-পিক' : 'Peak / off-peak'),
              ],
              selected: _commercialUsageMode,
              onChanged: (v) => setState(() => _commercialUsageMode = v),
            ),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  bn ? 'এ মাসে কত ইউনিট খরচ হয়েছে?' : 'How many units this month?',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.subtle),
                ),
              ),
              if (isResidential)
                _ChipToggle(
                  icon: Icons.speed_rounded,
                  label: locale.tr('mode_meter_reading'),
                  on: meterMode,
                  onTap: () => setState(() => _residentialInputMode = meterMode ? 0 : 1),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isCommercialTou)
            _buildTouInputs(locale, p)
          else if (meterMode)
            _buildMeterReadingInputs(locale, p)
          else
            _BigNumberField(
              controller: _unitsController,
              suffix: locale.tr('units'),
              semanticLabel: locale.tr('monthly_usage'),
              onChanged: _onUnitsChanged,
            ),
          if (isResidential) ...[
            const SizedBox(height: 14),
            _SlabBar(units: _currentUnits, plan: _selectedPlan, locale: locale),
          ],
          if (_selectedCategory == TariffCategory.ltB_Irrigation) ...[
            const SizedBox(height: 10),
            Text(
              locale.trArgs('irrigation_badge', {'rate': locale.formatRate(_selectedPlan.energyRates.first.rate)}),
              style: TextStyle(fontSize: 12, height: 1.4, color: p.muted),
            ),
          ],
          if (isCommercial && !_isCommercialTou) ...[
            const SizedBox(height: 10),
            Text(
              bn
                  ? 'প্রতি ইউনিট ${locale.formatRate(_selectedPlan.timeOfUseRules?.flatRate ?? _selectedPlan.energyRates.first.rate)}, সব সময় একই রেট'
                  : '${locale.formatRate(_selectedPlan.timeOfUseRules?.flatRate ?? _selectedPlan.energyRates.first.rate)} per unit, same rate all day',
              style: TextStyle(fontSize: 12, height: 1.4, color: p.muted),
            ),
          ],
          const SizedBox(height: 14),
          _EstimateBox(
            total: preview == null ? null : locale.formatCurrency(preview.estimatedTotal),
            label: bn ? 'আনুমানিক মোট বিল' : 'Estimated total bill',
          ),
          if (isResidential) ...[
            const SizedBox(height: 10),
            _SlabHint(units: _currentUnits, plan: _selectedPlan, locale: locale),
          ],
        ],
      ),
    );
  }

  Widget _buildMeterReadingInputs(AppLocaleController locale, AppPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _prevReadingController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: locale.tr('previous_reading'),
            hintText: locale.tr('previous_reading_hint'),
          ),
          onChanged: (_) => _onReadingChanged(),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _presentReadingController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: locale.tr('present_reading'),
            hintText: locale.tr('present_reading_hint'),
            errorText: _readingError == null ? null : locale.tr(_readingError!),
            errorMaxLines: 3,
          ),
          onChanged: (_) => _onReadingChanged(),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                locale.tr('consumed_units_calc'),
                style: TextStyle(fontSize: 13, color: p.muted),
              ),
            ),
            Text(
              locale.formatUnits(_currentUnits),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTouInputs(AppLocaleController locale, AppPalette p) {
    final tou = _selectedPlan.timeOfUseRules;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _offPeakUnitsController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: locale.tr('off_peak_units'),
            hintText: locale.tr('off_peak_units_hint'),
            suffixText: locale.formatRate(tou?.offPeakRate ?? 0),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _peakUnitsController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: locale.tr('peak_units'),
            hintText: locale.tr('peak_units_hint'),
            suffixText: locale.formatRate(tou?.peakRate ?? 0),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Text(
          locale.trArgs('peak_hours_badge', {
            'peak': locale.formatRate(tou?.peakRate ?? 0),
            'offpeak': locale.formatRate(tou?.offPeakRate ?? 0),
          }),
          style: TextStyle(fontSize: 12, height: 1.4, color: p.muted),
        ),
      ],
    );
  }

  // ── Load and billing ──────────────────────────────────────────────────────

  Widget _buildLoadCard(AppLocaleController locale, AppPalette p) {
    final bn = locale.isBangla;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              bn ? 'অনুমোদিত লোড' : 'Sanctioned load',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink),
            ),
          ),
          _RoundIconButton(
            icon: Icons.remove_rounded,
            semanticLabel: bn ? 'লোড কমান' : 'Decrease load',
            onTap: () => _stepLoad(-0.5),
          ),
          SizedBox(
            width: 76,
            child: TextField(
              controller: _loadController,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.ink),
              decoration: const InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                suffixText: 'kW',
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          _RoundIconButton(
            icon: Icons.add_rounded,
            semanticLabel: bn ? 'লোড বাড়ান' : 'Increase load',
            onTap: () => _stepLoad(0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildBillingCard(AppLocaleController locale, AppPalette p) {
    final bn = locale.isBangla;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              bn ? 'মিটার' : 'Meter',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink),
            ),
          ),
          Expanded(
            flex: 5,
            child: AppSegmented<BillingType>(
              height: 38,
              fontSize: 13,
              segments: [
                AppSegment(BillingType.postpaid, locale.tr('postpaid')),
                AppSegment(BillingType.prepaid, locale.tr('prepaid')),
              ],
              selected: _billingType,
              onChanged: (v) => setState(() => _billingType = v),
            ),
          ),
        ],
      ),
    );
  }

  // ── More options ──────────────────────────────────────────────────────────

  String _phaseShort(AppLocaleController locale, MeterPhase phase) {
    final bn = locale.isBangla;
    return phase == MeterPhase.singlePhase ? (bn ? 'সিঙ্গেল ফেজ' : 'Single phase') : (bn ? 'থ্রি ফেজ' : 'Three phase');
  }

  /// Short names like "BREB / পল্লী বিদ্যুৎ" are stored data and never change;
  /// in English only the part before " / " is shown.
  String _companyLabel(AppLocaleController locale) {
    final name = _selectedDistributor.shortName;
    if (locale.isBangla || !name.contains(' / ')) return name;
    return name.split(' / ').first;
  }

  Widget _buildMoreOptionsRow(AppLocaleController locale, AppPalette p, BillCalculationResult? preview) {
    final bn = locale.isBangla;
    final parts = <String>[
      _phaseShort(locale, _meterPhase),
      if (preview != null)
        '${bn ? 'মিটার ভাড়া' : 'Meter rent'} ${locale.formatCurrency(preview.meterRent, showDecimals: preview.meterRent % 1 != 0)}',
      _companyLabel(locale),
      if (_latePaymentEnabled) (bn ? 'দেরির মাশুল' : 'Late fee'),
    ];
    return AppCard(
      padding: EdgeInsets.zero,
      child: AppListRow(
        icon: Icons.tune_rounded,
        title: bn ? 'আরও অপশন' : 'More options',
        subtitle: parts.join(' · '),
        onTap: _showMoreOptionsSheet,
      ),
    );
  }

  void _showMoreOptionsSheet() {
    final locale = AppLocaleScope.of(context);
    final bn = locale.isBangla;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final p = AppPalette.of(ctx);
            void update(VoidCallback fn) {
              setState(fn);
              setSheet(() {});
            }

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
              child: SafeArea(
                top: false,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bn ? 'আরও অপশন' : 'More options',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.ink),
                        ),
                        const SizedBox(height: 16),
                        AppSectionLabel(locale.tr('distributor_company')),
                        AppCard(
                          padding: EdgeInsets.zero,
                          color: p.bg,
                          child: AppListRow(
                            icon: Icons.apartment_rounded,
                            title: _selectedDistributor.shortName,
                            subtitle: _selectedDistributor.nameBn,
                            onTap: () => DistributorInfoSheet.show(
                              ctx,
                              selected: _selectedDistributor,
                              onSelect: (c) => update(() => _selectedDistributor = c),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        AppSectionLabel(locale.tr('meter_phase')),
                        AppSegmented<MeterPhase>(
                          segments: [
                            AppSegment(MeterPhase.singlePhase, _phaseShort(locale, MeterPhase.singlePhase)),
                            AppSegment(MeterPhase.threePhase, _phaseShort(locale, MeterPhase.threePhase)),
                          ],
                          selected: _meterPhase,
                          onChanged: (v) => update(() => _meterPhase = v),
                        ),
                        const SizedBox(height: 14),
                        AppSectionLabel(locale.tr('meter_rent')),
                        DropdownButtonFormField<MeterRentOption>(
                          initialValue: _meterRentOption,
                          isExpanded: true,
                          items: [
                            DropdownMenuItem(value: MeterRentOption.auto, child: Text(locale.tr('meter_rent_auto'))),
                            DropdownMenuItem(value: MeterRentOption.zero, child: Text(locale.tr('meter_rent_zero'))),
                            DropdownMenuItem(
                              value: MeterRentOption.singleDefault40,
                              child: Text(locale.tr('meter_rent_single_default')),
                            ),
                            DropdownMenuItem(
                              value: MeterRentOption.threeDefault250,
                              child: Text(locale.tr('meter_rent_three_default')),
                            ),
                            DropdownMenuItem(value: MeterRentOption.custom, child: Text(locale.tr('meter_rent_custom'))),
                          ],
                          onChanged: (val) {
                            if (val != null) update(() => _meterRentOption = val);
                          },
                        ),
                        if (_meterRentOption == MeterRentOption.custom) ...[
                          const SizedBox(height: 10),
                          TextField(
                            controller: _customMeterRentController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(prefixText: '৳ ', hintText: locale.formatDigits('50.0')),
                            onChanged: (_) => update(() {}),
                          ),
                        ],
                        const SizedBox(height: 14),
                        AppSectionLabel(locale.tr('adjustments_title')),
                        AppCard(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                          color: p.bg,
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(locale.tr('late_surcharge_label'), style: TextStyle(fontSize: 14, color: p.ink)),
                            value: _latePaymentEnabled,
                            onChanged: (val) => update(() => _latePaymentEnabled = val),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _arrearsController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: locale.tr('arrears_label'),
                            prefixText: '৳ ',
                            hintText: locale.formatDigits('0.0'),
                          ),
                          onChanged: (_) => update(() {}),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                          child: Text(bn ? 'ঠিক আছে' : 'Done'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ── Small pieces used only on this screen ───────────────────────────────────

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({required this.locale});
  final AppLocaleController locale;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final bn = locale.isBangla;
    return Semantics(
      button: true,
      label: bn ? 'Switch language to English' : 'ভাষা বাংলা করুন',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Material(
          color: p.track,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => locale.setLanguage(bn ? AppLanguage.english : AppLanguage.bangla),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 36),
              child: Center(
                widthFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    bn ? 'EN' : 'বাং',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.accentInk),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChipToggle extends StatelessWidget {
  const _ChipToggle({required this.icon, required this.label, required this.on, required this.onTap});

  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Semantics(
      button: true,
      toggled: on,
      child: Material(
        color: on ? p.accentSoft : p.track,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(on ? Icons.check_rounded : icon, size: 16, color: on ? p.accentInk : p.subtle),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: on ? p.accentInk : p.subtle),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BigNumberField extends StatelessWidget {
  const _BigNumberField({
    required this.controller,
    required this.suffix,
    required this.semanticLabel,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String suffix;
  final String semanticLabel;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Semantics(
            label: semanticLabel,
            child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(fontSize: 44, height: 1.1, fontWeight: FontWeight.w700, color: p.ink, letterSpacing: -0.5),
            decoration: InputDecoration(
              filled: false,
              isDense: true,
              hintText: '0',
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              border: UnderlineInputBorder(borderSide: BorderSide(color: p.border)),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.border)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.accent, width: 2)),
            ),
            onChanged: onChanged,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(suffix, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: p.muted)),
        ),
      ],
    );
  }
}

class _EstimateBox extends StatelessWidget {
  const _EstimateBox({required this.total, required this.label});

  final String? total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: p.accentSoft, borderRadius: BorderRadius.circular(AppPalette.radiusInner)),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.accentInk)),
            ),
            Text(
              total ?? '—',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.accentInk),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.semanticLabel, required this.onTap});

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Material(
            color: p.track,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox(width: 36, height: 36, child: Icon(icon, size: 20, color: p.ink)),
            ),
          ),
        ),
      ),
    );
  }
}

const List<String> _ordinalsBn = ['১ম', '২য়', '৩য়', '৪র্থ', '৫ম', '৬ষ্ঠ', '৭ম', '৮ম'];
const List<String> _ordinalsEn = ['1st', '2nd', '3rd', '4th', '5th', '6th', '7th', '8th'];

String _ordinal(int index, bool bn) {
  final list = bn ? _ordinalsBn : _ordinalsEn;
  return index < list.length ? list[index] : '${index + 1}';
}

/// Index of the slab that the last unit falls into.
int _slabIndexFor(double units, List<TariffSlab> slabs) {
  for (var i = 0; i < slabs.length; i++) {
    final max = slabs[i].maxUnits;
    if (max == null || units <= max) return i;
  }
  return slabs.length - 1;
}

/// Residential slab bar: 0–75, 76–200, 201–300, 300+ with the used part filled.
class _SlabBar extends StatelessWidget {
  const _SlabBar({required this.units, required this.plan, required this.locale});

  final double units;
  final TariffPlan plan;
  final AppLocaleController locale;

  static const List<double> _edges = [0, 75, 200, 300, 400];

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final lifeline = plan.lifelineThreshold > 0 && units > 0 && units <= plan.lifelineThreshold;
    final fill = lifeline ? p.goodInk : p.accent;
    final segments = <Widget>[];
    for (var i = 0; i < _edges.length - 1; i++) {
      final lo = _edges[i], hi = _edges[i + 1];
      final f = ((units - lo) / (hi - lo)).clamp(0.0, 1.0);
      segments.add(
        Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: i < _edges.length - 2 ? 3 : 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 8,
                child: ColoredBox(
                  color: p.track,
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: f,
                    heightFactor: 1,
                    child: ColoredBox(color: fill),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final idx = _slabIndexFor(units, plan.energyRates);
    String tick(double v, {bool plus = false}) => '${locale.formatDigits(v.toStringAsFixed(0))}${plus ? '+' : ''}';

    return Semantics(
      label: locale.isBangla
          ? '${_ordinal(idx, true)} ধাপ, ${locale.formatUnits(units)}'
          : '${_ordinal(idx, false)} slab, ${locale.formatUnits(units)}',
      excludeSemantics: true,
      child: Column(
        children: [
          Row(children: segments),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < _edges.length; i++)
                Text(
                  tick(_edges[i], plus: i == _edges.length - 1),
                  style: TextStyle(fontSize: 11, color: p.muted),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One line under the estimate: lifeline status, or where the next, dearer slab starts.
class _SlabHint extends StatelessWidget {
  const _SlabHint({required this.units, required this.plan, required this.locale});

  final double units;
  final TariffPlan plan;
  final AppLocaleController locale;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final bn = locale.isBangla;
    if (units <= 0) return const SizedBox.shrink();

    String text;
    var warn = false;
    final threshold = plan.lifelineThreshold;
    if (threshold > 0 && units <= threshold - 5) {
      text = locale.trArgs('lifeline_under_warn', {'rate': locale.formatRate(plan.lifelineSlab?.rate ?? 0)});
    } else if (threshold > 0 && units <= threshold) {
      text = locale.tr('lifeline_near_warn');
      warn = true;
    } else {
      final slabs = plan.energyRates;
      final idx = _slabIndexFor(units, slabs);
      final max = slabs[idx].maxUnits;
      if (max == null || idx + 1 >= slabs.length) {
        text = bn
            ? 'আপনি সবচেয়ে উঁচু ধাপে (${_ordinal(idx, true)}) আছেন, এখানে প্রতি ইউনিট ${locale.formatRate(slabs[idx].rate)}।'
            : 'You are in the top slab (${_ordinal(idx, false)}): ${locale.formatRate(slabs[idx].rate)} per unit.';
      } else {
        final more = (max - units + 1).clamp(1, double.infinity);
        final moreText = locale.formatDigits(more % 1 == 0 ? more.toStringAsFixed(0) : more.toStringAsFixed(1));
        final nextUnit = locale.formatDigits((max + 1).toStringAsFixed(0));
        final next = slabs[idx + 1];
        text = bn
            ? 'আর $moreText ইউনিট বেশি হলে $nextUnitতম ইউনিট থেকে রেট ${locale.formatRate(next.rate)} (${_ordinal(idx + 1, true)} ধাপ)।'
            : 'From unit $nextUnit the rate goes up to ${locale.formatRate(next.rate)} (${_ordinal(idx + 1, false)} slab), $moreText unit${more == 1 ? '' : 's'} away.';
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            warn ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
            size: 16,
            color: warn ? p.warnInk : p.muted,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 12, height: 1.45, color: warn ? p.warnInk : p.subtle)),
        ),
      ],
    );
  }
}
