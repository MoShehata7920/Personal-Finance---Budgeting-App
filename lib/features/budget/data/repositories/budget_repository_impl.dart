import 'package:budget_master/core/app/shared_preferences.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/domain/repositories/budget_repository.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';

class BudgetRepositoryImpl implements IBudgetRepository {
  @override
  Future<BudgetModel> getBudget() async {
    BudgetModel? budget = await SharedPreferencesHelper.getBudgetData();
    return budget ??
        BudgetModel(
          totalBudget: 0,
          totalSpent: 0,
          totalIncome: 0,
          categories: [],
          transactions: [],
        );
  }

  @override
  Future<void> saveBudget(BudgetModel budget) async {
    await SharedPreferencesHelper.saveBudgetData(budget);
  }

  @override
  Future<BudgetModel> addTransaction(
      BudgetModel currentBudget, TransactionModel transaction) async {
    List<TransactionModel> updatedTransactions = [
      ...currentBudget.transactions,
      transaction,
    ];

    double newTotalSpent = currentBudget.totalSpent;
    double newTotalIncome = currentBudget.totalIncome;

    if (transaction.isExpense) {
      newTotalSpent += transaction.amount;
    } else {
      newTotalIncome += transaction.amount;
    }

    final updatedCategories = currentBudget.categories.map((category) {
      if (category.name == transaction.categoryName) {
        if (transaction.isExpense) {
          return category.copyWith(
            spentAmount: category.spentAmount + transaction.amount,
          );
        }
      }
      return category;
    }).toList();

    final updatedBudget = currentBudget.copyWith(
      totalSpent: newTotalSpent,
      totalIncome: newTotalIncome,
      categories: updatedCategories,
      transactions: updatedTransactions,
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

    double newTotalSpent = 0.0;
    double newTotalIncome = 0.0;

    for (var t in updatedTransactions) {
      if (t.isExpense) {
        newTotalSpent += t.amount;
      } else {
        newTotalIncome += t.amount;
      }
    }

    final updatedCategories = currentBudget.categories.map((category) {
      final categorySpent = updatedTransactions
          .where((t) => t.categoryName == category.name && t.isExpense)
          .fold<double>(0.0, (sum, t) => sum + t.amount);

      return category.copyWith(spentAmount: categorySpent);
    }).toList();

    final updatedBudget = currentBudget.copyWith(
      totalSpent: newTotalSpent,
      totalIncome: newTotalIncome,
      transactions: updatedTransactions,
      categories: updatedCategories,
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

    double newTotalSpent = 0.0;
    double newTotalIncome = 0.0;

    for (var t in updatedTransactions) {
      if (t.isExpense) {
        newTotalSpent += t.amount;
      } else {
        newTotalIncome += t.amount;
      }
    }

    final updatedCategories = currentBudget.categories.map((category) {
      final categorySpent = updatedTransactions
          .where((t) => t.categoryName == category.name && t.isExpense)
          .fold<double>(0.0, (sum, t) => sum + t.amount);

      return category.copyWith(spentAmount: categorySpent);
    }).toList();

    final updatedBudget = currentBudget.copyWith(
      totalSpent: newTotalSpent,
      totalIncome: newTotalIncome,
      transactions: updatedTransactions,
      categories: updatedCategories,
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
  Future<BudgetModel> resetBudget() async {
    await SharedPreferencesHelper.clearBudgetData();
    return BudgetModel(
      totalBudget: 0,
      totalSpent: 0,
      totalIncome: 0,
      categories: [],
      transactions: [],
    );
  }
}
