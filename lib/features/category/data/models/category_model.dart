import 'package:flutter/material.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/icons_manager.dart';

class CategoryBudget {
  final String name;
  final double totalAmount;
  final double spentAmount;
  final int iconIndex;
  final int colorIndex;
  final bool isIncomeCategory;

  CategoryBudget({
    required this.name,
    required this.totalAmount,
    required this.spentAmount,
    required this.iconIndex,
    this.colorIndex = 0,
    this.isIncomeCategory = false,
  });

  IconData get icon => AppIcons
      .categoriesIcons[iconIndex.clamp(0, AppIcons.categoriesIcons.length - 1)];

  Color get color => ColorManager.categoryColorAt(colorIndex);

  CategoryBudget copyWith({
    String? name,
    int? iconIndex,
    int? colorIndex,
    double? totalAmount,
    double? spentAmount,
    bool? isIncomeCategory,
  }) {
    return CategoryBudget(
      name: name ?? this.name,
      iconIndex: iconIndex ?? this.iconIndex,
      colorIndex: colorIndex ?? this.colorIndex,
      totalAmount: totalAmount ?? this.totalAmount,
      spentAmount: spentAmount ?? this.spentAmount,
      isIncomeCategory: isIncomeCategory ?? this.isIncomeCategory,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'totalAmount': totalAmount,
        'spentAmount': spentAmount,
        'iconIndex': iconIndex,
        'colorIndex': colorIndex,
        'isIncomeCategory': isIncomeCategory,
      };

  factory CategoryBudget.fromJson(Map<String, dynamic> json) {
    final dynamic idx = json['iconIndex'];
    final dynamic code = json['iconCode'];

    int resolvedIndex;
    if (idx is int) {
      resolvedIndex = idx.clamp(0, AppIcons.categoriesIcons.length - 1);
    } else if (code is int) {
      resolvedIndex = AppIcons.categoriesIcons
          .indexWhere((iconData) => iconData.codePoint == code);
      if (resolvedIndex == -1) {
        resolvedIndex = 0;
      }
    } else {
      resolvedIndex = 0;
    }

    final int resolvedColor = (json['colorIndex'] is int)
        ? json['colorIndex'] as int
        : (resolvedIndex % ColorManager.categoryPalette.length);

    return CategoryBudget(
      name: json['name'] ?? 'Other',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      spentAmount: (json['spentAmount'] as num?)?.toDouble() ?? 0.0,
      iconIndex: resolvedIndex,
      colorIndex: resolvedColor,
      isIncomeCategory: json['isIncomeCategory'] == true,
    );
  }

  static List<CategoryBudget> defaultCategories() {
    return [
      CategoryBudget(
        name: 'Food & Dining',
        totalAmount: 400,
        spentAmount: 0,
        iconIndex: 11, // restaurant
        colorIndex: 1,
      ),
      CategoryBudget(
        name: 'Groceries',
        totalAmount: 350,
        spentAmount: 0,
        iconIndex: 0, // shopping_cart
        colorIndex: 0,
      ),
      CategoryBudget(
        name: 'Transport',
        totalAmount: 150,
        spentAmount: 0,
        iconIndex: 2, // directions_car
        colorIndex: 4,
      ),
      CategoryBudget(
        name: 'Bills & Home',
        totalAmount: 800,
        spentAmount: 0,
        iconIndex: 3, // home
        colorIndex: 2,
      ),
      CategoryBudget(
        name: 'Shopping',
        totalAmount: 200,
        spentAmount: 0,
        iconIndex: 20, // shopping_bag
        colorIndex: 8,
      ),
      CategoryBudget(
        name: 'Entertainment',
        totalAmount: 120,
        spentAmount: 0,
        iconIndex: 6, // movie
        colorIndex: 5,
      ),
      CategoryBudget(
        name: 'Health',
        totalAmount: 150,
        spentAmount: 0,
        iconIndex: 5, // medical_services
        colorIndex: 3,
      ),
      CategoryBudget(
        name: 'Salary',
        totalAmount: 0,
        spentAmount: 0,
        iconIndex: 26, // account_balance
        colorIndex: 6,
        isIncomeCategory: true,
      ),
      CategoryBudget(
        name: 'Freelance',
        totalAmount: 0,
        spentAmount: 0,
        iconIndex: 15, // work
        colorIndex: 9,
        isIncomeCategory: true,
      ),
    ];
  }
}
