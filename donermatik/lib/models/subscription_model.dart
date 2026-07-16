enum BillingPeriod { monthly, yearly }

class SubscriptionModel {
  final String id;
  final String name;
  final double price;
  final String icon;
  final BillingPeriod period;
  final DateTime? renewalDate;
  final bool isActive;
  final String note;

  SubscriptionModel({
    required this.id,
    required this.name,
    required this.price,
    required this.icon,
    this.period = BillingPeriod.monthly,
    this.renewalDate,
    this.isActive = true,
    this.note = '',
  });

  double get monthlyCost => period == BillingPeriod.yearly ? price / 12 : price;

  SubscriptionModel copyWith({
    String? name,
    double? price,
    String? icon,
    BillingPeriod? period,
    DateTime? renewalDate,
    bool? isActive,
    String? note,
  }) => SubscriptionModel(
    id: id,
    name: name ?? this.name,
    price: price ?? this.price,
    icon: icon ?? this.icon,
    period: period ?? this.period,
    renewalDate: renewalDate ?? this.renewalDate,
    isActive: isActive ?? this.isActive,
    note: note ?? this.note,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'price': price.toString(),
    'icon': icon,
    'period': period.name,
    'renewalDate': renewalDate?.toIso8601String(),
    'isActive': isActive,
    'note': note,
  };

  factory SubscriptionModel.fromMap(Map<String, dynamic> map) =>
      SubscriptionModel(
        id: '${map['id'] ?? DateTime.now().microsecondsSinceEpoch}',
        name: '${map['name'] ?? 'Abonelik'}',
        price: double.tryParse('${map['price']}') ?? 0,
        icon: '${map['icon'] ?? '📱'}',
        period: map['period'] == 'yearly'
            ? BillingPeriod.yearly
            : BillingPeriod.monthly,
        renewalDate: DateTime.tryParse('${map['renewalDate']}'),
        isActive:
            map['isActive'] == null ||
            map['isActive'] == true ||
            map['isActive'] == 'true',
        note: '${map['note'] ?? ''}',
      );
}
