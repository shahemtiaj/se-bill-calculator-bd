import 'bill_calculation.dart';

class BillHistoryItem {
  final String id;
  final DateTime date;
  final String monthLabel;
  final double units;
  final double sanctionedLoadKw;
  final MeterPhase meterPhase;
  final BillingType billingType;
  final double energyCharge;
  final double demandCharge;
  final double meterRent;
  final double vat;
  final double estimatedTotal;
  final double effectiveRate;
  final bool isLifelineApplied;
  final String categoryName;
  final String categoryNameBn;
  final String? distributorName;

  const BillHistoryItem({
    required this.id,
    required this.date,
    required this.monthLabel,
    required this.units,
    required this.sanctionedLoadKw,
    required this.meterPhase,
    required this.billingType,
    required this.energyCharge,
    required this.demandCharge,
    required this.meterRent,
    required this.vat,
    required this.estimatedTotal,
    required this.effectiveRate,
    required this.isLifelineApplied,
    this.categoryName = 'Residential LT-A',
    this.categoryNameBn = 'আবাসিক এলটি-এ',
    this.distributorName,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'monthLabel': monthLabel,
        'units': units,
        'sanctionedLoadKw': sanctionedLoadKw,
        'meterPhase': meterPhase.name,
        'billingType': billingType.name,
        'energyCharge': energyCharge,
        'demandCharge': demandCharge,
        'meterRent': meterRent,
        'vat': vat,
        'estimatedTotal': estimatedTotal,
        'effectiveRate': effectiveRate,
        'isLifelineApplied': isLifelineApplied,
        'categoryName': categoryName,
        'categoryNameBn': categoryNameBn,
        'distributorName': distributorName,
      };

  factory BillHistoryItem.fromJson(Map<String, dynamic> json) => BillHistoryItem(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        monthLabel: json['monthLabel'] as String,
        units: (json['units'] as num).toDouble(),
        sanctionedLoadKw: (json['sanctionedLoadKw'] as num).toDouble(),
        meterPhase: MeterPhase.values.byName(json['meterPhase'] as String),
        billingType: BillingType.values.byName(json['billingType'] as String),
        energyCharge: (json['energyCharge'] as num).toDouble(),
        demandCharge: (json['demandCharge'] as num).toDouble(),
        meterRent: (json['meterRent'] as num).toDouble(),
        vat: (json['vat'] as num).toDouble(),
        estimatedTotal: (json['estimatedTotal'] as num).toDouble(),
        effectiveRate: (json['effectiveRate'] as num).toDouble(),
        isLifelineApplied: json['isLifelineApplied'] as bool? ?? false,
        categoryName: json['categoryName'] as String? ?? 'Residential LT-A',
        categoryNameBn: json['categoryNameBn'] as String? ?? 'আবাসিক এলটি-এ',
        distributorName: json['distributorName'] as String?,
      );
}

class MonthComparisonData {
  final BillHistoryItem? currentMonth;
  final BillHistoryItem? previousMonth;
  final double billDifference;
  final double percentageChange;
  final double unitsDifference;

  const MonthComparisonData({
    this.currentMonth,
    this.previousMonth,
    this.billDifference = 0.0,
    this.percentageChange = 0.0,
    this.unitsDifference = 0.0,
  });

  bool get hasComparison => currentMonth != null && previousMonth != null;
  bool get isIncrease => billDifference > 0;
}
