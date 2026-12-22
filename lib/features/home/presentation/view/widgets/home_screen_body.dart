import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/core/widgets/app_guide_sheet.dart';
import 'package:budget_master/core/widgets/budget_shimmer.dart';
import 'package:budget_master/core/widgets/month_selector.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/home/presentation/view/widgets/balance_card.dart';
import 'package:budget_master/features/home/presentation/view/widgets/budget_progress.dart';
import 'package:budget_master/features/home/presentation/view/widgets/category_donut_chart.dart';
import 'package:budget_master/features/home/presentation/view/widgets/insights_strip.dart';
import 'package:budget_master/features/home/presentation/view/widgets/monthly_check_in_card.dart';
import 'package:budget_master/features/home/presentation/view/widgets/section_title.dart';
import 'package:budget_master/features/home/presentation/view/widgets/spending_chart.dart';
import 'package:budget_master/features/home/presentation/view/widgets/transactions_list.dart';
import 'package:budget_master/features/nav_bar/presentation/manager/bottom_nav_cubit.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';
import 'package:budget_master/features/transactions/presentation/view/widgets/add_transaction_sheet.dart';

class HomeScreenBody extends StatelessWidget {
  const HomeScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<BudgetCubit, BudgetState>(
      builder: (context, state) {
        if (state is BudgetLoaded) {
          final budget = state.budget;
          final month = state.selectedMonth;
          final cubit = context.read<BudgetCubit>();
          final navCubit = context.read<BottomNavCubit>();
          final code = budget.currencyCode;

          return RefreshIndicator(
            onRefresh: () => cubit.loadBudgetData(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [
                // Month Switcher
                Center(
                  child: MonthSelector(
                    selectedMonth: month,
                    onPrevious: () => cubit.shiftMonth(-1),
                    onNext: () => cubit.shiftMonth(1),
                    onResetToCurrent: () => cubit.selectMonth(DateTime.now()),
                  ),
                ),
                const SizedBox(height: 14),

                // First-time user dismissible Quick App Tour banner
                const _QuickTourBanner(),

                // Hero Wealth Balance Card (Tap pill to switch Cash <-> Net Worth)
                BalanceCard(
                  budget: budget,
                  selectedMonth: month,
                  onBudgetTap: () => navCubit.openWealthSubTab(0),
                ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.06, end: 0),
                const SizedBox(height: 14),

                // Quick Action Pills
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.south_west_rounded,
                        label: context.tr('add_expense'),
                        color: ColorManager.expense,
                        onTap: () => AddTransactionSheet.show(
                          context,
                          initialType: TransactionType.expense,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.north_east_rounded,
                        label: context.tr('add_income'),
                        color: ColorManager.income,
                        onTap: () => AddTransactionSheet.show(
                          context,
                          initialType: TransactionType.income,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Monthly Start / End Balance & Desired Goal Tracker
                MonthlyCheckInCard(budget: budget, selectedMonth: month),
                const SizedBox(height: 14),

                // Compact 2-Column Wealth Snapshot (Figma Design: Deep-Links to Assets & Debts)
                Row(
                  children: [
                    Expanded(
                      child: _SnapshotTile(
                        badgeLabel: context.tr('gold_assets'),
                        badgeColor: ColorManager.warning,
                        value: CurrencyHelper.format(
                          budget.totalAssetsValue,
                          currencyCode: code,
                          decimals: 0,
                        ),
                        subtitle:
                            '${budget.assets.length} · ${context.tr('tap_to_view')}',
                        isDark: isDark,
                        onTap: () => navCubit.openWealthSubTab(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SnapshotTile(
                        badgeLabel: context.tr('debt_iou'),
                        badgeColor: ColorManager.accent,
                        value: CurrencyHelper.format(
                          budget.netDebtPosition,
                          currencyCode: code,
                          decimals: 0,
                          showSign: true,
                        ),
                        valueColor: budget.netDebtPosition >= 0
                            ? ColorManager.income
                            : ColorManager.expense,
                        subtitle:
                            '+${CurrencyHelper.formatCompact(budget.totalOwedToMe, currencyCode: code)} / -${CurrencyHelper.formatCompact(budget.totalIOwe, currencyCode: code)}',
                        isDark: isDark,
                        onTap: () => navCubit.openWealthSubTab(3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Smart Insights KPI Strip
                InsightsStrip(budget: budget, selectedMonth: month),
                const SizedBox(height: 18),

                // Category Donut Chart
                CategoryDonutChart(budget: budget, selectedMonth: month),
                const SizedBox(height: 16),

                // Spending Trend (Week / All Month toggle)
                SpendingChart(budget: budget, selectedMonth: month),
                const SizedBox(height: 22),

                // Recent Activity
                SectionTitle(
                  title: context.tr('recent_activity'),
                  actionLabel: context.tr('see_all'),
                  onActionTap: () => navCubit.changeTab(1),
                ),
                TransactionsList(budget: budget, selectedMonth: month),
                const SizedBox(height: 22),

                // Budget Health
                SectionTitle(
                  title: context.tr('budget_health'),
                  actionLabel: context.tr('manage'),
                  onActionTap: () => navCubit.openWealthSubTab(0),
                ),
                BudgetProgress(budget: budget, selectedMonth: month),
              ],
            ),
          );
        } else if (state is BudgetError) {
          return Center(child: Text(state.message));
        } else {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: BudgetShimmerLoader(),
          );
        }
      },
    );
  }
}

class _SnapshotTile extends StatelessWidget {
  final String badgeLabel;
  final Color badgeColor;
  final String value;
  final Color? valueColor;
  final String subtitle;
  final bool isDark;
  final VoidCallback onTap;

  const _SnapshotTile({
    required this.badgeLabel,
    required this.badgeColor,
    required this.value,
    this.valueColor,
    required this.subtitle,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: valueColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 3),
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
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? ColorManager.darkCard : ColorManager.lightSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isDark ? ColorManager.darkDivider : ColorManager.lightDivider,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTourBanner extends StatefulWidget {
  const _QuickTourBanner();

  @override
  State<_QuickTourBanner> createState() => _QuickTourBannerState();
}

class _QuickTourBannerState extends State<_QuickTourBanner> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final seen = await AppGuideSheet.hasSeenGuide();
    if (!seen && mounted) {
      setState(() => _visible = true);
    }
  }

  Future<void> _dismiss() async {
    await AppGuideSheet.markSeen();
    if (mounted) setState(() => _visible = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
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
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: ColorManager.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('guide_banner_title'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.tr('guide_banner_sub'),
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
            const SizedBox(width: 6),
            TextButton(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () async {
                await AppGuideSheet.show(context);
                if (mounted) setState(() => _visible = false);
              },
              child: Text(
                context.tr('start_tour'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              onPressed: _dismiss,
              icon: const Icon(Icons.close_rounded, size: 17),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}
