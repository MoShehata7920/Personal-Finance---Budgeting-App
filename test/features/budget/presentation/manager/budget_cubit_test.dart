import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:budget_master/features/budget/data/models/asset_model.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/data/models/debt_model.dart';
import 'package:budget_master/features/budget/data/models/monthly_check_in_model.dart';
import 'package:budget_master/features/budget/data/models/savings_goal_model.dart';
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
      CategoryBudget(
        name: 'Food',
        totalAmount: 500,
        spentAmount: 0,
        iconIndex: 0,
      ),
    ],
    transactions: [],
    savingsGoals: [],
    assets: [],
    monthlyCheckIns: {},
    currencyCode: 'USD',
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
    final updatedTransactions = currentBudget.transactions
        .where((t) => t.id != transactionId)
        .toList();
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
  Future<BudgetModel> addCategory(
      BudgetModel currentBudget, CategoryBudget category) async {
    _budget = currentBudget.copyWith(
      categories: [...currentBudget.categories, category],
    );
    return _budget;
  }

  @override
  Future<BudgetModel> updateCategory(BudgetModel currentBudget, String oldName,
      CategoryBudget updatedCategory) async {
    final updated = currentBudget.categories
        .map((c) => c.name == oldName ? updatedCategory : c)
        .toList();
    _budget = currentBudget.copyWith(categories: updated);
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
  Future<BudgetModel> addSavingsGoal(
      BudgetModel currentBudget, SavingsGoalModel goal) async {
    _budget = currentBudget.copyWith(
      savingsGoals: [...currentBudget.savingsGoals, goal],
    );
    return _budget;
  }

  @override
  Future<BudgetModel> updateSavingsGoal(
      BudgetModel currentBudget, SavingsGoalModel updatedGoal) async {
    final updated = currentBudget.savingsGoals
        .map((g) => g.id == updatedGoal.id ? updatedGoal : g)
        .toList();
    _budget = currentBudget.copyWith(savingsGoals: updated);
    return _budget;
  }

  @override
  Future<BudgetModel> deleteSavingsGoal(
      BudgetModel currentBudget, String goalId) async {
    final updated =
        currentBudget.savingsGoals.where((g) => g.id != goalId).toList();
    _budget = currentBudget.copyWith(savingsGoals: updated);
    return _budget;
  }

  @override
  Future<BudgetModel> saveMonthlyCheckIn(
      BudgetModel currentBudget, MonthlyCheckInModel checkIn) async {
    final updatedMap =
        Map<String, MonthlyCheckInModel>.from(currentBudget.monthlyCheckIns);
    updatedMap[checkIn.monthKey] = checkIn;
    _budget = currentBudget.copyWith(monthlyCheckIns: updatedMap);
    return _budget;
  }

  @override
  Future<BudgetModel> addAsset(
      BudgetModel currentBudget, AssetModel asset) async {
    _budget = currentBudget.copyWith(
      assets: [...currentBudget.assets, asset],
    );
    return _budget;
  }

  @override
  Future<BudgetModel> updateAsset(
      BudgetModel currentBudget, AssetModel updatedAsset) async {
    final updated = currentBudget.assets
        .map((a) => a.id == updatedAsset.id ? updatedAsset : a)
        .toList();
    _budget = currentBudget.copyWith(assets: updated);
    return _budget;
  }

  @override
  Future<BudgetModel> deleteAsset(
      BudgetModel currentBudget, String assetId) async {
    final updated =
        currentBudget.assets.where((a) => a.id != assetId).toList();
    _budget = currentBudget.copyWith(assets: updated);
    return _budget;
  }

  @override
  Future<BudgetModel> addDebt(
      BudgetModel currentBudget, DebtModel debt) async {
    _budget = currentBudget.copyWith(
      debts: [...currentBudget.debts, debt],
    );
    return _budget;
  }

  @override
  Future<BudgetModel> updateDebt(
      BudgetModel currentBudget, DebtModel updatedDebt) async {
    final updated = currentBudget.debts
        .map((d) => d.id == updatedDebt.id ? updatedDebt : d)
        .toList();
    _budget = currentBudget.copyWith(debts: updated);
    return _budget;
  }

  @override
  Future<BudgetModel> deleteDebt(
      BudgetModel currentBudget, String debtId) async {
    final updated =
        currentBudget.debts.where((d) => d.id != debtId).toList();
    _budget = currentBudget.copyWith(debts: updated);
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
      savingsGoals: [],
      assets: [],
      monthlyCheckIns: {},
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

    blocTest<BudgetCubit, BudgetState>(
      'adds savings goal and contributes funds properly',
      build: () => BudgetCubit(repository: mockRepository),
      act: (cubit) async {
        await cubit.loadBudgetData();
        await cubit.addSavingsGoal(
          const SavingsGoalModel(
            id: 'g1',
            name: 'Emergency Fund',
            targetAmount: 1000,
            savedAmount: 100,
          ),
        );
        await cubit.contributeToGoal('g1', 250);
      },
      expect: () => [
        isA<BudgetLoaded>(),
        isA<BudgetLoaded>().having(
          (s) => s.budget.savingsGoals.length,
          'savingsGoals length',
          1,
        ),
        isA<BudgetLoaded>().having(
          (s) => s.budget.savingsGoals.first.savedAmount,
          'savedAmount',
          350.0,
        ),
      ],
    );

    blocTest<BudgetCubit, BudgetState>(
      'saves monthly check-in and tracks gold asset value',
      build: () => BudgetCubit(repository: mockRepository),
      act: (cubit) async {
        await cubit.loadBudgetData();
        await cubit.saveMonthlyCheckIn(
          MonthlyCheckInModel(
            monthKey: '2026-12',
            startingAmount: 2000,
            startDate: DateTime(2026, 12, 1),
            targetEndAmount: 2500,
          ),
        );
        await cubit.addAsset(
          AssetModel(
            id: 'a1',
            name: '21K Gold Coins',
            assetType: 'Gold',
            quantity: 10,
            unit: 'g',
            unitPrice: 85,
            acquiredDate: DateTime(2026, 12, 10),
          ),
        );
      },
      expect: () => [
        isA<BudgetLoaded>(),
        isA<BudgetLoaded>().having(
          (s) => s.budget.checkInForMonth(DateTime(2026, 12))?.startingAmount,
          'startingAmount',
          2000.0,
        ),
        isA<BudgetLoaded>().having(
          (s) => s.budget.totalAssetsValue,
          'totalAssetsValue',
          850.0,
        ),
      ],
    );

    blocTest<BudgetCubit, BudgetState>(
      'tracks money owed to me and money I owe with partial payments',
      build: () => BudgetCubit(repository: mockRepository),
      act: (cubit) async {
        await cubit.loadBudgetData();
        await cubit.addDebt(
          DebtModel(
            id: 'd1',
            personName: 'Ahmed',
            amount: 500,
            direction: DebtDirection.owedToMe,
            createdDate: DateTime(2026, 12, 10),
          ),
        );
        await cubit.addDebt(
          DebtModel(
            id: 'd2',
            personName: 'Sara',
            amount: 200,
            direction: DebtDirection.iOwe,
            createdDate: DateTime(2026, 12, 12),
          ),
        );
        await cubit.recordDebtPayment('d1', 150);
      },
      expect: () => [
        isA<BudgetLoaded>(),
        isA<BudgetLoaded>().having(
          (s) => s.budget.totalOwedToMe,
          'totalOwedToMe',
          500.0,
        ),
        isA<BudgetLoaded>().having(
          (s) => s.budget.netDebtPosition,
          'netDebtPosition',
          300.0,
        ),
        isA<BudgetLoaded>()
            .having((s) => s.budget.totalOwedToMe, 'totalOwedToMe', 350.0)
            .having((s) => s.budget.netDebtPosition, 'netDebtPosition', 150.0),
      ],
    );

    blocTest<BudgetCubit, BudgetState>(
      'updates currency and monthly budget',
      build: () => BudgetCubit(repository: mockRepository),
      act: (cubit) async {
        await cubit.loadBudgetData();
        await cubit.updateCurrency('EUR');
        await cubit.setMonthlyBudget(3200);
      },
      expect: () => [
        isA<BudgetLoaded>(),
        isA<BudgetLoaded>().having(
          (s) => s.budget.currencyCode,
          'currencyCode',
          'EUR',
        ),
        isA<BudgetLoaded>().having(
          (s) => s.budget.totalBudget,
          'totalBudget',
          3200.0,
        ),
      ],
    );
  });

  group('BudgetModel Analytics & Wealth Tests', () {
    test('last7DaysExpenses only counts expenses within the last 7 days', () {
      final ref = DateTime(2026, 12, 22, 12, 0);
      final budget = BudgetModel(
        totalBudget: 2000,
        totalSpent: 150,
        totalIncome: 500,
        categories: [],
        transactions: [
          TransactionModel(
            id: '1',
            categoryName: 'Food',
            amount: 40,
            date: DateTime(2026, 12, 22, 9, 0),
            type: TransactionType.expense,
          ),
          TransactionModel(
            id: '2',
            categoryName: 'Salary',
            amount: 500,
            date: DateTime(2026, 12, 22, 10, 0),
            type: TransactionType.income,
          ),
          TransactionModel(
            id: '3',
            categoryName: 'Food',
            amount: 110,
            date: DateTime(2026, 12, 8, 9, 0),
            type: TransactionType.expense,
          ),
        ],
      );

      final last7 = budget.last7DaysExpenses(referenceDate: ref);
      expect(last7.length, 7);
      expect(last7.last.value, 40.0);
      final total = last7.fold<double>(0.0, (s, e) => s + e.value);
      expect(total, 40.0);
    });

    test('monthly filtering and savings rate calculate accurately', () {
      final dec = DateTime(2026, 12, 1);
      final budget = BudgetModel(
        totalBudget: 1000,
        totalSpent: 400,
        totalIncome: 1000,
        categories: [],
        transactions: [
          TransactionModel(
            id: '1',
            categoryName: 'Salary',
            amount: 1000,
            date: DateTime(2026, 12, 5),
            type: TransactionType.income,
          ),
          TransactionModel(
            id: '2',
            categoryName: 'Food',
            amount: 300,
            date: DateTime(2026, 12, 10),
            type: TransactionType.expense,
          ),
          TransactionModel(
            id: '3',
            categoryName: 'Food',
            amount: 100,
            date: DateTime(2026, 11, 20),
            type: TransactionType.expense,
          ),
        ],
      );

      expect(budget.spentForMonth(dec), 300.0);
      expect(budget.incomeForMonth(dec), 1000.0);
      expect(budget.netBalanceForMonth(dec), 700.0);
      expect(budget.savingsRateForMonth(dec), closeTo(0.7, 0.001));
    });

    test('monthly check-in computes live balance, goal progress, and net worth',
        () {
      final dec = DateTime(2026, 12, 1);
      final budget = BudgetModel(
        totalBudget: 1500,
        totalSpent: 400,
        totalIncome: 1000,
        categories: [],
        transactions: [
          TransactionModel(
            id: '1',
            categoryName: 'Salary',
            amount: 1000,
            date: DateTime(2026, 12, 5),
            type: TransactionType.income,
          ),
          TransactionModel(
            id: '2',
            categoryName: 'Food',
            amount: 400,
            date: DateTime(2026, 12, 10),
            type: TransactionType.expense,
          ),
        ],
        assets: [
          AssetModel(
            id: 'a1',
            name: '24K Gold Bar',
            assetType: 'Gold',
            quantity: 20,
            unit: 'g',
            unitPrice: 100,
            acquiredDate: DateTime(2026, 12, 1),
          ),
        ],
        monthlyCheckIns: {
          '2026-12': MonthlyCheckInModel(
            monthKey: '2026-12',
            startingAmount: 1000,
            startDate: DateTime(2026, 12, 1),
            targetEndAmount: 2000,
          ),
        },
      );

      // Live balance = 1000 (start) + 1000 (income) - 400 (expense) = 1600
      expect(budget.currentMonthBalance(dec), 1600.0);
      expect(budget.monthGoalProgress(dec), closeTo(0.8, 0.001));
      expect(budget.monthGoalDelta(dec), -400.0);
      // Net worth = 1600 (cash) + 2000 (gold) = 3600
      expect(budget.totalNetWorthForMonth(dec), 3600.0);

      // Once actual ending balance is recorded, it overrides the live estimate
      final closed = budget.copyWith(
        monthlyCheckIns: {
          '2026-12': MonthlyCheckInModel(
            monthKey: '2026-12',
            startingAmount: 1000,
            startDate: DateTime(2026, 12, 1),
            targetEndAmount: 2000,
            endingAmount: 2150,
            endDate: DateTime(2026, 12, 31),
          ),
        },
      );
      expect(closed.currentMonthBalance(dec), 2150.0);
      expect(closed.monthGoalProgress(dec), 1.0);
      expect(closed.monthGoalDelta(dec), 150.0);
      expect(closed.totalNetWorthForMonth(dec), 4150.0);
    });

    test('income and starting money are strictly isolated per month', () {
      final nov = DateTime(2026, 11, 1);
      final dec = DateTime(2026, 12, 1);
      final jan = DateTime(2027, 1, 1);

      final budget = BudgetModel(
        totalBudget: 0,
        totalSpent: 200,
        totalIncome: 3000,
        categories: [],
        monthlyCheckIns: {
          '2026-12': MonthlyCheckInModel(
            monthKey: '2026-12',
            startingAmount: 500,
            startDate: DateTime(2026, 12, 1),
          ),
        },
        transactions: [
          TransactionModel(
            id: 'inc-dec',
            categoryName: 'Salary',
            amount: 3000,
            date: DateTime(2026, 12, 5),
            type: TransactionType.income,
          ),
          TransactionModel(
            id: 'exp-dec',
            categoryName: 'Food',
            amount: 200,
            date: DateTime(2026, 12, 6),
            type: TransactionType.expense,
          ),
        ],
      );

      // December has 500 start + 3000 income = 3500 funds, 3300 remaining
      expect(budget.availableFundsForMonth(dec), 3500.0);
      expect(budget.remainingBudgetForMonth(dec), 3300.0);
      expect(budget.incomesForMonth(dec).length, 1);

      // November and January are completely untouched (0 funds)
      expect(budget.availableFundsForMonth(nov), 0.0);
      expect(budget.availableFundsForMonth(jan), 0.0);
      expect(budget.incomesForMonth(jan), isEmpty);
    });

    test(
        'converting 10k into gold adjusts 15k target to 5k and preserves net worth',
        () {
      final jan = DateTime(2027, 1, 1);
      final budget = BudgetModel(
        totalBudget: 0,
        totalSpent: 0,
        totalIncome: 0,
        categories: [],
        monthlyCheckIns: {
          '2027-01': MonthlyCheckInModel(
            monthKey: '2027-01',
            startingAmount: 20000,
            startDate: DateTime(2027, 1, 1),
            targetEndAmount: 15000,
          ),
        },
        assets: [
          AssetModel(
            id: 'gold-1',
            name: '21K Gold',
            assetType: 'Gold',
            quantity: 2.5,
            unit: 'g',
            unitPrice: 4000,
            acquiredDate: DateTime(2027, 1, 5),
            convertedFromMonthKey: '2027-01',
          ),
        ],
      );

      // Start 20k, convert 10k to gold -> 10k cash left, target reduced 15k -> 5k
      expect(budget.convertedToAssetsForMonth(jan), 10000.0);
      expect(budget.currentMonthBalance(jan), 10000.0);
      expect(budget.effectiveTargetForMonth(jan), 5000.0);
      expect(budget.monthGoalDelta(jan), 5000.0);
      // Total Net Worth remains 10k cash + 10k gold = 20k
      expect(budget.totalNetWorthForMonth(jan), 20000.0);
    });

    test('carries over previous month remaining balance into new month', () {
      final dec = DateTime(2026, 12, 1);
      final jan = DateTime(2027, 1, 1);
      final budget = BudgetModel(
        totalBudget: 0,
        totalSpent: 6065,
        totalIncome: 10000,
        categories: [],
        monthlyCheckIns: {
          '2026-12': MonthlyCheckInModel(
            monthKey: '2026-12',
            startingAmount: 18700,
            startDate: DateTime(2026, 12, 22),
          ),
          '2027-01': const MonthlyCheckInModel(
            monthKey: '2027-01',
            carriedOverAmount: 12635,
            carriedOverFromMonth: '2026-12',
          ),
        },
        transactions: [
          TransactionModel(
            id: 'e1',
            categoryName: 'Food',
            amount: 6065,
            date: DateTime(2026, 12, 25),
            type: TransactionType.expense,
          ),
          TransactionModel(
            id: 'i1',
            categoryName: 'Salary',
            amount: 10000,
            date: DateTime(2027, 1, 1),
            type: TransactionType.income,
          ),
        ],
      );

      expect(budget.currentMonthBalance(dec), 12635.0);
      expect(budget.previousMonthRemaining(jan), 12635.0);
      // January has 12,635 carried over + 10,000 salary = 22,635
      expect(budget.availableFundsForMonth(jan), 22635.0);
      expect(budget.currentMonthBalance(jan), 22635.0);
    });
  });
}
