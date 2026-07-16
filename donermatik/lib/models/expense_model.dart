class ExpenseModel {
  final String id;
  final String name;
  final double amount;
  final DateTime date;
  final String categoryId;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool recurring;

  ExpenseModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.date,
    required this.categoryId,
    this.note = '',
    DateTime? createdAt,
    DateTime? updatedAt,
    this.recurring = false,
  }) : createdAt = createdAt ?? date,
       updatedAt = updatedAt ?? createdAt ?? date;

  ExpenseModel copyWith({
    String? name,
    double? amount,
    DateTime? date,
    String? categoryId,
    String? note,
    bool? recurring,
  }) => ExpenseModel(
    id: id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    categoryId: categoryId ?? this.categoryId,
    note: note ?? this.note,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
    recurring: recurring ?? this.recurring,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'amount': amount.toString(),
    'date': date.toIso8601String(),
    'categoryId': categoryId,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'recurring': recurring,
  };

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    final date = DateTime.tryParse('${map['date']}') ?? DateTime.now();
    return ExpenseModel(
      id: '${map['id'] ?? date.microsecondsSinceEpoch}',
      name: '${map['name'] ?? 'Harcama'}',
      amount: double.tryParse('${map['amount']}') ?? 0,
      date: date,
      categoryId: '${map['categoryId'] ?? 'other'}',
      note: '${map['note'] ?? ''}',
      createdAt: DateTime.tryParse('${map['createdAt']}') ?? date,
      updatedAt: DateTime.tryParse('${map['updatedAt']}') ?? date,
      recurring: map['recurring'] == true || map['recurring'] == 'true',
    );
  }
}
