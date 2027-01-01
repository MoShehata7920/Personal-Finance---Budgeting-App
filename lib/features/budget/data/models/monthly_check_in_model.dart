class MonthlyCheckInModel {
  final String monthKey; // Format: YYYY-MM
  final double? startingAmount;
  final DateTime? startDate;
  final double? carriedOverAmount;
  final String? carriedOverFromMonth; // e.g. '2026-12'
  final double? targetEndAmount;
  final double? endingAmount;
  final DateTime? endDate;
  final String? note;

  const MonthlyCheckInModel({
    required this.monthKey,
    this.startingAmount,
    this.startDate,
    this.carriedOverAmount,
    this.carriedOverFromMonth,
    this.targetEndAmount,
    this.endingAmount,
    this.endDate,
    this.note,
  });

  static String keyForMonth(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    return '${date.year}-$m';
  }

  bool get hasStartingBalance => startingAmount != null;
  bool get hasCarriedOver =>
      carriedOverAmount != null && carriedOverAmount! > 0;
  bool get hasTargetGoal => targetEndAmount != null && targetEndAmount! > 0;
  bool get hasEndingBalance => endingAmount != null;

  MonthlyCheckInModel copyWith({
    String? monthKey,
    double? startingAmount,
    bool clearStartingAmount = false,
    DateTime? startDate,
    bool clearStartDate = false,
    double? carriedOverAmount,
    bool clearCarriedOver = false,
    String? carriedOverFromMonth,
    double? targetEndAmount,
    bool clearTargetEndAmount = false,
    double? endingAmount,
    bool clearEndingAmount = false,
    DateTime? endDate,
    bool clearEndDate = false,
    String? note,
    bool clearNote = false,
  }) {
    return MonthlyCheckInModel(
      monthKey: monthKey ?? this.monthKey,
      startingAmount: clearStartingAmount
          ? null
          : (startingAmount ?? this.startingAmount),
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      carriedOverAmount: clearCarriedOver
          ? null
          : (carriedOverAmount ?? this.carriedOverAmount),
      carriedOverFromMonth: clearCarriedOver
          ? null
          : (carriedOverFromMonth ?? this.carriedOverFromMonth),
      targetEndAmount: clearTargetEndAmount
          ? null
          : (targetEndAmount ?? this.targetEndAmount),
      endingAmount:
          clearEndingAmount ? null : (endingAmount ?? this.endingAmount),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      note: clearNote ? null : (note ?? this.note),
    );
  }

  Map<String, dynamic> toJson() => {
        'monthKey': monthKey,
        'startingAmount': startingAmount,
        'startDate': startDate?.toIso8601String(),
        'carriedOverAmount': carriedOverAmount,
        'carriedOverFromMonth': carriedOverFromMonth,
        'targetEndAmount': targetEndAmount,
        'endingAmount': endingAmount,
        'endDate': endDate?.toIso8601String(),
        'note': note,
      };

  factory MonthlyCheckInModel.fromJson(Map<String, dynamic> json) {
    return MonthlyCheckInModel(
      monthKey: json['monthKey'] ?? keyForMonth(DateTime.now()),
      startingAmount: (json['startingAmount'] as num?)?.toDouble(),
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'])
          : null,
      carriedOverAmount: (json['carriedOverAmount'] as num?)?.toDouble(),
      carriedOverFromMonth: json['carriedOverFromMonth'] as String?,
      targetEndAmount: (json['targetEndAmount'] as num?)?.toDouble(),
      endingAmount: (json['endingAmount'] as num?)?.toDouble(),
      endDate:
          json['endDate'] != null ? DateTime.tryParse(json['endDate']) : null,
      note: json['note'],
    );
  }
}
