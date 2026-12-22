enum DebtDirection {
  owedToMe, // Someone owes me money
  iOwe, // I owe someone money
}

class DebtModel {
  final String id;
  final String personName;
  final double amount;
  final double paidAmount;
  final DebtDirection direction;
  final DateTime createdDate;
  final DateTime? dueDate;
  final String? note;

  const DebtModel({
    required this.id,
    required this.personName,
    required this.amount,
    this.paidAmount = 0.0,
    required this.direction,
    required this.createdDate,
    this.dueDate,
    this.note,
  });

  bool get isOwedToMe => direction == DebtDirection.owedToMe;
  bool get isIOwe => direction == DebtDirection.iOwe;

  double get remainingAmount =>
      (amount - paidAmount).clamp(0.0, double.infinity);

  bool get isSettled => remainingAmount <= 0.009;

  double get progress =>
      amount > 0 ? (paidAmount / amount).clamp(0.0, 1.0) : 1.0;

  bool get isOverdue {
    if (isSettled || dueDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return due.isBefore(today);
  }

  DebtModel copyWith({
    String? id,
    String? personName,
    double? amount,
    double? paidAmount,
    DebtDirection? direction,
    DateTime? createdDate,
    DateTime? dueDate,
    bool clearDueDate = false,
    String? note,
    bool clearNote = false,
  }) {
    return DebtModel(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      direction: direction ?? this.direction,
      createdDate: createdDate ?? this.createdDate,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      note: clearNote ? null : (note ?? this.note),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'personName': personName,
        'amount': amount,
        'paidAmount': paidAmount,
        'direction': direction.name,
        'createdDate': createdDate.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'note': note,
      };

  factory DebtModel.fromJson(Map<String, dynamic> json) {
    final parsedDirection = DebtDirection.values.firstWhere(
      (e) => e.name == json['direction'],
      orElse: () => DebtDirection.iOwe,
    );

    return DebtModel(
      id: json['id'] ?? '',
      personName: json['personName'] ?? 'Person',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
      direction: parsedDirection,
      createdDate: json['createdDate'] != null
          ? (DateTime.tryParse(json['createdDate']) ?? DateTime.now())
          : DateTime.now(),
      dueDate:
          json['dueDate'] != null ? DateTime.tryParse(json['dueDate']) : null,
      note: json['note'],
    );
  }
}
