import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/transactions/presentation/view/widgets/add_transaction_sheet.dart';

class TransactionsList extends StatelessWidget {
  final BudgetModel budget;
  final DateTime selectedMonth;

  const TransactionsList({
    super.key,
    required this.budget,
    required this.selectedMonth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final monthTx = budget.transactionsForMonth(selectedMonth)
      ..sort((a, b) => b.date.compareTo(a.date));
    final recent = monthTx.take(5).toList();

    if (recent.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
          child: Column(
            children: [
              Icon(
                Icons.receipt_long_rounded,
                size: 38,
                color: isDark
                    ? ColorManager.darkTextSecondary
                    : ColorManager.lightTextSecondary,
              ),
              const SizedBox(height: 10),
              const Text(
                'No activity this month yet',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap the + button below to record your first expense or income.',
                textAlign: TextAlign.center,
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
      );
    }

    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recent.length,
        separatorBuilder: (_, _) => const Divider(indent: 68),
        itemBuilder: (context, index) {
          final tx = recent[index];
          final cat = budget.findCategory(tx.categoryName);
          final color = cat?.color ??
              (tx.isIncome ? ColorManager.income : ColorManager.expense);
          final icon = cat?.icon ??
              (tx.isIncome
                  ? Icons.north_east_rounded
                  : Icons.south_west_rounded);

          return ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            onTap: () => AddTransactionSheet.show(
              context,
              existingTransaction: tx,
            ),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            title: Text(
              tx.categoryName,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: Text(
              '${tx.note != null && tx.note!.isNotEmpty ? '${tx.note} · ' : ''}${DateFormat('MMM d').format(tx.date)} · ${tx.paymentMethod}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? ColorManager.darkTextSecondary
                    : ColorManager.lightTextSecondary,
              ),
            ),
            trailing: Text(
              CurrencyHelper.format(
                tx.isIncome ? tx.amount : -tx.amount,
                currencyCode: budget.currencyCode,
                showSign: true,
              ),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: tx.isIncome ? ColorManager.income : ColorManager.expense,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          );
        },
      ),
    );
  }
}
