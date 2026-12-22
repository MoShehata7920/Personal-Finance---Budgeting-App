import 'package:budget_master/features/budget/data/models/asset_model.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/data/models/debt_model.dart';
import 'package:budget_master/features/budget/data/models/monthly_check_in_model.dart';
import 'package:budget_master/features/budget/data/models/savings_goal_model.dart';
import 'package:budget_master/features/category/data/models/category_model.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';

abstract class IBudgetRepository {
  Future<BudgetModel> getBudget();
  Future<void> saveBudget(BudgetModel budget);
  Future<BudgetModel> addTransaction(
      BudgetModel currentBudget, TransactionModel transaction);
  Future<BudgetModel> deleteTransaction(
      BudgetModel currentBudget, String transactionId);
  Future<BudgetModel> updateTransaction(
      BudgetModel currentBudget, TransactionModel updatedTransaction);
  Future<BudgetModel> addCategory(
      BudgetModel currentBudget, CategoryBudget category);
  Future<BudgetModel> updateCategory(
      BudgetModel currentBudget, String oldName, CategoryBudget updatedCategory);
  Future<BudgetModel> deleteCategory(
      BudgetModel currentBudget, String categoryName);
  Future<BudgetModel> addSavingsGoal(
      BudgetModel currentBudget, SavingsGoalModel goal);
  Future<BudgetModel> updateSavingsGoal(
      BudgetModel currentBudget, SavingsGoalModel updatedGoal);
  Future<BudgetModel> deleteSavingsGoal(
      BudgetModel currentBudget, String goalId);
  Future<BudgetModel> saveMonthlyCheckIn(
      BudgetModel currentBudget, MonthlyCheckInModel checkIn);
  Future<BudgetModel> addAsset(BudgetModel currentBudget, AssetModel asset);
  Future<BudgetModel> updateAsset(
      BudgetModel currentBudget, AssetModel updatedAsset);
  Future<BudgetModel> deleteAsset(BudgetModel currentBudget, String assetId);
  Future<BudgetModel> addDebt(BudgetModel currentBudget, DebtModel debt);
  Future<BudgetModel> updateDebt(
      BudgetModel currentBudget, DebtModel updatedDebt);
  Future<BudgetModel> deleteDebt(BudgetModel currentBudget, String debtId);
  Future<BudgetModel> resetBudget();
}
