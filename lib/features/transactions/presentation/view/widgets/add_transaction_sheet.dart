import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/routes_manager.dart';
import 'package:budget_master/core/resources/strings_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/category/data/models/category_model.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';

class AddTransactionSheet extends StatefulWidget {
  final TransactionModel? existingTransaction;
  final TransactionType? initialType;

  const AddTransactionSheet({
    super.key,
    this.existingTransaction,
    this.initialType,
  });

  static Future<void> show(
    BuildContext context, {
    TransactionModel? existingTransaction,
    TransactionType? initialType,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: context.read<BudgetCubit>(),
        child: AddTransactionSheet(
          existingTransaction: existingTransaction,
          initialType: initialType,
        ),
      ),
    );
  }

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  String? _selectedCategory;
  late DateTime _selectedDate;
  late String _paymentMethod;

  bool get _isEditing => widget.existingTransaction != null;

  @override
  void initState() {
    super.initState();
    final tx = widget.existingTransaction;
    _amountController = TextEditingController(
      text: tx != null ? tx.amount.toStringAsFixed(2) : '',
    );
    _noteController = TextEditingController(text: tx?.note ?? '');
    _type = tx?.type ?? widget.initialType ?? TransactionType.expense;
    _selectedCategory = tx?.categoryName;
    _selectedDate = tx?.date ?? DateTime.now();
    _paymentMethod = tx?.paymentMethod ?? 'Card';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _addQuickAmount(double delta) {
    final current = double.tryParse(_amountController.text) ?? 0.0;
    final next = current + delta;
    _amountController.text =
        next == next.roundToDouble() ? next.toInt().toString() : next.toStringAsFixed(2);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor =
        _type == TransactionType.expense ? ColorManager.expense : ColorManager.income;

    return BlocBuilder<BudgetCubit, BudgetState>(
      builder: (context, state) {
        if (state is! BudgetLoaded) {
          return const SizedBox(
            height: 240,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final budget = state.budget;
        final currency = CurrencyHelper.byCode(budget.currencyCode);

        // Prioritize categories matching the type, fallback to all
        final matchingCategories = budget.categories.where((c) {
          return _type == TransactionType.income
              ? c.isIncomeCategory
              : !c.isIncomeCategory;
        }).toList();
        final List<CategoryBudget> displayedCategories =
            matchingCategories.isNotEmpty ? matchingCategories : budget.categories;

        // Ensure selected category is valid
        if (_selectedCategory == null && displayedCategories.isNotEmpty) {
          _selectedCategory = displayedCategories.first.name;
        }

        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark
                          ? ColorManager.darkDivider
                          : ColorManager.lightDivider,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isEditing ? 'Edit Transaction' : 'New Transaction',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    if (_isEditing)
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: ColorManager.expense),
                        tooltip: 'Delete transaction',
                        onPressed: () {
                          context
                              .read<BudgetCubit>()
                              .deleteTransaction(widget.existingTransaction!.id);
                          Navigator.pop(context);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // Segmented Type Toggle
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? ColorManager.darkCardMuted
                        : ColorManager.lightBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      _buildTypeTab(
                        label: 'Expense',
                        icon: Icons.south_west_rounded,
                        selected: _type == TransactionType.expense,
                        activeColor: ColorManager.expense,
                        onTap: () {
                          setState(() {
                            _type = TransactionType.expense;
                            final expCats = budget.categories
                                .where((c) => !c.isIncomeCategory)
                                .toList();
                            if (expCats.isNotEmpty) {
                              _selectedCategory = expCats.first.name;
                            }
                          });
                        },
                      ),
                      _buildTypeTab(
                        label: 'Income',
                        icon: Icons.north_east_rounded,
                        selected: _type == TransactionType.income,
                        activeColor: ColorManager.income,
                        onTap: () {
                          setState(() {
                            _type = TransactionType.income;
                            final incCats = budget.categories
                                .where((c) => c.isIncomeCategory)
                                .toList();
                            if (incCats.isNotEmpty) {
                              _selectedCategory = incCats.first.name;
                            }
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Large Amount Input
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: activeColor.withValues(alpha: isDark ? 0.14 : 0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: activeColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        currency.symbol.trim(),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: activeColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _amountController,
                          autofocus: !_isEditing,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: activeColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          decoration: const InputDecoration(
                            hintText: '0.00',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Quick Amount Chips
                Wrap(
                  spacing: 8,
                  children: [10, 25, 50, 100, 250].map((val) {
                    return ActionChip(
                      label: Text('+${currency.symbol.trim()}$val'),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: isDark
                          ? ColorManager.darkCardMuted
                          : ColorManager.lightCardMuted,
                      side: BorderSide(
                        color: isDark
                            ? ColorManager.darkDivider
                            : ColorManager.lightDivider,
                      ),
                      onPressed: () => _addQuickAmount(val.toDouble()),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Category Picker Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Category',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        await Navigator.pushNamed(
                            context, Routes.addCategoryRoute);
                      },
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('New'),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Category Chips Grid
                if (displayedCategories.isEmpty)
                  OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, Routes.addCategoryRoute),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create your first category'),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: displayedCategories.map((cat) {
                      final isSelected = _selectedCategory == cat.name;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat.name),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? cat.color.withValues(alpha: 0.18)
                                : (isDark
                                    ? ColorManager.darkCardMuted
                                    : ColorManager.lightCardMuted),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? cat.color
                                  : (isDark
                                      ? ColorManager.darkDivider
                                      : ColorManager.lightDivider),
                              width: isSelected ? 1.6 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(cat.icon, size: 17, color: cat.color),
                              const SizedBox(width: 6),
                              Text(
                                cat.name,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 18),

                // Date & Payment Method Row
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 13),
                          decoration: BoxDecoration(
                            color: isDark
                                ? ColorManager.darkCardMuted
                                : ColorManager.lightCardMuted,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark
                                  ? ColorManager.darkDivider
                                  : ColorManager.lightDivider,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_month_rounded, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  DateFormat('MMM dd, yyyy').format(_selectedDate),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _paymentMethod,
                        isDense: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.account_balance_wallet_outlined,
                              size: 18),
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        ),
                        items: TransactionModel.paymentMethods
                            .map((m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(m,
                                      style: const TextStyle(fontSize: 13)),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _paymentMethod = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Note Field
                TextField(
                  controller: _noteController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    hintText: 'e.g., Lunch with friends, Monthly salary...',
                    prefixIcon: Icon(Icons.notes_rounded, size: 18),
                  ),
                ),
                const SizedBox(height: 20),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: activeColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => _submit(context, state),
                    child: Text(
                      _isEditing
                          ? 'Save Changes'
                          : (_type == TransactionType.expense
                              ? 'Add Expense'
                              : 'Add Income'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTypeTab({
    required String label,
    required IconData icon,
    required bool selected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context, BudgetLoaded state) {
    final amount = double.tryParse(_amountController.text.trim());
    if (_selectedCategory == null || _selectedCategory!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    final cubit = context.read<BudgetCubit>();
    final note =
        _noteController.text.trim().isEmpty ? null : _noteController.text.trim();

    if (_isEditing) {
      final updated = widget.existingTransaction!.copyWith(
        categoryName: _selectedCategory!,
        amount: amount,
        date: _selectedDate,
        note: note,
        type: _type,
        paymentMethod: _paymentMethod,
      );
      cubit.updateTransaction(updated);
    } else {
      final tx = TransactionModel(
        id: const Uuid().v4(),
        categoryName: _selectedCategory!,
        amount: amount,
        date: _selectedDate,
        note: note,
        type: _type,
        paymentMethod: _paymentMethod,
      );
      cubit.addTransaction(tx);

      // Warn if expense exceeds this month's available money
      final budget = state.budget;
      final monthFunds = budget.availableFundsForMonth(_selectedDate);
      final monthSpent = budget.spentForMonth(_selectedDate);
      if (_type == TransactionType.expense &&
          monthFunds > 0 &&
          monthSpent + amount > monthFunds) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.transactionExceedTotalBudget),
            backgroundColor: ColorManager.warning,
          ),
        );
      }
    }

    Navigator.pop(context);
  }
}
