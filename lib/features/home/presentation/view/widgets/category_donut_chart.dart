import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/strings_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';

class CategoryDonutChart extends StatelessWidget {
  final BudgetModel budget;
  final DateTime selectedMonth;

  const CategoryDonutChart({
    super.key,
    required this.budget,
    required this.selectedMonth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spendingMap = budget.spendingByCategoryForMonth(selectedMonth);
    final totalSpent =
        spendingMap.values.fold<double>(0.0, (sum, val) => sum + val);

    if (spendingMap.isEmpty || totalSpent <= 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ColorManager.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.donut_large_rounded,
                    color: ColorManager.primary, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      AppStrings.categoryBreakdown,
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Add an expense this month to see your category breakdown.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : ColorManager.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final sortedEntries = spendingMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.categoryBreakdown,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 130,
                  height: 130,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2.5,
                          centerSpaceRadius: 42,
                          sections: List.generate(sortedEntries.length, (i) {
                            final entry = sortedEntries[i];
                            final cat = budget.findCategory(entry.key);
                            final color =
                                cat?.color ?? ColorManager.categoryColorAt(i);
                            return PieChartSectionData(
                              value: entry.value,
                              color: color,
                              radius: 20,
                              showTitle: false,
                            );
                          }),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark
                                  ? ColorManager.darkTextSecondary
                                  : ColorManager.lightTextSecondary,
                            ),
                          ),
                          Text(
                            CurrencyHelper.formatCompact(
                              totalSpent,
                              currencyCode: budget.currencyCode,
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: sortedEntries.take(5).map((entry) {
                      final idx = sortedEntries.indexOf(entry);
                      final cat = budget.findCategory(entry.key);
                      final color =
                          cat?.color ?? ColorManager.categoryColorAt(idx);
                      final pct = ((entry.value / totalSpent) * 100).round();

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entry.key,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '$pct%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? ColorManager.darkTextSecondary
                                    : ColorManager.lightTextSecondary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              CurrencyHelper.format(
                                entry.value,
                                currencyCode: budget.currencyCode,
                                decimals: 0,
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
