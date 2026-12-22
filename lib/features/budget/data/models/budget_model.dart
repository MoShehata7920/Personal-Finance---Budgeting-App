import 'package:budget_master/features/category/data/models/category_model.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';

class BudgetModel {
  final double totalBudget;
  final double totalSpent;
  final double totalIncome;
  final List<CategoryBudget> categories;
  final List<TransactionModel> transactions;

  BudgetModel({
    required this.totalBudget,
    required this.totalSpent,
    this.totalIncome = 0.0,
    required this.categories,
    this.transactions = const [],
  });

  double get netBalance => totalIncome - totalSpent;
  double get remainingBudget => totalBudget - totalSpent;

  BudgetModel copyWith({
    double? totalBudget,
    double? totalSpent,
    double? totalIncome,
    List<CategoryBudget>? categories,
    List<TransactionModel>? transactions,
  }) {
    return BudgetModel(
      totalBudget: totalBudget ?? this.totalBudget,
      totalSpent: totalSpent ?? this.totalSpent,
      totalIncome: totalIncome ?? this.totalIncome,
      categories: categories ?? this.categories,
      transactions: transactions ?? this.transactions,
    );
  }

  Map<String, dynamic> toJson() => {
        'totalBudget': totalBudget,
        'totalSpent': totalSpent,
        'totalIncome': totalIncome,
        'categories': categories.map((c) => c.toJson()).toList(),
        'transactions': transactions.map((t) => t.toJson()).toList(),
      };

  factory BudgetModel.fromJson(Map<String, dynamic> json) => BudgetModel(
        totalBudget: (json['totalBudget'] as num?)?.toDouble() ?? 0.0,
        totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0.0,
        totalIncome: (json['totalIncome'] as num?)?.toDouble() ?? 0.0,
        categories: (json['categories'] as List?)
                ?.map((c) => CategoryBudget.fromJson(c))
                .toList() ??
            [],
        transactions: (json['transactions'] as List?)
                ?.map((t) => TransactionModel.fromJson(t))
                .toList() ??
            [],
      );
}
