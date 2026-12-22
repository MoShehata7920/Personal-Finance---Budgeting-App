import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';

abstract class IBudgetRepository {
  Future<BudgetModel> getBudget();
  Future<void> saveBudget(BudgetModel budget);
  Future<BudgetModel> addTransaction(BudgetModel currentBudget, TransactionModel transaction);
  Future<BudgetModel> deleteTransaction(BudgetModel currentBudget, String transactionId);
  Future<BudgetModel> updateTransaction(BudgetModel currentBudget, TransactionModel updatedTransaction);
  Future<BudgetModel> deleteCategory(BudgetModel currentBudget, String categoryName);
  Future<BudgetModel> resetBudget();
}
