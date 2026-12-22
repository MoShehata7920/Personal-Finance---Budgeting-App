import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/domain/repositories/budget_repository.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/category/data/models/category_model.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';

class MockBudgetRepository implements IBudgetRepository {
  BudgetModel _budget = BudgetModel(
    totalBudget: 1000.0,
    totalSpent: 0.0,
    totalIncome: 0.0,
    categories: [
      CategoryBudget(name: 'Food', totalAmount: 500, spentAmount: 0, iconIndex: 0),
    ],
    transactions: [],
  );

  @override
  Future<BudgetModel> getBudget() async => _budget;

  @override
  Future<void> saveBudget(BudgetModel budget) async {
    _budget = budget;
  }

  @override
  Future<BudgetModel> addTransaction(
      BudgetModel currentBudget, TransactionModel transaction) async {
    final newSpent = transaction.isExpense
        ? currentBudget.totalSpent + transaction.amount
        : currentBudget.totalSpent;
    final newIncome = transaction.isIncome
        ? currentBudget.totalIncome + transaction.amount
        : currentBudget.totalIncome;

    final updatedTransactions = [...currentBudget.transactions, transaction];

    final updatedCategories = currentBudget.categories.map((c) {
      if (c.name == transaction.categoryName && transaction.isExpense) {
        return c.copyWith(spentAmount: c.spentAmount + transaction.amount);
      }
      return c;
    }).toList();

    _budget = currentBudget.copyWith(
      totalSpent: newSpent,
      totalIncome: newIncome,
      transactions: updatedTransactions,
      categories: updatedCategories,
    );
    return _budget;
  }

  @override
  Future<BudgetModel> deleteTransaction(
      BudgetModel currentBudget, String transactionId) async {
    final updatedTransactions =
        currentBudget.transactions.where((t) => t.id != transactionId).toList();
    _budget = currentBudget.copyWith(transactions: updatedTransactions);
    return _budget;
  }

  @override
  Future<BudgetModel> updateTransaction(
      BudgetModel currentBudget, TransactionModel updatedTransaction) async {
    final updatedTransactions = currentBudget.transactions.map((t) {
      return t.id == updatedTransaction.id ? updatedTransaction : t;
    }).toList();
    _budget = currentBudget.copyWith(transactions: updatedTransactions);
    return _budget;
  }

  @override
  Future<BudgetModel> deleteCategory(
      BudgetModel currentBudget, String categoryName) async {
    final updatedCategories =
        currentBudget.categories.where((c) => c.name != categoryName).toList();
    _budget = currentBudget.copyWith(categories: updatedCategories);
    return _budget;
  }

  @override
  Future<BudgetModel> resetBudget() async {
    _budget = BudgetModel(
      totalBudget: 0,
      totalSpent: 0,
      totalIncome: 0,
      categories: [],
      transactions: [],
    );
    return _budget;
  }
}

void main() {
  group('BudgetCubit Tests', () {
    late MockBudgetRepository mockRepository;

    setUp(() {
      mockRepository = MockBudgetRepository();
    });

    blocTest<BudgetCubit, BudgetState>(
      'emits [BudgetLoaded] when loadBudgetData is called',
      build: () => BudgetCubit(repository: mockRepository),
      expect: () => [
        isA<BudgetLoaded>().having(
          (s) => s.budget.totalBudget,
          'totalBudget',
          1000.0,
        ),
      ],
    );

    blocTest<BudgetCubit, BudgetState>(
      'adds expense transaction and updates totalSpent correctly',
      build: () => BudgetCubit(repository: mockRepository),
      act: (cubit) async {
        await cubit.loadBudgetData();
        await cubit.addTransaction(
          TransactionModel(
            id: 't1',
            categoryName: 'Food',
            amount: 50.0,
            date: DateTime.now(),
            type: TransactionType.expense,
          ),
        );
      },
      expect: () => [
        isA<BudgetLoaded>(),
        isA<BudgetLoaded>().having(
          (s) => s.budget.totalSpent,
          'totalSpent',
          50.0,
        ),
      ],
    );

    blocTest<BudgetCubit, BudgetState>(
      'adds income transaction and updates totalIncome correctly',
      build: () => BudgetCubit(repository: mockRepository),
      act: (cubit) async {
        await cubit.loadBudgetData();
        await cubit.addTransaction(
          TransactionModel(
            id: 't2',
            categoryName: 'Food',
            amount: 200.0,
            date: DateTime.now(),
            type: TransactionType.income,
          ),
        );
      },
      expect: () => [
        isA<BudgetLoaded>(),
        isA<BudgetLoaded>().having(
          (s) => s.budget.totalIncome,
          'totalIncome',
          200.0,
        ),
      ],
    );
  });
}
