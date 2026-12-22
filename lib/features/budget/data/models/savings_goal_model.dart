import 'package:flutter/material.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/icons_manager.dart';

class SavingsGoalModel {
  final String id;
  final String name;
  final double targetAmount;
  final double savedAmount;
  final int iconIndex;
  final int colorIndex;
  final DateTime? targetDate;

  const SavingsGoalModel({
    required this.id,
    required this.name,
    required this.targetAmount,
    this.savedAmount = 0.0,
    this.iconIndex = 26,
    this.colorIndex = 2,
    this.targetDate,
  });

  double get progress =>
      targetAmount > 0 ? (savedAmount / targetAmount).clamp(0.0, 1.0) : 0.0;

  double get remainingAmount =>
      (targetAmount - savedAmount).clamp(0.0, double.infinity);

  bool get isCompleted => targetAmount > 0 && savedAmount >= targetAmount;

  IconData get icon => AppIcons
      .categoriesIcons[iconIndex.clamp(0, AppIcons.categoriesIcons.length - 1)];

  Color get color => ColorManager.categoryColorAt(colorIndex);

  SavingsGoalModel copyWith({
    String? id,
    String? name,
    double? targetAmount,
    double? savedAmount,
    int? iconIndex,
    int? colorIndex,
    DateTime? targetDate,
    bool clearTargetDate = false,
  }) {
    return SavingsGoalModel(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      iconIndex: iconIndex ?? this.iconIndex,
      colorIndex: colorIndex ?? this.colorIndex,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'iconIndex': iconIndex,
        'colorIndex': colorIndex,
        'targetDate': targetDate?.toIso8601String(),
      };

  factory SavingsGoalModel.fromJson(Map<String, dynamic> json) {
    return SavingsGoalModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Goal',
      targetAmount: (json['targetAmount'] as num?)?.toDouble() ?? 0.0,
      savedAmount: (json['savedAmount'] as num?)?.toDouble() ?? 0.0,
      iconIndex: (json['iconIndex'] as int?) ?? 26,
      colorIndex: (json['colorIndex'] as int?) ?? 2,
      targetDate: json['targetDate'] != null
          ? DateTime.tryParse(json['targetDate'])
          : null,
    );
  }
}
