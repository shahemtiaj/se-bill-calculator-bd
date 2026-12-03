import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_locale.dart';
import '../../core/localization/month_names.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/bill_calculation.dart';
import '../../data/models/bill_history_item.dart';
import '../../data/models/distributor_company.dart';
import '../../data/repositories/history_repository.dart';
import '../../data/repositories/tariff_repository.dart';
import '../../domain/calculators/electricity_bill_calculator.dart';
import '../widgets/ui/app_ui.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  List<BillHistoryItem> _items = [];
  MonthComparisonData _comparison = const MonthComparisonData();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  /// Re-reads saved bills; called when the History tab is opened.
  Future<void> reload() => _loadHistory();

  Future<void> _loadHistory() async {
    final repo = await HistoryRepository.getInstance();
    if (!mounted) return;
    setState(() {
      _items = repo.getAllItems();
      _comparison = repo.getMonthlyComparison();
      _isLoading = false;
    });
  }

  Future<void> _deleteWithUndo(BillHistoryItem item) async {
    final locale = AppLocaleScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _items = _items.where((i) => i.id != item.id).toList());
    final repo = await HistoryRepository.getInstance();
    await repo.deleteItem(item.id);
    await _loadHistory();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(locale.isBangla ? 'হিসাবটা মুছে ফেলা হয়েছে' : 'Calculation deleted'),
          action: SnackBarAction(
            label: locale.isBangla ? 'ফিরিয়ে আনুন' : 'Undo',
            onPressed: () async {
              await repo.restoreItem(item);
              await _loadHistory();
            },
          ),
        ),
      );
  }

  Future<void> _confirmClearAll() async {
    final locale = AppLocaleScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(locale.tr('clear_all_history')),
        content: Text(locale.tr('confirm_delete')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(locale.isBangla ? 'বাতিল' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(locale.isBangla ? 'মুছে ফেলুন' : 'Delete all'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final repo = await HistoryRepository.getInstance();
      await repo.clearAll();
      await _loadHistory();
    }
  }

  void _openDetails(BillHistoryItem item) {
    // Saved items point to their plan by name; plan names never change.
    final allPlans = TariffRepository.instance.getAllPlans();
    final plan = allPlans.firstWhere(
      (p) => p.name == item.categoryName || p.nameBn == item.categoryNameBn,
      orElse: () => TariffRepository.instance.getActiveResidentialTariff(),
    );

    DistributorCompany? distributor;
    if (item.distributorName != null) {
      for (final d in DistributorCompany.distributors) {
        if (d.shortName == item.distributorName) {
          distributor = d;
          break;
        }
      }
    }

    final input = BillCalculationInput(
      units: item.units,
      sanctionedLoadKw: item.sanctionedLoadKw,
      meterPhase: item.meterPhase,
      billingType: item.billingType,
      tariffPlan: plan,
      distributor: distributor,
    );
    final result = ElectricityBillCalculator.instance.calculate(input);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResultScreen(input: input, result: result)),
    );
  }

  /// Latest saved bill of each of the last (up to) three calendar months, oldest first.
  List<BillHistoryItem> _recentMonths() {
    final seen = <int>{};
    final picked = <BillHistoryItem>[];
    for (final item in _items) {
      final key = item.date.year * 12 + item.date.month;
      if (seen.add(key)) picked.add(item);
      if (picked.length == 3) break;
    }
    return picked.reversed.toList();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        edgeOffset: 120,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            AppLargeTitleBar(
              title: locale.tr('tab_history'),
              actions: [
                if (_items.isNotEmpty)
                  IconButton(
                    tooltip: locale.tr('clear_all_history'),
                    icon: const Icon(Icons.delete_sweep_outlined),
                    onPressed: _confirmClearAll,
                  ),
                const SizedBox(width: 4),
              ],
            ),
            if (_isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_items.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: _EmptyState(locale: locale))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList.list(
                  children: [
                    if (_comparison.hasComparison) ...[
                      _ComparisonCard(
                        comparison: _comparison,
                        months: _recentMonths(),
                        locale: locale,
                      ),
                      const SizedBox(height: 12),
                    ],
                    AppSectionLabel(locale.isBangla ? 'রাখা হিসাব' : 'Saved calculations'),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < _items.length; i++) ...[
                            if (i > 0) const Divider(height: 1, indent: 16),
                            _HistoryRow(
                              item: _items[i],
                              locale: locale,
                              onTap: () => _openDetails(_items[i]),
                              onDelete: () => _deleteWithUndo(_items[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                      child: Text(
                        locale.isBangla ? 'মুছতে চাইলে বাঁ দিকে সরান।' : 'Swipe left to delete.',
                        style: TextStyle(fontSize: 12, color: AppPalette.of(context).muted),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.locale});
  final AppLocaleController locale;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 80),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(color: p.accentSoft, shape: BoxShape.circle),
            child: Icon(Icons.receipt_long_rounded, size: 38, color: p.accentInk),
          ),
          const SizedBox(height: 20),
          Text(
            locale.tr('history_empty_title'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink),
          ),
          const SizedBox(height: 8),
          Text(
            locale.tr('history_empty_subtitle'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.45, color: p.muted),
          ),
        ],
      ),
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({required this.comparison, required this.months, required this.locale});

  final MonthComparisonData comparison;
  final List<BillHistoryItem> months;
  final AppLocaleController locale;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final bn = locale.isBangla;
    final current = comparison.currentMonth!;
    final previous = comparison.previousMonth!;
    final up = comparison.isIncrease;
    final pillBg = up ? p.warnBg : p.goodBg;
    final pillFg = up ? p.warnInk : p.goodInk;
    final curName = MonthNames.of(current.date.month, bangla: bn);
    final prevName = MonthNames.of(previous.date.month, bangla: bn);
    final prevOf = MonthNames.possessiveBn(previous.date.month);
    final unitsDiff = comparison.unitsDifference;
    final unitsText = locale.formatDigits(unitsDiff.abs().toStringAsFixed(unitsDiff % 1 == 0 ? 0 : 1));

    String sentence;
    if (unitsDiff == 0) {
      sentence = bn ? '$prevOf সমান ইউনিট খরচ হয়েছে।' : 'Same units as $prevName.';
    } else if (unitsDiff > 0) {
      sentence = bn ? '$prevOf চেয়ে $unitsText ইউনিট বেশি খরচ হয়েছে।' : '$unitsText more units than $prevName.';
    } else {
      sentence = bn ? '$prevOf চেয়ে $unitsText ইউনিট কম খরচ হয়েছে।' : '$unitsText fewer units than $prevName.';
    }

    final maxTotal = months.fold<double>(0, (m, i) => i.estimatedTotal > m ? i.estimatedTotal : m);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  bn ? '$curName বনাম $prevName' : '$curName vs $prevName',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink),
                ),
              ),
              AppPill(
                icon: up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                label:
                    '${locale.formatCurrency(comparison.billDifference.abs())} · ${locale.formatDigits(comparison.percentageChange.abs().toStringAsFixed(1))}%',
                background: pillBg,
                foreground: pillFg,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < months.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: _MonthBar(
                        label: MonthNames.of(months[i].date.month, bangla: bn),
                        value: locale.formatCurrency(months[i].estimatedTotal, showDecimals: false),
                        fraction: maxTotal > 0 ? months[i].estimatedTotal / maxTotal : 0,
                        highlight: i == months.length - 1,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(sentence, style: TextStyle(fontSize: 13, height: 1.45, color: p.subtle)),
        ],
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({required this.label, required this.value, required this.fraction, required this.highlight});

  final String label;
  final String value;
  final double fraction;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Semantics(
      label: '$label $value',
      excludeSemantics: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
              color: highlight ? p.ink : p.muted,
            ),
          ),
          const SizedBox(height: 6),
          Flexible(
            child: FractionallySizedBox(
              heightFactor: fraction.clamp(0.08, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: highlight ? p.accent : p.accentMid,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.fade,
            softWrap: false,
            style: TextStyle(fontSize: 12, color: highlight ? p.ink : p.muted),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.item, required this.locale, required this.onTap, required this.onDelete});

  final BillHistoryItem item;
  final AppLocaleController locale;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final bn = locale.isBangla;
    final d = item.date;
    final dateText = bn
        ? '${locale.formatDigits('${d.day}')} ${MonthNames.of(d.month, bangla: true)} ${locale.formatDigits('${d.year}')}'
        : '${d.day} ${MonthNames.short(d.month, bangla: false)} ${d.year}';
    final meta = [
      locale.formatUnits(item.units),
      bn ? item.categoryNameBn : item.categoryName,
      if (item.distributorName != null) item.distributorName!,
    ].join(' · ');

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        color: AppColors.error,
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delete_outline_rounded, color: Colors.white),
            const SizedBox(width: 6),
            Text(bn ? 'মুছুন' : 'Delete', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dateText, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink)),
                    const SizedBox(height: 2),
                    Text(meta, style: TextStyle(fontSize: 12, height: 1.35, color: p.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                locale.formatCurrency(item.estimatedTotal),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink),
              ),
              Icon(Icons.chevron_right_rounded, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}
