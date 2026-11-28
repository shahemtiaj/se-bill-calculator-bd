import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bill_calculation.dart';
import '../models/bill_history_item.dart';

class HistoryRepository {
  static const String _kHistoryKey = 'se_bill_calculator_history_v1';
  static HistoryRepository? _instance;

  final SharedPreferences _prefs;

  HistoryRepository._(this._prefs);

  static Future<HistoryRepository> getInstance() async {
    if (_instance == null) {
      final prefs = await SharedPreferences.getInstance();
      _instance = HistoryRepository._(prefs);
    }
    return _instance!;
  }

  List<BillHistoryItem> getAllItems() {
    final rawList = _prefs.getStringList(_kHistoryKey) ?? [];
    final items = <BillHistoryItem>[];
    for (final raw in rawList) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        items.add(BillHistoryItem.fromJson(map));
      } catch (_) {
        // Skip malformed records
      }
    }
    // Sort descending by date
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<void> saveCalculation(BillCalculationResult result) async {
    final items = getAllItems();
    final now = result.calculationTime;
    final monthLabel = DateFormat('MMMM yyyy').format(now);

    final newItem = BillHistoryItem(
      id: '${now.millisecondsSinceEpoch}_${(items.length + 1)}',
      date: now,
      monthLabel: monthLabel,
      units: result.units,
      sanctionedLoadKw: result.sanctionedLoadKw,
      meterPhase: result.meterPhase,
      billingType: result.billingType,
      energyCharge: result.energyCharge,
      demandCharge: result.demandCharge,
      meterRent: result.meterRent,
      vat: result.vat,
      estimatedTotal: result.estimatedTotal,
      effectiveRate: result.effectiveRatePerUnit,
      isLifelineApplied: result.isLifelineApplied,
      categoryName: result.categoryName,
      categoryNameBn: result.categoryNameBn,
      distributorName: result.distributor?.shortName,
    );

    items.insert(0, newItem);
    final stringList = items.map((item) => jsonEncode(item.toJson())).toList();
    await _prefs.setStringList(_kHistoryKey, stringList);
  }

  Future<void> deleteItem(String id) async {
    final items = getAllItems().where((item) => item.id != id).toList();
    final stringList = items.map((item) => jsonEncode(item.toJson())).toList();
    await _prefs.setStringList(_kHistoryKey, stringList);
  }

  /// Puts back an item removed by [deleteItem] (the Undo action), keeping
  /// the list newest-first. Same storage format as every other write.
  Future<void> restoreItem(BillHistoryItem item) async {
    final items = getAllItems().where((i) => i.id != item.id).toList();
    var index = items.indexWhere((i) => i.date.isBefore(item.date));
    if (index < 0) index = items.length;
    items.insert(index, item);
    final stringList = items.map((i) => jsonEncode(i.toJson())).toList();
    await _prefs.setStringList(_kHistoryKey, stringList);
  }

  Future<void> clearAll() async {
    await _prefs.remove(_kHistoryKey);
  }

  MonthComparisonData getMonthlyComparison() {
    final items = getAllItems();
    if (items.isEmpty) {
      return const MonthComparisonData();
    }
    if (items.length == 1) {
      return MonthComparisonData(
        currentMonth: items.first,
        previousMonth: null,
      );
    }

    // Compare the latest calculation with the latest one from an earlier month.
    final current = items[0];
    final currentKey = current.date.year * 12 + current.date.month;
    BillHistoryItem? previous;
    for (final item in items.skip(1)) {
      if (item.date.year * 12 + item.date.month < currentKey) {
        previous = item;
        break;
      }
    }
    if (previous == null) {
      return MonthComparisonData(currentMonth: current, previousMonth: null);
    }
    final billDiff =
        ((current.estimatedTotal - previous.estimatedTotal) * 100.0).roundToDouble() / 100.0;
    final unitsDiff = current.units - previous.units;
    final percentageChange = previous.estimatedTotal > 0
        ? ((current.estimatedTotal - previous.estimatedTotal) / previous.estimatedTotal) * 100.0
        : 0.0;

    return MonthComparisonData(
      currentMonth: current,
      previousMonth: previous,
      billDifference: billDiff,
      percentageChange: (percentageChange * 10.0).roundToDouble() / 10.0,
      unitsDifference: unitsDiff,
    );
  }
}
