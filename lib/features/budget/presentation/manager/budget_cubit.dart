import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/features/budget/data/models/asset_model.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/data/models/debt_model.dart';
import 'package:budget_master/features/budget/data/models/monthly_check_in_model.dart';
import 'package:budget_master/features/budget/data/models/savings_goal_model.dart';
import 'package:budget_master/features/budget/data/repositories/budget_repository_impl.dart';
import 'package:budget_master/features/budget/domain/repositories/budget_repository.dart';
import 'package:budget_master/features/category/data/models/category_model.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';
import 'budget_state.dart';

class BudgetCubit extends Cubit<BudgetState> {
  final IBudgetRepository _repository;

  BudgetCubit({IBudgetRepository? repository})
      : _repository = repository ?? BudgetRepositoryImpl(),
        super(BudgetInitial()) {
    loadBudgetData();
  }

  DateTime get _currentMonth {
    if (state is BudgetLoaded) {
      return (state as BudgetLoaded).selectedMonth;
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  Future<void> loadBudgetData() async {
    try {
      BudgetModel budget = await _repository.getBudget();
      emit(BudgetLoaded(budget, selectedMonth: _currentMonth));
    } catch (e) {
      emit(BudgetError("Failed to load budget data: ${e.toString()}"));
    }
  }

  void selectMonth(DateTime month) {
    if (state is BudgetLoaded) {
      final current = state as BudgetLoaded;
      emit(BudgetLoaded(
        current.budget,
        selectedMonth: DateTime(month.year, month.month),
      ));
    }
  }

  void shiftMonth(int delta) {
    final current = _currentMonth;
    selectMonth(DateTime(current.year, current.month + delta));
  }

  Future<void> updateBudget(BudgetModel budget) async {
    try {
      await _repository.saveBudget(budget);
      emit(BudgetLoaded(budget, selectedMonth: _currentMonth));
    } catch (e) {
      emit(BudgetError("Failed to update budget data"));
    }
  }

  Future<void> setMonthlyBudget(double amount) async {
    if (state is! BudgetLoaded) {
      await loadBudgetData();
    }
    if (state is BudgetLoaded) {
      final current = (state as BudgetLoaded).budget;
      final updated = current.copyWith(totalBudget: amount);
      await updateBudget(updated);
    }
  }

  Future<void> updateCurrency(String currencyCode) async {
    if (state is! BudgetLoaded) {
      await loadBudgetData();
    }
    if (state is BudgetLoaded) {
      final current = (state as BudgetLoaded).budget;
      final updated = current.copyWith(currencyCode: currencyCode);
      await updateBudget(updated);
    }
  }

  Future<void> resetBudget() async {
    try {
      BudgetModel budget = await _repository.resetBudget();
      emit(BudgetLoaded(budget, selectedMonth: _currentMonth));
    } catch (e) {
      emit(BudgetError("Failed to reset budget"));
    }
  }

  Future<void> addCategory(CategoryBudget category) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.addCategory(currentBudget, category);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to add category"));
    }
  }

  Future<void> updateCategory(
      String oldName, CategoryBudget updatedCategory) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget = await _repository.updateCategory(
            currentBudget, oldName, updatedCategory);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to update category"));
    }
  }

  Future<void> deleteCategory(String categoryName) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.deleteCategory(currentBudget, categoryName);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to delete category"));
    }
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.addTransaction(currentBudget, transaction);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to add transaction"));
    }
  }

  Future<void> deleteTransaction(String transactionId) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.deleteTransaction(currentBudget, transactionId);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to delete transaction"));
    }
  }

  Future<void> updateTransaction(TransactionModel updatedTransaction) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget = await _repository.updateTransaction(
            currentBudget, updatedTransaction);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to update transaction"));
    }
  }

  Future<void> addSavingsGoal(SavingsGoalModel goal) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.addSavingsGoal(currentBudget, goal);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to add savings goal"));
    }
  }

  Future<void> updateSavingsGoal(SavingsGoalModel updatedGoal) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.updateSavingsGoal(currentBudget, updatedGoal);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to update savings goal"));
    }
  }

  Future<void> contributeToGoal(String goalId, double amount) async {
    if (state is BudgetLoaded && amount != 0) {
      final currentBudget = (state as BudgetLoaded).budget;
      final index =
          currentBudget.savingsGoals.indexWhere((g) => g.id == goalId);
      if (index == -1) return;
      final goal = currentBudget.savingsGoals[index];
      final newSaved = (goal.savedAmount + amount).clamp(0.0, double.infinity);
      await updateSavingsGoal(goal.copyWith(savedAmount: newSaved));
    }
  }

  Future<void> deleteSavingsGoal(String goalId) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.deleteSavingsGoal(currentBudget, goalId);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to delete savings goal"));
    }
  }

  Future<void> saveMonthlyCheckIn(MonthlyCheckInModel checkIn) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.saveMonthlyCheckIn(currentBudget, checkIn);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to save monthly check-in"));
    }
  }

  /// Carries over the remaining balance from the previous calendar month
  /// into [targetMonth] and declares it explicitly on [targetMonth]'s check-in.
  Future<void> carryOverFromPreviousMonth(DateTime targetMonth) async {
    if (state is! BudgetLoaded) return;
    final currentBudget = (state as BudgetLoaded).budget;
    final prevMonth = DateTime(targetMonth.year, targetMonth.month - 1);
    final prevRemaining = currentBudget.previousMonthRemaining(targetMonth);
    if (prevRemaining <= 0) return;

    final existing = currentBudget.checkInForMonth(targetMonth);
    final monthKey = MonthlyCheckInModel.keyForMonth(targetMonth);
    final prevKey = MonthlyCheckInModel.keyForMonth(prevMonth);

    final updatedCheckIn = (existing ?? MonthlyCheckInModel(monthKey: monthKey))
        .copyWith(
      carriedOverAmount: prevRemaining,
      carriedOverFromMonth: prevKey,
    );
    await saveMonthlyCheckIn(updatedCheckIn);
  }

  Future<void> clearCarriedOver(DateTime targetMonth) async {
    if (state is! BudgetLoaded) return;
    final currentBudget = (state as BudgetLoaded).budget;
    final existing = currentBudget.checkInForMonth(targetMonth);
    if (existing == null) return;
    await saveMonthlyCheckIn(existing.copyWith(clearCarriedOver: true));
  }

  Future<void> addAsset(AssetModel asset) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget = await _repository.addAsset(currentBudget, asset);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to add asset"));
    }
  }

  Future<void> updateAsset(AssetModel updatedAsset) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.updateAsset(currentBudget, updatedAsset);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to update asset"));
    }
  }

  Future<void> deleteAsset(String assetId) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.deleteAsset(currentBudget, assetId);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to delete asset"));
    }
  }

  Future<void> addDebt(DebtModel debt) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget = await _repository.addDebt(currentBudget, debt);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to add debt"));
    }
  }

  Future<void> updateDebt(DebtModel updatedDebt) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.updateDebt(currentBudget, updatedDebt);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to update debt"));
    }
  }

  Future<void> recordDebtPayment(String debtId, double paymentAmount) async {
    if (state is BudgetLoaded && paymentAmount > 0) {
      final currentBudget = (state as BudgetLoaded).budget;
      final index = currentBudget.debts.indexWhere((d) => d.id == debtId);
      if (index == -1) return;
      final debt = currentBudget.debts[index];
      final nextPaid = (debt.paidAmount + paymentAmount).clamp(0.0, debt.amount);
      await updateDebt(debt.copyWith(paidAmount: nextPaid));
    }
  }

  Future<void> markDebtSettled(String debtId) async {
    if (state is BudgetLoaded) {
      final currentBudget = (state as BudgetLoaded).budget;
      final index = currentBudget.debts.indexWhere((d) => d.id == debtId);
      if (index == -1) return;
      final debt = currentBudget.debts[index];
      await updateDebt(debt.copyWith(paidAmount: debt.amount));
    }
  }

  Future<void> deleteDebt(String debtId) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.deleteDebt(currentBudget, debtId);
        emit(BudgetLoaded(updatedBudget, selectedMonth: _currentMonth));
      }
    } catch (e) {
      emit(BudgetError("Failed to delete debt"));
    }
  }
}
