import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/asset_sheet.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/debt_sheet.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/monthly_check_in_sheet.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';
import 'package:budget_master/features/transactions/presentation/view/widgets/add_transaction_sheet.dart';

class QuickActionSheet extends StatelessWidget {
  const QuickActionSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: context.read<BudgetCubit>(),
        child: const QuickActionSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final budgetState = context.watch<BudgetCubit>().state;
    final currencyCode =
        budgetState is BudgetLoaded ? budgetState.budget.currencyCode : 'USD';
    final selectedMonth = budgetState is BudgetLoaded
        ? budgetState.selectedMonth
        : DateTime.now();
    final existingCheckIn = budgetState is BudgetLoaded
        ? budgetState.budget.checkInForMonth(selectedMonth)
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark
                    ? ColorManager.darkDivider
                    : ColorManager.lightDivider,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('quick_action'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            context.tr('quick_action_sub'),
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? ColorManager.darkTextSecondary
                  : ColorManager.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // Row 1: Expense + Income
          Row(
            children: [
              Expanded(
                child: _QuickTile(
                  icon: Icons.south_west_rounded,
                  title: context.tr('add_expense'),
                  subtitle: context.tr('expense_sub'),
                  color: ColorManager.expense,
                  onTap: () {
                    Navigator.pop(context);
                    AddTransactionSheet.show(
                      context,
                      initialType: TransactionType.expense,
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickTile(
                  icon: Icons.north_east_rounded,
                  title: context.tr('add_income'),
                  subtitle: context.tr('income_sub'),
                  color: ColorManager.income,
                  onTap: () {
                    Navigator.pop(context);
                    AddTransactionSheet.show(
                      context,
                      initialType: TransactionType.income,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: Debt/IOU + Gold & Assets
          Row(
            children: [
              Expanded(
                child: _QuickTile(
                  icon: Icons.handshake_outlined,
                  title: context.tr('debt_iou'),
                  subtitle: context.tr('debt_sub'),
                  color: ColorManager.accent,
                  onTap: () {
                    Navigator.pop(context);
                    DebtSheet.show(context);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickTile(
                  icon: Icons.workspace_premium_rounded,
                  title: context.tr('gold_assets'),
                  subtitle: context.tr('assets_sub'),
                  color: ColorManager.warning,
                  onTap: () {
                    Navigator.pop(context);
                    AssetSheet.show(
                      context,
                      currencyCode: currencyCode,
                      targetMonth: selectedMonth,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Monthly Check-In Banner
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.pop(context);
              MonthlyCheckInSheet.show(
                context,
                selectedMonth: selectedMonth,
                existingCheckIn: existingCheckIn,
                currencyCode: currencyCode,
              );
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ColorManager.primary.withValues(alpha: isDark ? 0.16 : 0.1),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: ColorManager.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: ColorManager.primary,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.track_changes_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('monthly_checkin'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr('checkin_sub'),
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? ColorManager.darkTextSecondary
                                : ColorManager.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 14, color: ColorManager.primary),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.14 : 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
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
}
