import 'package:flutter/material.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';

class InsightsStrip extends StatelessWidget {
  final BudgetModel budget;
  final DateTime selectedMonth;

  const InsightsStrip({
    super.key,
    required this.budget,
    required this.selectedMonth,
  });

  @override
  Widget build(BuildContext context) {
    final safeDaily = budget.safeDailySpendRemaining(selectedMonth);
    final avgDaily = budget.dailyAverageSpend(selectedMonth);
    final savingsRate = budget.savingsRateForMonth(selectedMonth);
    final savingsPct = (savingsRate * 100).round();

    return Row(
      children: [
        Expanded(
          child: _InsightCard(
            icon: Icons.shield_outlined,
            iconColor: ColorManager.primary,
            title: context.tr('safe_per_day'),
            value: CurrencyHelper.format(
              safeDaily,
              currencyCode: budget.currencyCode,
              decimals: 0,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _InsightCard(
            icon: Icons.local_fire_department_outlined,
            iconColor: ColorManager.warning,
            title: context.tr('avg_per_day'),
            value: CurrencyHelper.format(
              avgDaily,
              currencyCode: budget.currencyCode,
              decimals: 0,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _InsightCard(
            icon: Icons.savings_outlined,
            iconColor: savingsPct >= 0 ? ColorManager.income : ColorManager.expense,
            title: context.tr('saved'),
            value: '$savingsPct%',
          ),
        ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;

  const _InsightCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? ColorManager.darkTextSecondary
                    : ColorManager.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
