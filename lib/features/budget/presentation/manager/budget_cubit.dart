import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/data/repositories/budget_repository_impl.dart';
import 'package:budget_master/features/budget/domain/repositories/budget_repository.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';
import 'budget_state.dart';

class BudgetCubit extends Cubit<BudgetState> {
  final IBudgetRepository _repository;

  BudgetCubit({IBudgetRepository? repository})
      : _repository = repository ?? BudgetRepositoryImpl(),
        super(BudgetInitial()) {
    loadBudgetData();
  }

  Future<void> loadBudgetData() async {
    try {
      BudgetModel budget = await _repository.getBudget();
      emit(BudgetLoaded(budget));
    } catch (e) {
      emit(BudgetError("Failed to load budget data: ${e.toString()}"));
    }
  }

  Future<void> updateBudget(BudgetModel budget) async {
    try {
      await _repository.saveBudget(budget);
      emit(BudgetLoaded(budget));
    } catch (e) {
      emit(BudgetError("Failed to update budget data"));
    }
  }

  Future<void> resetBudget() async {
    try {
      BudgetModel budget = await _repository.resetBudget();
      emit(BudgetLoaded(budget));
    } catch (e) {
      emit(BudgetError("Failed to reset budget"));
    }
  }

  Future<void> deleteCategory(String categoryName) async {
    try {
      if (state is BudgetLoaded) {
        final currentBudget = (state as BudgetLoaded).budget;
        final updatedBudget =
            await _repository.deleteCategory(currentBudget, categoryName);
        emit(BudgetLoaded(updatedBudget));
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
        emit(BudgetLoaded(updatedBudget));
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
        emit(BudgetLoaded(updatedBudget));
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
        emit(BudgetLoaded(updatedBudget));
      }
    } catch (e) {
      emit(BudgetError("Failed to update transaction"));
    }
  }
}
