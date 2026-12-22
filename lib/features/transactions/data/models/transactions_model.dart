enum TransactionType {
  expense,
  income,
}

class TransactionModel {
  final String id;
  final String categoryName;
  final double amount;
  final DateTime date;
  final String? note;
  final TransactionType type;
  final String paymentMethod;

  static const List<String> paymentMethods = [
    'Card',
    'Cash',
    'Bank',
    'Wallet',
  ];

  TransactionModel({
    required this.id,
    required this.categoryName,
    required this.amount,
    required this.date,
    this.note,
    this.type = TransactionType.expense,
    this.paymentMethod = 'Card',
  });

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;

  TransactionModel copyWith({
    String? id,
    String? categoryName,
    double? amount,
    DateTime? date,
    String? note,
    TransactionType? type,
    String? paymentMethod,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      categoryName: categoryName ?? this.categoryName,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      type: type ?? this.type,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryName': categoryName,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
        'type': type.name,
        'paymentMethod': paymentMethod,
      };

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    TransactionType parsedType = TransactionType.expense;
    if (json['type'] != null) {
      parsedType = TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      );
    }

    return TransactionModel(
      id: json['id'] ?? '',
      categoryName: json['categoryName'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date:
          json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      note: json['note'],
      type: parsedType,
      paymentMethod: json['paymentMethod'] ?? 'Card',
    );
  }
}
