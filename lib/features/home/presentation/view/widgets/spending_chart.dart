import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';

enum _ChartRange { week, month }

class SpendingChart extends StatefulWidget {
  final BudgetModel budget;
  final DateTime selectedMonth;

  const SpendingChart({
    super.key,
    required this.budget,
    required this.selectedMonth,
  });

  @override
  State<SpendingChart> createState() => _SpendingChartState();
}

class _SpendingChartState extends State<SpendingChart> {
  _ChartRange _range = _ChartRange.week;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final budget = widget.budget;
    final isMonth = _range == _ChartRange.month;

    final entries = isMonth
        ? budget.dailyExpensesForMonth(widget.selectedMonth)
        : budget.last7DaysExpenses();

    final totalSpent =
        entries.fold<double>(0.0, (sum, entry) => sum + entry.value);
    final maxVal = entries.fold<double>(
      0.0,
      (max, entry) => entry.value > max ? entry.value : max,
    );

    final spots = <FlSpot>[];
    for (int i = 0; i < entries.length; i++) {
      spots.add(FlSpot(i.toDouble(), entries[i].value));
    }

    final now = DateTime.now();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with title + Week/Month switcher
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('spending_trend'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isMonth
                            ? '${DateFormat('MMMM yyyy').format(widget.selectedMonth)} · ${CurrencyHelper.format(totalSpent, currencyCode: budget.currencyCode)}'
                            : '${context.tr('last_7_days')} · ${CurrencyHelper.format(totalSpent, currencyCode: budget.currencyCode)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: totalSpent > 0
                              ? ColorManager.expense
                              : (isDark
                                  ? ColorManager.darkTextSecondary
                                  : ColorManager.lightTextSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark
                        ? ColorManager.darkCardMuted
                        : ColorManager.lightBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? ColorManager.darkDivider
                          : ColorManager.lightDivider,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _RangePill(
                        label: context.tr('week'),
                        selected: !isMonth,
                        onTap: () =>
                            setState(() => _range = _ChartRange.week),
                      ),
                      _RangePill(
                        label: context.tr('month'),
                        selected: isMonth,
                        onTap: () =>
                            setState(() => _range = _ChartRange.month),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            SizedBox(
              height: 185,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (entries.length - 1).toDouble(),
                  minY: 0,
                  maxY: maxVal > 0 ? maxVal * 1.25 : 100,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxVal > 0 ? (maxVal * 1.25) / 3 : 33,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: isDark
                          ? ColorManager.darkDivider
                          : ColorManager.lightDivider,
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => isDark
                          ? ColorManager.darkCardMuted
                          : ColorManager.lightTextPrimary,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final idx = spot.x.toInt().clamp(0, entries.length - 1);
                          final dayLabel = DateFormat(
                                  isMonth ? 'MMM d, yyyy' : 'EEE, MMM d')
                              .format(entries[idx].key);
                          final valLabel = CurrencyHelper.format(
                            spot.y,
                            currencyCode: budget.currencyCode,
                          );
                          return LineTooltipItem(
                            '$dayLabel\n$valLabel',
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= entries.length) {
                            return const SizedBox.shrink();
                          }

                          final day = entries[idx].key;
                          final isToday = day.year == now.year &&
                              day.month == now.month &&
                              day.day == now.day;

                          if (isMonth) {
                            // Show clean spaced ticks: 1, 5, 10, 15, 20, 25, last day
                            final d = day.day;
                            final isLast = idx == entries.length - 1;
                            if (d != 1 && d % 5 != 0 && !isLast) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '$d',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isToday
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: isToday
                                      ? (isDark
                                          ? ColorManager.primaryLight
                                          : ColorManager.primary)
                                      : (isDark
                                          ? ColorManager.darkTextSecondary
                                          : ColorManager.lightTextSecondary),
                                ),
                              ),
                            );
                          }

                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat('E').format(day),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight:
                                    isToday ? FontWeight.w800 : FontWeight.w500,
                                color: isToday
                                    ? (isDark
                                        ? ColorManager.primaryLight
                                        : ColorManager.primary)
                                    : (isDark
                                        ? ColorManager.darkTextSecondary
                                        : ColorManager.lightTextSecondary),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      preventCurveOverShooting: true,
                      color: ColorManager.primary,
                      barWidth: isMonth ? 2.4 : 3,
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, barData) =>
                            !isMonth || spot.y > 0,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(
                          radius: spot.y > 0 ? (isMonth ? 3.2 : 3.8) : 2,
                          color: ColorManager.primary,
                          strokeWidth: 2,
                          strokeColor:
                              isDark ? ColorManager.darkCard : Colors.white,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            ColorManager.primary.withValues(alpha: 0.28),
                            ColorManager.primary.withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RangePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RangePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? ColorManager.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : Colors.grey,
          ),
        ),
      ),
    );
  }
}
