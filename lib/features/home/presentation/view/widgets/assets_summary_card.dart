import 'package:flutter/material.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/asset_sheet.dart';

class AssetsSummaryCard extends StatelessWidget {
  final BudgetModel budget;
  final DateTime selectedMonth;
  final VoidCallback onManageTap;

  const AssetsSummaryCard({
    super.key,
    required this.budget,
    required this.selectedMonth,
    required this.onManageTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final code = budget.currencyCode;
    final assetsValue = budget.totalAssetsValue;
    final netWorth = budget.totalNetWorthForMonth(selectedMonth);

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
                  color: ColorManager.warning.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: ColorManager.warning,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      budget.assets.isEmpty
                          ? 'Gold & Valuable Assets'
                          : 'Assets (${budget.assets.length}) · Net Worth ${CurrencyHelper.formatCompact(netWorth, currencyCode: code)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : ColorManager.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      budget.assets.isEmpty
                          ? 'Track gold, cash reserves & investments'
                          : CurrencyHelper.format(assetsValue,
                              currencyCode: code),
                      style: TextStyle(
                        fontSize: budget.assets.isEmpty ? 14 : 18,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () => AssetSheet.show(
                  context,
                  currencyCode: code,
                ),
                icon: const Icon(Icons.add_rounded, size: 20),
                tooltip: 'Add asset',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
