import 'package:flutter/material.dart';
import '../../core/localization/app_locale.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/share_helper.dart';
import '../../data/models/bill_calculation.dart';
import '../../data/models/tariff_plan.dart';
import '../../data/repositories/history_repository.dart';
import '../../domain/calculators/electricity_bill_calculator.dart';
import '../widgets/animated_number.dart';
import '../widgets/ui/app_ui.dart';
import 'disclaimer_screen.dart';

class ResultScreen extends StatefulWidget {
  final BillCalculationInput input;
  final BillCalculationResult result;

  const ResultScreen({
    super.key,
    required this.input,
    required this.result,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

const List<String> _ordinalsBn = ['১ম', '২য়', '৩য়', '৪র্থ', '৫ম', '৬ষ্ঠ', '৭ম', '৮ম'];
const List<String> _ordinalsEn = ['1st', '2nd', '3rd', '4th', '5th', '6th', '7th', '8th'];

String _ordinal(int index, bool bn) {
  final list = bn ? _ordinalsBn : _ordinalsEn;
  return index >= 0 && index < list.length ? list[index] : '${index + 1}';
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isSaved = false;

  Future<void> _saveToHistory() async {
    final locale = AppLocaleScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = await HistoryRepository.getInstance();
    await repo.saveCalculation(widget.result);
    if (!mounted) return;
    setState(() => _isSaved = true);
    messenger.showSnackBar(SnackBar(content: Text(locale.tr('saved_to_history_toast'))));
  }

  Future<void> _shareResult() async {
    final locale = AppLocaleScope.of(context);
    final text = ShareHelper.generateSummaryText(result: widget.result, locale: locale);
    await ShareHelper.shareText(text);
  }

  Future<void> _copyResult() async {
    final locale = AppLocaleScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final text = ShareHelper.generateSummaryText(result: widget.result, locale: locale);
    await ShareHelper.copyToClipboard(text);
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(locale.tr('copied_toast'))));
  }

  String _categoryShort(AppLocaleController locale) {
    final r = widget.result;
    final bn = locale.isBangla;
    switch (r.category) {
      case TariffCategory.ltA_Residential:
        return bn ? 'আবাসিক' : 'Residential';
      case TariffCategory.ltE_Commercial:
        return bn ? 'বাণিজ্যিক' : 'Commercial';
      case TariffCategory.ltB_Irrigation:
        return bn ? 'সেচ' : 'Irrigation';
      default:
        return bn ? r.categoryNameBn : r.categoryName;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final bn = locale.isBangla;

    return Scaffold(
      appBar: AppBar(
        title: Text(bn ? 'বিলের হিসাব' : 'Bill breakdown'),
        actions: [
          IconButton(
            tooltip: locale.tr('copy_cta'),
            icon: const Icon(Icons.copy_rounded),
            onPressed: _copyResult,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _buildHero(locale),
            const SizedBox(height: 12),
            _buildBreakdown(locale),
            if (_showSlabs) ...[
              const SizedBox(height: 12),
              _buildSlabs(locale),
            ],
            if (_whatIfAvailable) ...[
              const SizedBox(height: 12),
              _buildWhatIf(locale),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isSaved ? null : _saveToHistory,
                    icon: Icon(_isSaved ? Icons.check_rounded : Icons.bookmark_add_outlined, size: 20),
                    label: Text(_isSaved ? (bn ? 'রাখা হয়েছে' : 'Saved') : (bn ? 'ইতিহাসে রাখুন' : 'Save')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shareResult,
                    icon: const Icon(Icons.ios_share_rounded, size: 20),
                    label: Text(bn ? 'শেয়ার' : 'Share'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(locale.tr('recalculate_btn')),
              ),
            ),
            const SizedBox(height: 6),
            _buildDisclaimer(locale),
          ],
        ),
      ),
    );
  }

  // ── Hero ─────────────────────────────────────────────────────────────────

  Widget _buildHero(AppLocaleController locale) {
    final p = AppPalette.of(context);
    final r = widget.result;
    final bn = locale.isBangla;
    final chips = <String>[
      locale.formatUnits(r.units),
      locale.formatLoad(r.sanctionedLoadKw),
      r.billingType == BillingType.prepaid ? locale.tr('prepaid') : locale.tr('postpaid'),
      r.meterPhase == MeterPhase.singlePhase ? (bn ? 'সিঙ্গেল ফেজ' : 'Single phase') : (bn ? 'থ্রি ফেজ' : 'Three phase'),
      if (r.distributor != null) r.distributor!.shortName,
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(color: p.hero, borderRadius: BorderRadius.circular(AppPalette.radius + 4)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${bn ? 'আনুমানিক মোট বিল' : 'Estimated total'} · ${_categoryShort(locale)}',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.heroMuted),
          ),
          const SizedBox(height: 6),
          Semantics(
            label: locale.formatCurrency(r.estimatedTotal),
            excludeSemantics: true,
            child: AnimatedMoneyText(
              value: r.estimatedTotal,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 42,
                height: 1.1,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in chips)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(30),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(c, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: Colors.white.withAlpha(36)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  bn ? 'সব চার্জসহ গড়ে প্রতি ইউনিট' : 'Average per unit, all charges',
                  style: TextStyle(fontSize: 13, color: p.heroMuted),
                ),
              ),
              Text(
                r.units > 0 ? locale.formatRate(r.effectiveRatePerUnit) : '—',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Breakdown ────────────────────────────────────────────────────────────

  Widget _buildBreakdown(AppLocaleController locale) {
    final p = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = widget.result;
    final bn = locale.isBangla;
    final plan = widget.input.tariffPlan;
    final vatPct = locale.formatDigits(r.vatRate % 1 == 0 ? r.vatRate.toStringAsFixed(0) : r.vatRate.toStringAsFixed(1));

    final colors = [p.accent, p.accentMid, isDark ? p.heroMuted : p.hero, p.muted];
    final parts = <_Part>[
      _Part(locale.tr('energy_charge'), '(${locale.formatUnits(r.units)})', r.energyCharge, colors[0]),
      _Part(
        locale.tr('demand_charge'),
        '(${locale.formatLoad(r.sanctionedLoadKw)} × ${locale.formatCurrency(plan.demandCharge, showDecimals: plan.demandCharge % 1 != 0)})',
        r.demandCharge,
        colors[1],
      ),
      _Part(locale.tr('meter_rent'), null, r.meterRent, colors[2]),
      _Part(bn ? 'ভ্যাট ($vatPct%)' : 'VAT ($vatPct%)', null, r.vat, colors[3]),
    ];
    final barTotal = parts.fold<double>(0, (s, x) => s + (x.amount > 0 ? x.amount : 0));

    final extras = <Widget>[
      if (r.prepaidRebate > 0)
        _row(p, locale.tr('prepaid_rebate_label'), null, '−${locale.formatCurrency(r.prepaidRebate)}', valueColor: p.goodInk),
      if (r.oneTimePaymentRebate > 0)
        _row(p, locale.tr('onetime_rebate_label'), null, '−${locale.formatCurrency(r.oneTimePaymentRebate)}', valueColor: p.goodInk),
      if (r.latePaymentSurcharge > 0)
        _row(p, locale.tr('late_surcharge_label'), null, '+${locale.formatCurrency(r.latePaymentSurcharge)}', valueColor: p.warnInk),
      if (r.arrears > 0) _row(p, locale.tr('arrears_label'), null, '+${locale.formatCurrency(r.arrears)}'),
      if (r.otherCharges != 0) _row(p, locale.tr('other_charges_label'), null, locale.formatCurrency(r.otherCharges)),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(bn ? 'বিলের ভাঙন' : 'Where the money goes',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(height: 12),
          if (barTotal > 0)
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 12,
                  child: Row(
                    children: [
                      for (final x in parts)
                        if (x.amount > 0)
                          Expanded(
                            flex: (x.amount / barTotal * 1000).round().clamp(1, 1000),
                            child: Container(
                              margin: const EdgeInsetsDirectional.only(end: 2),
                              color: x.color,
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
          for (final x in parts) _row(p, x.label, x.detail, locale.formatCurrency(x.amount), dot: x.color),
          ...extras,
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
          Row(
            children: [
              Expanded(
                child: Text(bn ? 'মোট' : 'Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
              ),
              Text(
                locale.formatCurrency(r.estimatedTotal),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(AppPalette p, String label, String? detail, String value, {Color? dot, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (dot != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: dot, borderRadius: BorderRadius.circular(3)),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text.rich(
              TextSpan(
                text: label,
                style: TextStyle(fontSize: 14, color: p.subtle),
                children: [
                  if (detail != null) TextSpan(text: ' $detail', style: TextStyle(fontSize: 12, color: p.muted)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: valueColor ?? p.ink)),
        ],
      ),
    );
  }

  // ── Slabs ────────────────────────────────────────────────────────────────

  bool get _isResidential => widget.result.category == TariffCategory.ltA_Residential;

  bool get _showSlabs => widget.result.slabBreakdown.isNotEmpty && (_isResidential || widget.result.slabBreakdown.length > 1);

  Widget _buildSlabs(AppLocaleController locale) {
    final p = AppPalette.of(context);
    final r = widget.result;
    final bn = locale.isBangla;
    final notes = bn ? r.educationalNotesBn : r.educationalNotes;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(bn ? 'ধাপ অনুযায়ী এনার্জি চার্জ' : 'Energy charge by slab',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(height: 8),
          for (final row in r.slabBreakdown) ...[
            Builder(builder: (_) {
              final label = bn ? row.slabLabelBn : row.slabLabel;
              final String title;
              final String sub;
              final calc = '${locale.formatUnits(row.unitsInSlab)} × ${locale.formatCurrency(row.ratePerUnit)}';
              final slabs = widget.input.tariffPlan.energyRates;
              final range = row.slabIndex >= 1 && row.slabIndex <= slabs.length ? slabs[row.slabIndex - 1].label : '';
              if (_isResidential && !row.isLifeline) {
                title = bn ? '${_ordinal(row.slabIndex - 1, true)} ধাপ' : '${_ordinal(row.slabIndex - 1, false)} slab';
                sub = range.isEmpty ? calc : '${locale.formatDigits(range)} · $calc';
              } else {
                title = locale.formatDigits(label);
                sub = calc;
              }
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 34,
                      decoration: BoxDecoration(
                        color: row.isLifeline ? p.goodInk : p.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink)),
                          Text(sub, style: TextStyle(fontSize: 12, color: p.muted)),
                        ],
                      ),
                    ),
                    Text(
                      locale.formatCurrency(row.slabAmount),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(AppPalette.radiusInner)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final note in notes)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(Icons.info_outline_rounded, size: 15, color: p.muted),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(note, style: TextStyle(fontSize: 12, height: 1.45, color: p.subtle)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── What if ──────────────────────────────────────────────────────────────

  static const double _whatIfStep = 20;

  bool get _whatIfAvailable => !widget.input.isTimeOfUse && widget.result.units > _whatIfStep;

  int _slabIndex(double units) {
    final slabs = widget.input.tariffPlan.energyRates;
    for (var i = 0; i < slabs.length; i++) {
      final max = slabs[i].maxUnits;
      if (max == null || units <= max) return i;
    }
    return slabs.length - 1;
  }

  Widget _buildWhatIf(AppLocaleController locale) {
    final p = AppPalette.of(context);
    final bn = locale.isBangla;
    final r = widget.result;
    final calc = ElectricityBillCalculator.instance;
    final less = calc.calculate(widget.input.copyWith(units: r.units - _whatIfStep));
    final more = calc.calculate(widget.input.copyWith(units: r.units + _whatIfStep));
    final saved = r.estimatedTotal - less.estimatedTotal;
    final extra = more.estimatedTotal - r.estimatedTotal;
    final step = locale.formatDigits(_whatIfStep.toStringAsFixed(0));

    String moreNote = bn ? '${locale.formatCurrency(extra)} বেশি লাগবে' : '${locale.formatCurrency(extra)} more';
    if (_isResidential) {
      final before = _slabIndex(r.units), after = _slabIndex(more.units);
      if (after > before) {
        moreNote += bn ? ' · ${_ordinal(after, true)} ধাপ' : ' · ${_ordinal(after, false)} slab';
      }
    }

    Widget line(String title, String total, String note, Color bg, Color fg) {
      return Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppPalette.radiusInner)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 13, color: p.subtle)),
                  const SizedBox(height: 2),
                  Text(total, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                note,
                textAlign: TextAlign.end,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fg),
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(bn ? 'খরচ কমবেশি হলে' : 'If your usage changes',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
          line(
            bn ? '$step ইউনিট কম (${locale.formatUnits(less.units, includeUnitName: false)})' : '$step units less (${locale.formatUnits(less.units, includeUnitName: false)})',
            locale.formatCurrency(less.estimatedTotal),
            bn ? '${locale.formatCurrency(saved)} বাঁচবে' : '${locale.formatCurrency(saved)} saved',
            p.goodBg,
            p.goodInk,
          ),
          line(
            bn ? '$step ইউনিট বেশি (${locale.formatUnits(more.units, includeUnitName: false)})' : '$step units more (${locale.formatUnits(more.units, includeUnitName: false)})',
            locale.formatCurrency(more.estimatedTotal),
            moreNote,
            p.warnBg,
            p.warnInk,
          ),
        ],
      ),
    );
  }

  // ── Disclaimer ───────────────────────────────────────────────────────────

  Widget _buildDisclaimer(AppLocaleController locale) {
    final p = AppPalette.of(context);
    final bn = locale.isBangla;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DisclaimerScreen())),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          children: [
            Text(
              bn ? 'এটি আনুমানিক হিসাব, অফিসিয়াল বিল নয়।' : 'This is an estimate, not an official bill.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: p.muted),
            ),
            const SizedBox(height: 2),
            Text(
              bn ? 'রেটের সূত্র: বিইআরসি, জুন ২০২৬ ›' : 'Source: BERC retail tariff, June 2026 ›',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.accentInk),
            ),
          ],
        ),
      ),
    );
  }
}

class _Part {
  const _Part(this.label, this.detail, this.amount, this.color);
  final String label;
  final String? detail;
  final double amount;
  final Color color;
}
