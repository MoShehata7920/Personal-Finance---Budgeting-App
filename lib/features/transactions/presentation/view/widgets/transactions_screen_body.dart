import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/routes_manager.dart';
import 'package:budget_master/core/resources/strings_manager.dart';
import 'package:budget_master/core/widgets/budget_shimmer.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';

class TransactionsScreenBody extends StatefulWidget {
  const TransactionsScreenBody({super.key});

  @override
  State<TransactionsScreenBody> createState() => _TransactionsScreenBodyState();
}

class _TransactionsScreenBodyState extends State<TransactionsScreenBody> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  String? _selectedCategory;
  TransactionType _selectedType = TransactionType.expense;
  String _filterCategory = 'All';
  String _searchQuery = '';

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: BlocBuilder<BudgetCubit, BudgetState>(
        builder: (context, state) {
          if (state is BudgetLoaded) {
            if (state.budget.categories.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.category_outlined, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text(
                      "No categories found. Add one to start tracking!",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, Routes.addCategoryRoute),
                      child: const Text("Create First Category"),
                    ),
                  ],
                ),
              );
            }
            return _buildTransactionsUI(state);
          } else if (state is BudgetError) {
            return Center(child: Text(state.message));
          }
          return const BudgetShimmerLoader();
        },
      ),
    );
  }

  Widget _buildTransactionsUI(BudgetLoaded state) {
    final budget = state.budget;

    // Filter transactions cleanly without mutating state list
    List<TransactionModel> filteredTransactions = budget.transactions.where((t) {
      final matchesCategory =
          _filterCategory == 'All' || t.categoryName == _filterCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          t.categoryName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (t.note != null &&
              t.note!.toLowerCase().contains(_searchQuery.toLowerCase()));
      return matchesCategory && matchesSearch;
    }).toList();

    // Sort newest first on a new copy of the list
    filteredTransactions.sort((a, b) => b.date.compareTo(a.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Transaction Type Selector (Income vs Expense)
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_downward, color: ColorManager.expense, size: 18),
                    SizedBox(width: 6),
                    Text("Expense"),
                  ],
                ),
                selected: _selectedType == TransactionType.expense,
                selectedColor: ColorManager.expenseLight,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _selectedType = TransactionType.expense);
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ChoiceChip(
                label: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_upward, color: ColorManager.income, size: 18),
                    SizedBox(width: 6),
                    Text("Income"),
                  ],
                ),
                selected: _selectedType == TransactionType.income,
                selectedColor: ColorManager.incomeLight,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _selectedType = TransactionType.income);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Category dropdown & Amount Input
        Row(
          children: [
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                hint: const Text(AppStrings.selectCategory),
                isExpanded: true,
                items: budget.categories.map((category) {
                  return DropdownMenuItem(
                    value: category.name,
                    child: Text(category.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: AppStrings.amount,
                  prefixText: "\$ ",
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _noteController,
          decoration: const InputDecoration(
            labelText: AppStrings.note,
            hintText: "Optional note (e.g. Coffee, Salary)",
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: Icon(_selectedType == TransactionType.expense
                ? Icons.remove_circle_outline
                : Icons.add_circle_outline),
            label: Text(
                _selectedType == TransactionType.expense ? "Add Expense" : "Add Income"),
            onPressed: () => _submitTransaction(context, state),
          ),
        ),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 8),

        // Search & Category Filter Header
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search transactions...",
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: _filterCategory,
              underline: const SizedBox(),
              items: ['All', ...budget.categories.map((c) => c.name)].map((cat) {
                return DropdownMenuItem(
                  value: cat,
                  child: Text(cat, style: const TextStyle(fontSize: 13)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _filterCategory = val);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Transactions List View
        Expanded(
          child: filteredTransactions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text("No transactions found",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: filteredTransactions.length,
                  itemBuilder: (context, index) {
                    final transaction = filteredTransactions[index];
                    final formattedDate =
                        DateFormat('MMM dd, yyyy · hh:mm a').format(transaction.date);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: transaction.isIncome
                              ? ColorManager.incomeLight
                              : ColorManager.expenseLight,
                          child: Icon(
                            transaction.isIncome
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: transaction.isIncome
                                ? ColorManager.income
                                : ColorManager.expense,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          transaction.categoryName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "${transaction.note != null && transaction.note!.isNotEmpty ? '${transaction.note!} • ' : ''}$formattedDate",
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "${transaction.isIncome ? '+' : '-'}\$${transaction.amount.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: transaction.isIncome
                                    ? ColorManager.income
                                    : ColorManager.expense,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  size: 20, color: Colors.grey),
                              onPressed: () {
                                context
                                    .read<BudgetCubit>()
                                    .deleteTransaction(transaction.id);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _submitTransaction(BuildContext context, BudgetLoaded state) {
    final double? amount = double.tryParse(_amountController.text);
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a category")),
      );
      return;
    }
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid amount")),
      );
      return;
    }

    final currentBudget = state.budget;
    if (_selectedType == TransactionType.expense &&
        currentBudget.totalSpent + amount > currentBudget.totalBudget &&
        currentBudget.totalBudget > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.transactionExceedTotalBudget)),
      );
    }

    final transaction = TransactionModel(
      id: const Uuid().v4(),
      categoryName: _selectedCategory!,
      amount: amount,
      date: DateTime.now(),
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      type: _selectedType,
    );

    context.read<BudgetCubit>().addTransaction(transaction);

    _amountController.clear();
    _noteController.clear();
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            "${_selectedType == TransactionType.income ? 'Income' : 'Expense'} added successfully!"),
        backgroundColor: _selectedType == TransactionType.income
            ? ColorManager.income
            : ColorManager.expense,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
