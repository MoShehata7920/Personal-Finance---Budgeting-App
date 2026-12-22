import 'package:flutter/material.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';

class BalanceCard extends StatefulWidget {
  final BudgetModel budget;
  final DateTime selectedMonth;
  final VoidCallback? onBudgetTap;

  const BalanceCard({
    super.key,
    required this.budget,
    required this.selectedMonth,
    this.onBudgetTap,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  bool _showNetWorth = false;

  @override
  Widget build(BuildContext context) {
    final budget = widget.budget;
    final selectedMonth = widget.selectedMonth;
    final income = budget.incomeForMonth(selectedMonth);
    final availableFunds = budget.availableFundsForMonth(selectedMonth);
    final spent = budget.spentForMonth(selectedMonth);
    final currentCash = budget.currentMonthBalance(selectedMonth);
    final totalNetWorth = budget.totalNetWorthForMonth(selectedMonth);
    final remaining = availableFunds - spent;
    final double usageRatio = availableFunds > 0
        ? (spent / availableFunds).clamp(0.0, 1.0)
        : 0.0;
    final bool isOverBudget = availableFunds > 0 && spent > availableFunds;

    final heroValue = _showNetWorth ? totalNetWorth : currentCash;
    final heroTitle = _showNetWorth
        ? context.tr('total_net_worth')
        : context.tr('net_balance');

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F766E),
            Color(0xFF0D9488),
            Color(0xFF115E59),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: ColorManager.primary.withValues(alpha: 0.28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: -28,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -36,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        heroTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () =>
                          setState(() => _showNetWorth = !_showNetWorth),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.swap_horiz_rounded,
                                size: 14, color: Colors.white),
                            const SizedBox(width: 5),
                            Text(
                              _showNetWorth
                                  ? context.tr('net_balance')
                                  : '${context.tr('net_worth_short')}: ${CurrencyHelper.formatCompact(totalNetWorth, currencyCode: budget.currencyCode)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    CurrencyHelper.format(
                      heroValue,
                      currencyCode: budget.currencyCode,
                    ),
                    key: ValueKey(_showNetWorth),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.0,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Income & Expense Split Row
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricChip(
                          icon: Icons.north_east_rounded,
                          iconBg: ColorManager.income.withValues(alpha: 0.25),
                          iconColor: const Color(0xFF6EE7B7),
                          label: context.tr('income'),
                          value: CurrencyHelper.format(
                            income,
                            currencyCode: budget.currencyCode,
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricChip(
                          icon: Icons.south_west_rounded,
                          iconBg: ColorManager.expense.withValues(alpha: 0.28),
                          iconColor: const Color(0xFFFDA4AF),
                          label: context.tr('expenses'),
                          value: CurrencyHelper.format(
                            spent,
                            currencyCode: budget.currencyCode,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (availableFunds > 0) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          isOverBudget
                              ? '${context.tr('over_budget_by')} ${CurrencyHelper.format(remaining.abs(), currencyCode: budget.currencyCode)}'
                              : '${CurrencyHelper.format(remaining, currencyCode: budget.currencyCode)} ${context.tr('left_to_spend')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isOverBudget
                                ? const Color(0xFFFDA4AF)
                                : Colors.white.withValues(alpha: 0.88),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(usageRatio * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: usageRatio,
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      color: isOverBudget
                          ? const Color(0xFFFDA4AF)
                          : usageRatio > 0.8
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFF6EE7B7),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;

  const _MetricChip({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: iconColor, size: 17),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
