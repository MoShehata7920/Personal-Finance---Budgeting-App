import 'package:budget_master/features/budget/data/models/asset_model.dart';
import 'package:budget_master/features/budget/data/models/debt_model.dart';
import 'package:budget_master/features/budget/data/models/monthly_check_in_model.dart';
import 'package:budget_master/features/budget/data/models/savings_goal_model.dart';
import 'package:budget_master/features/category/data/models/category_model.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';

class BudgetModel {
  final double totalBudget;
  final double totalSpent;
  final double totalIncome;
  final List<CategoryBudget> categories;
  final List<TransactionModel> transactions;
  final List<SavingsGoalModel> savingsGoals;
  final List<AssetModel> assets;
  final List<DebtModel> debts;
  final Map<String, MonthlyCheckInModel> monthlyCheckIns;
  final String currencyCode;

  BudgetModel({
    required this.totalBudget,
    required this.totalSpent,
    this.totalIncome = 0.0,
    required this.categories,
    this.transactions = const [],
    this.savingsGoals = const [],
    this.assets = const [],
    this.debts = const [],
    this.monthlyCheckIns = const {},
    this.currencyCode = 'USD',
  });

  double get netBalance => totalIncome - totalSpent;
  double get remainingBudget => totalBudget - totalSpent;
  double get totalSavedInGoals =>
      savingsGoals.fold<double>(0.0, (sum, g) => sum + g.savedAmount);
  double get totalAssetsValue =>
      assets.fold<double>(0.0, (sum, a) => sum + a.totalValue);
  double get totalOwedToMe => debts
      .where((d) => d.isOwedToMe && !d.isSettled)
      .fold<double>(0.0, (sum, d) => sum + d.remainingAmount);
  double get totalIOwe => debts
      .where((d) => d.isIOwe && !d.isSettled)
      .fold<double>(0.0, (sum, d) => sum + d.remainingAmount);
  double get netDebtPosition => totalOwedToMe - totalIOwe;
  int get activeDebtsCount => debts.where((d) => !d.isSettled).length;

  MonthlyCheckInModel? checkInForMonth(DateTime month) {
    return monthlyCheckIns[MonthlyCheckInModel.keyForMonth(month)];
  }

  /// Total money available in [month]:
  /// Starting money + carried-over money from previous month + income added in [month].
  double availableFundsForMonth(DateTime month) {
    final checkIn = checkInForMonth(month);
    final start = checkIn?.startingAmount ?? 0.0;
    final carried = checkIn?.carriedOverAmount ?? 0.0;
    return start + carried + incomeForMonth(month);
  }

  /// Total money converted from [month]'s cash into valuable assets (e.g., Gold).
  double convertedToAssetsForMonth(DateTime month) {
    final key = MonthlyCheckInModel.keyForMonth(month);
    return assets
        .where((a) => a.convertedFromMonthKey == key)
        .fold<double>(0.0, (sum, a) => sum + a.totalValue);
  }

  /// Remaining balance from the previous calendar month that can be carried over.
  double previousMonthRemaining(DateTime month) {
    final prevMonth = DateTime(month.year, month.month - 1);
    return currentMonthBalance(prevMonth);
  }

  /// Effective end-of-month target goal after subtracting money converted into assets.
  /// Example: Start 20k, Target 15k, Converted 10k to Gold => Effective Target = 5k.
  double? effectiveTargetForMonth(DateTime month) {
    final rawTarget = checkInForMonth(month)?.targetEndAmount;
    if (rawTarget == null || rawTarget <= 0) return null;
    final converted = convertedToAssetsForMonth(month);
    return (rawTarget - converted).clamp(0.0, double.infinity);
  }

  List<TransactionModel> incomesForMonth(DateTime month) {
    final list = transactionsForMonth(month).where((t) => t.isIncome).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// Live estimated cash balance for [month]:
  /// - If the user recorded an actual end-of-month balance, returns that.
  /// - Otherwise returns `availableFundsForMonth(month) - spentForMonth(month) - convertedToAssetsForMonth(month)`.
  double currentMonthBalance(DateTime month) {
    final checkIn = checkInForMonth(month);
    if (checkIn?.endingAmount != null) {
      return checkIn!.endingAmount!;
    }
    return availableFundsForMonth(month) -
        spentForMonth(month) -
        convertedToAssetsForMonth(month);
  }

  /// Total net worth combining the selected month's liquid balance + all assets.
  double totalNetWorthForMonth(DateTime month) {
    return currentMonthBalance(month) + totalAssetsValue;
  }

  /// Progress (0.0..1.0) toward the month's effective end-of-month goal.
  double monthGoalProgress(DateTime month) {
    final target = effectiveTargetForMonth(month);
    if (target == null) return 0.0;
    if (target <= 0) return 1.0;
    final current = currentMonthBalance(month);
    return (current / target).clamp(0.0, 1.0);
  }

  /// Difference between current/ending balance and the effective end-of-month goal.
  /// Positive means ahead of goal; negative means below goal.
  double? monthGoalDelta(DateTime month) {
    final target = effectiveTargetForMonth(month);
    if (target == null) return null;
    return currentMonthBalance(month) - target;
  }

  List<TransactionModel> transactionsForMonth(DateTime month) {
    return transactions
        .where((t) => t.date.year == month.year && t.date.month == month.month)
        .toList();
  }

  double spentForMonth(DateTime month) {
    return transactionsForMonth(month)
        .where((t) => t.isExpense)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  double incomeForMonth(DateTime month) {
    return transactionsForMonth(month)
        .where((t) => t.isIncome)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  double netBalanceForMonth(DateTime month) {
    return incomeForMonth(month) - spentForMonth(month);
  }

  double remainingBudgetForMonth(DateTime month) {
    return availableFundsForMonth(month) -
        spentForMonth(month) -
        convertedToAssetsForMonth(month);
  }

  double categorySpentForMonth(String categoryName, DateTime month) {
    return transactionsForMonth(month)
        .where((t) => t.isExpense && t.categoryName == categoryName)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  Map<String, double> spendingByCategoryForMonth(DateTime month) {
    final Map<String, double> map = {};
    for (final t in transactionsForMonth(month)) {
      if (t.isExpense) {
        map[t.categoryName] = (map[t.categoryName] ?? 0.0) + t.amount;
      }
    }
    return map;
  }

  Map<String, double> assetsByType() {
    final Map<String, double> map = {};
    for (final a in assets) {
      map[a.assetType] = (map[a.assetType] ?? 0.0) + a.totalValue;
    }
    return map;
  }

  List<MapEntry<DateTime, double>> last7DaysExpenses({DateTime? referenceDate}) {
    final ref = referenceDate ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final List<MapEntry<DateTime, double>> result = [];

    for (int i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final sum = transactions
          .where((t) =>
              t.isExpense &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold<double>(0.0, (acc, t) => acc + t.amount);
      result.add(MapEntry(day, sum));
    }
    return result;
  }

  List<MapEntry<DateTime, double>> dailyExpensesForMonth(DateTime month) {
    final int daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final List<MapEntry<DateTime, double>> result = [];

    for (int d = 1; d <= daysInMonth; d++) {
      final day = DateTime(month.year, month.month, d);
      final sum = transactions
          .where((t) =>
              t.isExpense &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold<double>(0.0, (acc, t) => acc + t.amount);
      result.add(MapEntry(day, sum));
    }
    return result;
  }

  double dailyAverageSpend(DateTime month, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final spent = spentForMonth(month);
    if (spent <= 0) return 0.0;

    final int daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final int elapsedDays =
        (month.year == current.year && month.month == current.month)
            ? current.day.clamp(1, daysInMonth)
            : daysInMonth;

    return spent / elapsedDays;
  }

  double safeDailySpendRemaining(DateTime month, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final funds = availableFundsForMonth(month);
    if (funds <= 0) return 0.0;
    final remaining = remainingBudgetForMonth(month);
    if (remaining <= 0) return 0.0;

    final int daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    int daysLeft;
    if (month.year == current.year && month.month == current.month) {
      daysLeft = (daysInMonth - current.day + 1).clamp(1, daysInMonth);
    } else {
      daysLeft = daysInMonth;
    }
    return remaining / daysLeft;
  }

  double savingsRateForMonth(DateTime month) {
    final income = incomeForMonth(month);
    if (income <= 0) return 0.0;
    final net = income - spentForMonth(month);
    return (net / income).clamp(-1.0, 1.0);
  }

  CategoryBudget? findCategory(String name) {
    for (final c in categories) {
      if (c.name == name) return c;
    }
    return null;
  }

  BudgetModel copyWith({
    double? totalBudget,
    double? totalSpent,
    double? totalIncome,
    List<CategoryBudget>? categories,
    List<TransactionModel>? transactions,
    List<SavingsGoalModel>? savingsGoals,
    List<AssetModel>? assets,
    List<DebtModel>? debts,
    Map<String, MonthlyCheckInModel>? monthlyCheckIns,
    String? currencyCode,
  }) {
    return BudgetModel(
      totalBudget: totalBudget ?? this.totalBudget,
      totalSpent: totalSpent ?? this.totalSpent,
      totalIncome: totalIncome ?? this.totalIncome,
      categories: categories ?? this.categories,
      transactions: transactions ?? this.transactions,
      savingsGoals: savingsGoals ?? this.savingsGoals,
      assets: assets ?? this.assets,
      debts: debts ?? this.debts,
      monthlyCheckIns: monthlyCheckIns ?? this.monthlyCheckIns,
      currencyCode: currencyCode ?? this.currencyCode,
    );
  }

  Map<String, dynamic> toJson() => {
        'totalBudget': totalBudget,
        'totalSpent': totalSpent,
        'totalIncome': totalIncome,
        'categories': categories.map((c) => c.toJson()).toList(),
        'transactions': transactions.map((t) => t.toJson()).toList(),
        'savingsGoals': savingsGoals.map((g) => g.toJson()).toList(),
        'assets': assets.map((a) => a.toJson()).toList(),
        'debts': debts.map((d) => d.toJson()).toList(),
        'monthlyCheckIns': monthlyCheckIns.map(
          (k, v) => MapEntry(k, v.toJson()),
        ),
        'currencyCode': currencyCode,
      };

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    final rawCheckIns = json['monthlyCheckIns'];
    final Map<String, MonthlyCheckInModel> parsedCheckIns = {};
    if (rawCheckIns is Map) {
      rawCheckIns.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          parsedCheckIns[key.toString()] = MonthlyCheckInModel.fromJson(value);
        } else if (value is Map) {
          parsedCheckIns[key.toString()] = MonthlyCheckInModel.fromJson(
            Map<String, dynamic>.from(value),
          );
        }
      });
    }

    return BudgetModel(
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
      savingsGoals: (json['savingsGoals'] as List?)
              ?.map((g) => SavingsGoalModel.fromJson(g))
              .toList() ??
          [],
      assets: (json['assets'] as List?)
              ?.map((a) => AssetModel.fromJson(a))
              .toList() ??
          [],
      debts: (json['debts'] as List?)
              ?.map((d) => DebtModel.fromJson(d))
              .toList() ??
          [],
      monthlyCheckIns: parsedCheckIns,
      currencyCode: (json['currencyCode'] as String?) ?? 'USD',
    );
  }
}
