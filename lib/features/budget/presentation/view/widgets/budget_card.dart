import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/routes_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/asset_sheet.dart';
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

  String _formatMonthKey(String? key) {
    if (key == null || !key.contains('-')) return '';
    final parts = key.split('-');
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (y == null || m == null) return key;
    return DateFormat('MMM yyyy').format(DateTime(y, m));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final code = budget.currencyCode;
    final availableFunds = budget.availableFundsForMonth(selectedMonth);
    final spent = budget.spentForMonth(selectedMonth);
    final converted = budget.convertedToAssetsForMonth(selectedMonth);
    final remaining = availableFunds - spent - converted;
    final totalOut = spent + converted;
    final ratio = availableFunds > 0 ? (totalOut / availableFunds) : 0.0;
    final clamped = ratio.clamp(0.0, 1.0);
    final isOver = availableFunds > 0 && remaining < 0;

    final checkIn = budget.checkInForMonth(selectedMonth);
    final prevMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
    final prevRemaining = budget.previousMonthRemaining(selectedMonth);
    final showRolloverPrompt =
        prevRemaining > 0 && !(checkIn?.hasCarriedOver ?? false);

    final monthIncomes = budget.incomesForMonth(selectedMonth);
    final expenseCategories =
        budget.categories.where((c) => !c.isIncomeCategory).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Smart 1-Tap Rollover Banner from Previous Month
        if (showRolloverPrompt) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ColorManager.primary.withValues(alpha: isDark ? 0.16 : 0.1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: ColorManager.primary.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: ColorManager.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.redo_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          CurrencyHelper.format(prevRemaining,
                              currencyCode: code),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: ColorManager.primary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Text(
                        '${context.tr('rollover_prompt')} ${DateFormat('MMMM yyyy').format(prevMonth)}',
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
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 9),
                  ),
                  onPressed: () => context
                      .read<BudgetCubit>()
                      .carryOverFromPreviousMonth(selectedMonth),
                  child: Text(context.tr('rollover_action'),
                      style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // This Month's Funds Card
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
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    CurrencyHelper.format(availableFunds, currencyCode: code),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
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
                if (converted > 0) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: ColorManager.warning.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.workspace_premium_rounded,
                                size: 15, color: ColorManager.warning),
                            const SizedBox(width: 6),
                            Text(
                              context.tr('converted_to_assets'),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: ColorManager.warning,
                              ),
                            ),
                          ],
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '-${CurrencyHelper.format(converted, currencyCode: code)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: ColorManager.warning,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ColorManager.warning,
                      side: BorderSide(
                          color: ColorManager.warning.withValues(alpha: 0.6)),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () => AssetSheet.show(
                      context,
                      currencyCode: code,
                      initialConvertFromMonth: true,
                      targetMonth: selectedMonth,
                    ),
                    icon: const Icon(Icons.currency_exchange_rounded, size: 17),
                    label: Text(
                      context.tr('convert_to_asset'),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Money Added This Month (including Declared Carry-Over + Start Money + Dated Incomes)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr('money_received_this_month'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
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
            !(checkIn?.hasStartingBalance ?? false) &&
            !(checkIn?.hasCarriedOver ?? false))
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
                // 1. Declared Rollover from Previous Month
                if (checkIn != null && checkIn.hasCarriedOver) ...[
                  ListTile(
                    dense: true,
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: ColorManager.accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(Icons.redo_rounded,
                          color: ColorManager.accent, size: 19),
                    ),
                    title: Text(
                      '${context.tr('carried_over_from')} ${_formatMonthKey(checkIn.carriedOverFromMonth)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    subtitle: Text(
                      DateFormat('MMMM yyyy').format(selectedMonth),
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            CurrencyHelper.format(
                              checkIn.carriedOverAmount!,
                              currencyCode: code,
                              showSign: true,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: ColorManager.accent,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 16),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => context
                              .read<BudgetCubit>()
                              .clearCarriedOver(selectedMonth),
                        ),
                      ],
                    ),
                  ),
                  if (checkIn.hasStartingBalance || monthIncomes.isNotEmpty)
                    const Divider(indent: 62),
                ],

                // 2. Starting Money
                if (checkIn != null && checkIn.hasStartingBalance) ...[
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
                    trailing: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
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
                  ),
                  if (monthIncomes.isNotEmpty) const Divider(indent: 62),
                ],

                // 3. Dated Income Entries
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
                        trailing: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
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
