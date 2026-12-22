import 'package:flutter/material.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';

class BudgetProgress extends StatelessWidget {
  final BudgetModel budget;
  final DateTime selectedMonth;

  const BudgetProgress({
    super.key,
    required this.budget,
    required this.selectedMonth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expenseCategories = budget.categories
        .where((c) => !c.isIncomeCategory && c.totalAmount > 0)
        .toList();

    if (expenseCategories.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(
            'Set monthly limits on your categories in the Plan tab to track budget health here.',
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? ColorManager.darkTextSecondary
                  : ColorManager.lightTextSecondary,
            ),
          ),
        ),
      );
    }

    // Sort by highest usage ratio so categories needing attention appear first
    expenseCategories.sort((a, b) {
      final ratioA = budget.categorySpentForMonth(a.name, selectedMonth) /
          (a.totalAmount > 0 ? a.totalAmount : 1);
      final ratioB = budget.categorySpentForMonth(b.name, selectedMonth) /
          (b.totalAmount > 0 ? b.totalAmount : 1);
      return ratioB.compareTo(ratioA);
    });

    final topCategories = expenseCategories.take(4).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: List.generate(topCategories.length, (i) {
            final cat = topCategories[i];
            final spent = budget.categorySpentForMonth(cat.name, selectedMonth);
            final ratio =
                cat.totalAmount > 0 ? (spent / cat.totalAmount) : 0.0;
            final clamped = ratio.clamp(0.0, 1.0);
            final barColor = ratio >= 1.0
                ? ColorManager.expense
                : ratio >= 0.8
                    ? ColorManager.warning
                    : cat.color;

            return Padding(
              padding:
                  EdgeInsets.only(bottom: i == topCategories.length - 1 ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(cat.icon, size: 17, color: cat.color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          cat.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${CurrencyHelper.format(spent, currencyCode: budget.currencyCode, decimals: 0)} / ${CurrencyHelper.format(cat.totalAmount, currencyCode: budget.currencyCode, decimals: 0)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ratio >= 1.0
                              ? ColorManager.expense
                              : (isDark
                                  ? ColorManager.darkTextSecondary
                                  : ColorManager.lightTextSecondary),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: clamped,
                      minHeight: 7,
                      backgroundColor: isDark
                          ? ColorManager.darkDivider
                          : ColorManager.lightDivider,
                      color: barColor,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
