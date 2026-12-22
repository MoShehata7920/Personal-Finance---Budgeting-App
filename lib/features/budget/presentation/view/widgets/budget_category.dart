import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/category/data/models/category_model.dart';

class BudgetCategory extends StatelessWidget {
  final CategoryBudget category;
  final double spentThisMonth;
  final String currencyCode;

  const BudgetCategory({
    super.key,
    required this.category,
    required this.spentThisMonth,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final limit = category.totalAmount;
    final ratio = limit > 0 ? (spentThisMonth / limit) : 0.0;
    final clamped = ratio.clamp(0.0, 1.0);
    final isOver = limit > 0 && spentThisMonth > limit;
    final remaining = limit - spentThisMonth;

    final statusColor = isOver
        ? ColorManager.expense
        : ratio >= 0.8
            ? ColorManager.warning
            : category.color;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showEditLimitDialog(context),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: category.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(category.icon, color: category.color, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          limit > 0
                              ? (isOver
                                  ? 'Over by ${CurrencyHelper.format(remaining.abs(), currencyCode: currencyCode)}'
                                  : '${CurrencyHelper.format(remaining, currencyCode: currencyCode)} left')
                              : 'Tap to set a monthly limit',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isOver ? FontWeight.w700 : FontWeight.w500,
                            color: isOver
                                ? ColorManager.expense
                                : (isDark
                                    ? ColorManager.darkTextSecondary
                                    : ColorManager.lightTextSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyHelper.format(
                          spentThisMonth,
                          currencyCode: currencyCode,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (limit > 0)
                        Text(
                          'of ${CurrencyHelper.format(limit, currencyCode: currencyCode, decimals: 0)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? ColorManager.darkTextSecondary
                                : ColorManager.lightTextSecondary,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (limit > 0) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: clamped,
                    minHeight: 7,
                    backgroundColor: isDark
                        ? ColorManager.darkDivider
                        : ColorManager.lightDivider,
                    color: statusColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showEditLimitDialog(BuildContext context) {
    final controller = TextEditingController(
      text: category.totalAmount > 0
          ? category.totalAmount.toStringAsFixed(0)
          : '',
    );
    final symbol = CurrencyHelper.byCode(currencyCode).symbol.trim();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${category.name} Limit'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Monthly Limit',
            prefixText: '$symbol ',
            hintText: '0 for no limit',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text.trim()) ?? 0.0;
              context.read<BudgetCubit>().updateCategory(
                    category.name,
                    category.copyWith(totalAmount: val.clamp(0.0, double.infinity)),
                  );
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
