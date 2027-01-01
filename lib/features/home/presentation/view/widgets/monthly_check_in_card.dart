import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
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
            !checkIn.hasCarriedOver &&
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
    final effectiveTarget = budget.effectiveTargetForMonth(selectedMonth);
    final convertedToAssets = budget.convertedToAssetsForMonth(selectedMonth);
    final progress = budget.monthGoalProgress(selectedMonth);
    final delta = budget.monthGoalDelta(selectedMonth);
    final totalStartAndCarry = (checkIn.startingAmount ?? 0.0) +
        (checkIn.carriedOverAmount ?? 0.0);
    final double? changeFromStart =
        (checkIn.hasStartingBalance || checkIn.hasCarriedOver)
            ? currentBalance - totalStartAndCarry
            : null;

    // Detect if this is a "preserve / spending floor" goal (start >= goal)
    // vs a "grow / save up" goal (goal > start).
    final bool isPreserveGoal =
        (checkIn.hasStartingBalance || checkIn.hasCarriedOver) &&
            effectiveTarget != null &&
            totalStartAndCarry >= effectiveTarget;

    final bool reachedGoal = delta != null && delta >= 0;
    final bool isOverspentBelowGoal =
        delta != null && delta < 0 && (isPreserveGoal || (changeFromStart ?? 0) < 0);

    final Color statusColor = delta == null
        ? ColorManager.primary
        : (reachedGoal
            ? ColorManager.income
            : (isOverspentBelowGoal
                ? ColorManager.expense
                : (progress >= 0.75
                    ? ColorManager.warning
                    : ColorManager.primary)));

    final String badgeText = delta == null
        ? ''
        : (isOverspentBelowGoal
            ? context.tr('below_goal_badge')
            : (reachedGoal
                ? (isPreserveGoal
                    ? context.tr('on_track_badge')
                    : context.tr('goal_met'))
                : '${(progress * 100).round()}% ${context.tr('of_goal')}'));

    // Progress bar ratio: for preserve goals when overspent, show full red warning bar
    final double barValue = isOverspentBelowGoal ? 1.0 : progress;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isOverspentBelowGoal
              ? ColorManager.expense.withValues(alpha: 0.65)
              : (isDark ? ColorManager.darkDivider : ColorManager.lightDivider),
          width: isOverspentBelowGoal ? 1.5 : 1,
        ),
      ),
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
                        color: statusColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isOverspentBelowGoal
                            ? Icons.warning_amber_rounded
                            : (checkIn.hasEndingBalance
                                ? Icons.verified_rounded
                                : Icons.track_changes_rounded),
                        size: 18,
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
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isOverspentBelowGoal
                          ? ColorManager.expense
                          : statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isOverspentBelowGoal ? Colors.white : statusColor,
                      ),
                    ),
                  ),
              ],
            ),

            // Prominent Overspending Alert Banner when user drops below end-of-month goal
            if (isOverspentBelowGoal) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: ColorManager.expense
                      .withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: ColorManager.expense.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: ColorManager.expense, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${context.tr('overspent_below_goal')} ${CurrencyHelper.format(delta.abs(), currencyCode: code)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: ColorManager.expense,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Start -> Current/End -> Goal 3-Column Metrics
            Row(
              children: [
                Expanded(
                  child: _CheckInColumn(
                    label: checkIn.startDate != null
                        ? '${context.tr('start')} (${DateFormat('MMM d').format(checkIn.startDate!)})'
                        : context.tr('start'),
                    value: (checkIn.hasStartingBalance || checkIn.hasCarriedOver)
                        ? CurrencyHelper.format(
                            totalStartAndCarry,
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
                    value: effectiveTarget != null
                        ? CurrencyHelper.format(
                            effectiveTarget,
                            currencyCode: code,
                            decimals: 0,
                          )
                        : '—',
                    valueColor: ColorManager.accent,
                  ),
                ),
              ],
            ),

            // Show clear note whenever cash was converted into assets & adjusted the goal
            if (convertedToAssets > 0) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: ColorManager.warning
                      .withValues(alpha: isDark ? 0.16 : 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.workspace_premium_rounded,
                        size: 15, color: ColorManager.warning),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${context.tr('goal_adjusted_assets')} -${CurrencyHelper.format(convertedToAssets, currencyCode: code, decimals: 0)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: ColorManager.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Progress Bar + Status Line
            if (checkIn.hasTargetGoal) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: barValue,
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
                      isOverspentBelowGoal
                          ? '${context.tr('below_goal_badge')} (-${CurrencyHelper.format(delta.abs(), currencyCode: code, decimals: 0)})'
                          : (reachedGoal
                              ? '${isPreserveGoal ? context.tr('safe_above_goal') : context.tr('ahead_of_goal')} ${CurrencyHelper.format(delta.abs(), currencyCode: code)}'
                              : '${CurrencyHelper.format(delta!.abs(), currencyCode: code)} ${context.tr('away_from_goal')}'),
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
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '${CurrencyHelper.format(changeFromStart, currencyCode: code, showSign: true, decimals: 0)} ${context.tr('vs_start')}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: changeFromStart >= 0
                              ? ColorManager.income
                              : ColorManager.expense,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ] else if (changeFromStart != null) ...[
              const SizedBox(height: 10),
              Text(
                '${CurrencyHelper.format(changeFromStart, currencyCode: code, showSign: true)} ${context.tr('vs_start')}',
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
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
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
        ),
      ],
    );
  }
}
