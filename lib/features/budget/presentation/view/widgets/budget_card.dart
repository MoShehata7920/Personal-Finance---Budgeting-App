import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/routes_manager.dart';
import 'package:budget_master/core/resources/strings_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/budget_category.dart';

class BudgetCard extends StatelessWidget {
  final BudgetModel budget;
  final DateTime selectedMonth;

  const BudgetCard({
    super.key,
    required this.budget,
    required this.selectedMonth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spent = budget.spentForMonth(selectedMonth);
    final totalBudget = budget.totalBudget;
    final remaining = totalBudget - spent;
    final ratio = totalBudget > 0 ? (spent / totalBudget) : 0.0;
    final clamped = ratio.clamp(0.0, 1.0);
    final isOver = totalBudget > 0 && spent > totalBudget;

    final expenseCategories =
        budget.categories.where((c) => !c.isIncomeCategory).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Monthly Budget Overview Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      AppStrings.totalBudget,
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    TextButton.icon(
                      onPressed: () => _showEditBudgetDialog(context),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  CurrencyHelper.format(
                    totalBudget,
                    currencyCode: budget.currencyCode,
                  ),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: clamped,
                    minHeight: 10,
                    backgroundColor: isDark
                        ? ColorManager.darkDivider
                        : ColorManager.lightDivider,
                    color: isOver
                        ? ColorManager.expense
                        : ratio >= 0.8
                            ? ColorManager.warning
                            : ColorManager.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Spent: ${CurrencyHelper.format(spent, currencyCode: budget.currencyCode)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ColorManager.expense,
                      ),
                    ),
                    Text(
                      isOver
                          ? 'Over: ${CurrencyHelper.format(remaining.abs(), currencyCode: budget.currencyCode)}'
                          : 'Left: ${CurrencyHelper.format(remaining, currencyCode: budget.currencyCode)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isOver
                            ? ColorManager.expense
                            : ColorManager.income,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Category Limits Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              AppStrings.categoryBudgets,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            TextButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, Routes.addCategoryRoute),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (expenseCategories.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Column(
                  children: [
                    const Text('No expense categories yet'),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(
                          context, Routes.addCategoryRoute),
                      child: const Text('Add Category'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...expenseCategories.map((cat) {
            final catSpent =
                budget.categorySpentForMonth(cat.name, selectedMonth);
            return BudgetCategory(
              category: cat,
              spentThisMonth: catSpent,
              currencyCode: budget.currencyCode,
            );
          }),
      ],
    );
  }

  void _showEditBudgetDialog(BuildContext context) {
    final controller = TextEditingController(
      text: budget.totalBudget > 0 ? budget.totalBudget.toStringAsFixed(0) : '',
    );
    final symbol = CurrencyHelper.byCode(budget.currencyCode).symbol.trim();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Set Monthly Budget'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Monthly Budget Amount',
            prefixText: '$symbol ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text.trim());
              if (val != null && val >= 0) {
                context.read<BudgetCubit>().setMonthlyBudget(val);
              }
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
