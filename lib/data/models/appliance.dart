class ApplianceItem {
  final String id;
  final String name;
  final String nameBn;
  final String category;
  double wattage; // in Watts (editable)
  int quantity;
  double hoursPerDay; // daily runtime hours
  int daysPerMonth; // active days per month
  bool isEnabled;

  ApplianceItem({
    required this.id,
    required this.name,
    required this.nameBn,
    this.category = 'General',
    required this.wattage,
    this.quantity = 1,
    this.hoursPerDay = 4.0,
    this.daysPerMonth = 30,
    this.isEnabled = false,
  });

  /// Monthly energy consumption in kWh (units)
  double get monthlyKwh {
    if (!isEnabled || quantity <= 0) return 0.0;
    final totalWattHours = wattage * quantity * hoursPerDay * daysPerMonth;
    final kwh = totalWattHours / 1000.0;
    return (kwh * 100.0).roundToDouble() / 100.0;
  }

  ApplianceItem copyWith({
    String? id,
    String? name,
    String? nameBn,
    String? category,
    double? wattage,
    int? quantity,
    double? hoursPerDay,
    int? daysPerMonth,
    bool? isEnabled,
  }) {
    return ApplianceItem(
      id: id ?? this.id,
      name: name ?? this.name,
      nameBn: nameBn ?? this.nameBn,
      category: category ?? this.category,
      wattage: wattage ?? this.wattage,
      quantity: quantity ?? this.quantity,
      hoursPerDay: hoursPerDay ?? this.hoursPerDay,
      daysPerMonth: daysPerMonth ?? this.daysPerMonth,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameBn': nameBn,
        'category': category,
        'wattage': wattage,
        'quantity': quantity,
        'hoursPerDay': hoursPerDay,
        'daysPerMonth': daysPerMonth,
        'isEnabled': isEnabled,
      };

  factory ApplianceItem.fromJson(Map<String, dynamic> json) => ApplianceItem(
        id: json['id'] as String,
        name: json['name'] as String,
        nameBn: json['nameBn'] as String,
        category: json['category'] as String? ?? 'General',
        wattage: (json['wattage'] as num).toDouble(),
        quantity: json['quantity'] as int? ?? 1,
        hoursPerDay: (json['hoursPerDay'] as num?)?.toDouble() ?? 4.0,
        daysPerMonth: json['daysPerMonth'] as int? ?? 30,
        isEnabled: json['isEnabled'] as bool? ?? false,
      );
}
