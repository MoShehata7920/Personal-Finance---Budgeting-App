import 'package:flutter/material.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/debt_sheet.dart';

class DebtsSummaryCard extends StatelessWidget {
  final BudgetModel budget;
  final VoidCallback onManageTap;

  const DebtsSummaryCard({
    super.key,
    required this.budget,
    required this.onManageTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final code = budget.currencyCode;
    final owedToMe = budget.totalOwedToMe;
    final iOwe = budget.totalIOwe;
    final hasAny = budget.debts.isNotEmpty;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onManageTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: ColorManager.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.handshake_outlined,
                  color: ColorManager.accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: !hasAny
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Debts & IOUs',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? ColorManager.darkTextSecondary
                                  : ColorManager.lightTextSecondary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Track money you owe or owed to you',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Owed to Me',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? ColorManager.darkTextSecondary
                                        : ColorManager.lightTextSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  CurrencyHelper.format(
                                    owedToMe,
                                    currencyCode: code,
                                    decimals: 0,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: ColorManager.income,
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            color: isDark
                                ? ColorManager.darkDivider
                                : ColorManager.lightDivider,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'I Owe',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? ColorManager.darkTextSecondary
                                        : ColorManager.lightTextSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  CurrencyHelper.format(
                                    iOwe,
                                    currencyCode: code,
                                    decimals: 0,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: ColorManager.expense,
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () => DebtSheet.show(context),
                icon: const Icon(Icons.add_rounded, size: 20),
                tooltip: 'Add debt or IOU',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
