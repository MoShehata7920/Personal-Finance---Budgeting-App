import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/routes_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/budget_category.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';
import 'package:budget_master/features/transactions/presentation/view/widgets/add_transaction_sheet.dart';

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
    final code = budget.currencyCode;
    final availableFunds = budget.availableFundsForMonth(selectedMonth);
    final spent = budget.spentForMonth(selectedMonth);
    final remaining = availableFunds - spent;
    final ratio = availableFunds > 0 ? (spent / availableFunds) : 0.0;
    final clamped = ratio.clamp(0.0, 1.0);
    final isOver = availableFunds > 0 && spent > availableFunds;

    final checkIn = budget.checkInForMonth(selectedMonth);
    final monthIncomes = budget.incomesForMonth(selectedMonth);
    final expenseCategories =
        budget.categories.where((c) => !c.isIncomeCategory).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // This Month's Funds (Calculated strictly from this month's start money + income)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        context.tr('month_money'),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorManager.income,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => AddTransactionSheet.show(
                        context,
                        initialType: TransactionType.income,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: Text(context.tr('add_money'),
                          style: const TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  CurrencyHelper.format(availableFunds, currencyCode: code),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('month_money_sub'),
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? ColorManager.darkTextSecondary
                        : ColorManager.lightTextSecondary,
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
                      '${context.tr('spent')}: ${CurrencyHelper.format(spent, currencyCode: code)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ColorManager.expense,
                      ),
                    ),
                    Text(
                      isOver
                          ? '${context.tr('over')}: ${CurrencyHelper.format(remaining.abs(), currencyCode: code)}'
                          : '${context.tr('left')}: ${CurrencyHelper.format(remaining, currencyCode: code)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color:
                            isOver ? ColorManager.expense : ColorManager.income,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Money Added This Month (with exact insert dates!)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr('money_received_this_month'),
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            TextButton.icon(
              onPressed: () => AddTransactionSheet.show(
                context,
                initialType: TransactionType.income,
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: Text(context.tr('add')),
            ),
          ],
        ),
        const SizedBox(height: 6),

        if (monthIncomes.isEmpty &&
            (checkIn == null || !checkIn.hasStartingBalance))
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ColorManager.income.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.payments_outlined,
                        color: ColorManager.income, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.tr('no_money_added_month'),
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : ColorManager.lightTextSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: [
                if (checkIn != null && checkIn.hasStartingBalance)
                  ListTile(
                    dense: true,
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: ColorManager.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(Icons.flag_rounded,
                          color: ColorManager.primary, size: 19),
                    ),
                    title: Text(
                      context.tr('starting_money'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    subtitle: Text(
                      checkIn.startDate != null
                          ? DateFormat('MMM dd, yyyy')
                              .format(checkIn.startDate!)
                          : DateFormat('MMMM yyyy').format(selectedMonth),
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: Text(
                      CurrencyHelper.format(
                        checkIn.startingAmount!,
                        currencyCode: code,
                        showSign: true,
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: ColorManager.primary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                if (checkIn != null &&
                    checkIn.hasStartingBalance &&
                    monthIncomes.isNotEmpty)
                  const Divider(indent: 62),
                ...List.generate(monthIncomes.length, (i) {
                  final inc = monthIncomes[i];
                  return Column(
                    children: [
                      ListTile(
                        dense: true,
                        onTap: () => AddTransactionSheet.show(
                          context,
                          existingTransaction: inc,
                        ),
                        leading: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: ColorManager.income.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(Icons.north_east_rounded,
                              color: ColorManager.income, size: 19),
                        ),
                        title: Text(
                          inc.note != null && inc.note!.isNotEmpty
                              ? '${inc.categoryName} · ${inc.note}'
                              : inc.categoryName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        subtitle: Text(
                          '${DateFormat('MMM dd, yyyy · h:mm a').format(inc.date)} · ${inc.paymentMethod}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: Text(
                          CurrencyHelper.format(
                            inc.amount,
                            currencyCode: code,
                            showSign: true,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: ColorManager.income,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      if (i != monthIncomes.length - 1)
                        const Divider(indent: 62),
                    ],
                  );
                }),
              ],
            ),
          ),

        const SizedBox(height: 22),

        // Category Limits Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr('category_limits'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            TextButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, Routes.addCategoryRoute),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(context.tr('add')),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (expenseCategories.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.addCategoryRoute),
                  child: Text(context.tr('add')),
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
              currencyCode: code,
            );
          }),
      ],
    );
  }
}
