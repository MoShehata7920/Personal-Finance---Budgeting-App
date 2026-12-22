import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/monthly_check_in_sheet.dart';

class MonthlyCheckInCard extends StatelessWidget {
  final BudgetModel budget;
  final DateTime selectedMonth;

  const MonthlyCheckInCard({
    super.key,
    required this.budget,
    required this.selectedMonth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checkIn = budget.checkInForMonth(selectedMonth);
    final code = budget.currencyCode;

    if (checkIn == null ||
        (!checkIn.hasStartingBalance &&
            !checkIn.hasTargetGoal &&
            !checkIn.hasEndingBalance)) {
      return Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => MonthlyCheckInSheet.show(
            context,
            selectedMonth: selectedMonth,
            existingCheckIn: checkIn,
            currencyCode: code,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ColorManager.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.track_changes_rounded,
                    color: ColorManager.accent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('monthly_checkin'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        context.tr('checkin_empty_sub'),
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
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded, size: 15),
              ],
            ),
          ),
        ),
      );
    }

    final currentBalance = budget.currentMonthBalance(selectedMonth);
    final progress = budget.monthGoalProgress(selectedMonth);
    final delta = budget.monthGoalDelta(selectedMonth);
    final double? changeFromStart = checkIn.startingAmount != null
        ? currentBalance - checkIn.startingAmount!
        : null;

    final bool reachedGoal = delta != null && delta >= 0;
    final Color statusColor = delta == null
        ? ColorManager.primary
        : (reachedGoal
            ? ColorManager.income
            : (progress >= 0.75 ? ColorManager.warning : ColorManager.expense));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        checkIn.hasEndingBalance
                            ? Icons.verified_rounded
                            : Icons.track_changes_rounded,
                        size: 17,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('monthly_checkin'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          checkIn.hasEndingBalance
                              ? '${context.tr('month_closed')}${checkIn.endDate != null ? ' · ${DateFormat('MMM d').format(checkIn.endDate!)}' : ''}'
                              : context.tr('live_tracker'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (delta != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      reachedGoal
                          ? context.tr('goal_met')
                          : '${(progress * 100).round()}% ${context.tr('of_goal')}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Start -> Current/End -> Goal 3-Column Metrics
            Row(
              children: [
                Expanded(
                  child: _CheckInColumn(
                    label: checkIn.startDate != null
                        ? '${context.tr('start')} (${DateFormat('MMM d').format(checkIn.startDate!)})'
                        : context.tr('start'),
                    value: checkIn.startingAmount != null
                        ? CurrencyHelper.format(
                            checkIn.startingAmount!,
                            currencyCode: code,
                            decimals: 0,
                          )
                        : '—',
                  ),
                ),
                Expanded(
                  child: _CheckInColumn(
                    label: checkIn.hasEndingBalance
                        ? context.tr('actual_end')
                        : context.tr('now_est'),
                    value: CurrencyHelper.format(
                      currentBalance,
                      currencyCode: code,
                      decimals: 0,
                    ),
                    valueColor: statusColor,
                    highlight: true,
                  ),
                ),
                Expanded(
                  child: _CheckInColumn(
                    label: context.tr('end_goal'),
                    value: checkIn.targetEndAmount != null
                        ? CurrencyHelper.format(
                            checkIn.targetEndAmount!,
                            currencyCode: code,
                            decimals: 0,
                          )
                        : '—',
                    valueColor: ColorManager.accent,
                  ),
                ),
              ],
            ),

            // Progress Bar toward End-of-Month Goal
            if (checkIn.hasTargetGoal) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: isDark
                      ? ColorManager.darkDivider
                      : ColorManager.lightDivider,
                  color: statusColor,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      reachedGoal
                          ? '${context.tr('ahead_of_goal')} ${CurrencyHelper.format(delta.abs(), currencyCode: code)}'
                          : '${CurrencyHelper.format(delta!.abs(), currencyCode: code)} ${context.tr('away_from_goal')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                  if (changeFromStart != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${CurrencyHelper.format(changeFromStart, currencyCode: code, showSign: true, decimals: 0)} vs start',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: changeFromStart >= 0
                            ? ColorManager.income
                            : ColorManager.expense,
                      ),
                    ),
                  ],
                ],
              ),
            ] else if (changeFromStart != null) ...[
              const SizedBox(height: 10),
              Text(
                'Change since start: ${CurrencyHelper.format(changeFromStart, currencyCode: code, showSign: true)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: changeFromStart >= 0
                      ? ColorManager.income
                      : ColorManager.expense,
                ),
              ),
            ],

            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () => MonthlyCheckInSheet.show(
                      context,
                      selectedMonth: selectedMonth,
                      existingCheckIn: checkIn,
                      currencyCode: code,
                    ),
                    child: Text(context.tr('edit_start_goal'),
                        style: const TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () => MonthlyCheckInSheet.show(
                      context,
                      selectedMonth: selectedMonth,
                      existingCheckIn: checkIn,
                      currencyCode: code,
                      focusEndOfMonth: true,
                    ),
                    child: Text(
                      checkIn.hasEndingBalance
                          ? context.tr('update_end')
                          : context.tr('set_end_balance'),
                      style: const TextStyle(fontSize: 12),
                    ),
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

class _CheckInColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool highlight;

  const _CheckInColumn({
    required this.label,
    required this.value,
    this.valueColor,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: isDark
                ? ColorManager.darkTextSecondary
                : ColorManager.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: highlight ? 16 : 15,
            fontWeight: FontWeight.w800,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
