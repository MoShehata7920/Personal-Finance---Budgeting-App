import 'package:budget_master/core/app/shared_preferences.dart';
import 'package:budget_master/features/budget/data/models/asset_model.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/data/models/debt_model.dart';
import 'package:budget_master/features/budget/data/models/monthly_check_in_model.dart';
import 'package:budget_master/features/budget/data/models/savings_goal_model.dart';
import 'package:budget_master/features/budget/domain/repositories/budget_repository.dart';
import 'package:budget_master/features/category/data/models/category_model.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';

class BudgetRepositoryImpl implements IBudgetRepository {
  @override
  Future<BudgetModel> getBudget() async {
    BudgetModel? budget = await SharedPreferencesHelper.getBudgetData();
    if (budget != null) {
      return _recalculateTotals(budget);
    }

    final starterBudget = BudgetModel(
      totalBudget: 2500.0,
      totalSpent: 0.0,
      totalIncome: 0.0,
      categories: CategoryBudget.defaultCategories(),
      transactions: [],
      savingsGoals: [],
      assets: [],
      monthlyCheckIns: {},
      currencyCode: 'USD',
    );
    await SharedPreferencesHelper.saveBudgetData(starterBudget);
    return starterBudget;
  }

  BudgetModel _recalculateTotals(BudgetModel budget) {
    double newTotalSpent = 0.0;
    double newTotalIncome = 0.0;

    for (final t in budget.transactions) {
      if (t.isExpense) {
        newTotalSpent += t.amount;
      } else {
        newTotalIncome += t.amount;
      }
    }

    final updatedCategories = budget.categories.map((category) {
      final categorySpent = budget.transactions
          .where((t) => t.categoryName == category.name && t.isExpense)
          .fold<double>(0.0, (sum, t) => sum + t.amount);
      return category.copyWith(spentAmount: categorySpent);
    }).toList();

    return budget.copyWith(
      totalSpent: newTotalSpent,
      totalIncome: newTotalIncome,
      categories: updatedCategories,
    );
  }

  @override
  Future<void> saveBudget(BudgetModel budget) async {
    await SharedPreferencesHelper.saveBudgetData(budget);
  }

  @override
  Future<BudgetModel> addTransaction(
      BudgetModel currentBudget, TransactionModel transaction) async {
    final updatedTransactions = [...currentBudget.transactions, transaction];
    final updatedBudget = _recalculateTotals(
      currentBudget.copyWith(transactions: updatedTransactions),
    );
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> deleteTransaction(
      BudgetModel currentBudget, String transactionId) async {
    final updatedTransactions = currentBudget.transactions
        .where((t) => t.id != transactionId)
        .toList();
    final updatedBudget = _recalculateTotals(
      currentBudget.copyWith(transactions: updatedTransactions),
    );
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> updateTransaction(
      BudgetModel currentBudget, TransactionModel updatedTransaction) async {
    final updatedTransactions = currentBudget.transactions.map((t) {
      return t.id == updatedTransaction.id ? updatedTransaction : t;
    }).toList();
    final updatedBudget = _recalculateTotals(
      currentBudget.copyWith(transactions: updatedTransactions),
    );
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> addCategory(
      BudgetModel currentBudget, CategoryBudget category) async {
    final exists = currentBudget.categories.any(
      (c) => c.name.toLowerCase() == category.name.toLowerCase(),
    );
    if (exists) {
      return currentBudget;
    }
    final updatedBudget = currentBudget.copyWith(
      categories: [...currentBudget.categories, category],
    );
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> updateCategory(BudgetModel currentBudget, String oldName,
      CategoryBudget updatedCategory) async {
    final updatedCategories = currentBudget.categories.map((c) {
      return c.name == oldName ? updatedCategory : c;
    }).toList();

    final updatedTransactions = oldName != updatedCategory.name
        ? currentBudget.transactions.map((t) {
            return t.categoryName == oldName
                ? t.copyWith(categoryName: updatedCategory.name)
                : t;
          }).toList()
        : currentBudget.transactions;

    final updatedBudget = _recalculateTotals(
      currentBudget.copyWith(
        categories: updatedCategories,
        transactions: updatedTransactions,
      ),
    );
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> deleteCategory(
      BudgetModel currentBudget, String categoryName) async {
    final updatedCategories = currentBudget.categories
        .where((c) => c.name != categoryName)
        .toList();

    final updatedBudget = currentBudget.copyWith(
      categories: updatedCategories,
    );

    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> addSavingsGoal(
      BudgetModel currentBudget, SavingsGoalModel goal) async {
    final updatedBudget = currentBudget.copyWith(
      savingsGoals: [...currentBudget.savingsGoals, goal],
    );
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> updateSavingsGoal(
      BudgetModel currentBudget, SavingsGoalModel updatedGoal) async {
    final updatedGoals = currentBudget.savingsGoals.map((g) {
      return g.id == updatedGoal.id ? updatedGoal : g;
    }).toList();
    final updatedBudget = currentBudget.copyWith(savingsGoals: updatedGoals);
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> deleteSavingsGoal(
      BudgetModel currentBudget, String goalId) async {
    final updatedGoals =
        currentBudget.savingsGoals.where((g) => g.id != goalId).toList();
    final updatedBudget = currentBudget.copyWith(savingsGoals: updatedGoals);
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> saveMonthlyCheckIn(
      BudgetModel currentBudget, MonthlyCheckInModel checkIn) async {
    final updatedMap =
        Map<String, MonthlyCheckInModel>.from(currentBudget.monthlyCheckIns);
    updatedMap[checkIn.monthKey] = checkIn;
    final updatedBudget = currentBudget.copyWith(monthlyCheckIns: updatedMap);
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> addAsset(
      BudgetModel currentBudget, AssetModel asset) async {
    final updatedBudget = currentBudget.copyWith(
      assets: [...currentBudget.assets, asset],
    );
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> updateAsset(
      BudgetModel currentBudget, AssetModel updatedAsset) async {
    final updatedAssets = currentBudget.assets.map((a) {
      return a.id == updatedAsset.id ? updatedAsset : a;
    }).toList();
    final updatedBudget = currentBudget.copyWith(assets: updatedAssets);
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> deleteAsset(
      BudgetModel currentBudget, String assetId) async {
    final updatedAssets =
        currentBudget.assets.where((a) => a.id != assetId).toList();
    final updatedBudget = currentBudget.copyWith(assets: updatedAssets);
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> addDebt(
      BudgetModel currentBudget, DebtModel debt) async {
    final updatedBudget = currentBudget.copyWith(
      debts: [...currentBudget.debts, debt],
    );
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> updateDebt(
      BudgetModel currentBudget, DebtModel updatedDebt) async {
    final updatedDebts = currentBudget.debts.map((d) {
      return d.id == updatedDebt.id ? updatedDebt : d;
    }).toList();
    final updatedBudget = currentBudget.copyWith(debts: updatedDebts);
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> deleteDebt(
      BudgetModel currentBudget, String debtId) async {
    final updatedDebts =
        currentBudget.debts.where((d) => d.id != debtId).toList();
    final updatedBudget = currentBudget.copyWith(debts: updatedDebts);
    await SharedPreferencesHelper.saveBudgetData(updatedBudget);
    return updatedBudget;
  }

  @override
  Future<BudgetModel> resetBudget() async {
    await SharedPreferencesHelper.clearBudgetData();
    final fresh = BudgetModel(
      totalBudget: 0,
      totalSpent: 0,
      totalIncome: 0,
      categories: CategoryBudget.defaultCategories(),
      transactions: [],
      savingsGoals: [],
      assets: [],
      debts: [],
      monthlyCheckIns: {},
      currencyCode: 'USD',
    );
    await SharedPreferencesHelper.saveBudgetData(fresh);
    return fresh;
  }
}
