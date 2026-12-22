import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/core/widgets/budget_shimmer.dart';
import 'package:budget_master/core/widgets/month_selector.dart';
import 'package:budget_master/features/budget/data/models/asset_model.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/data/models/debt_model.dart';
import 'package:budget_master/features/budget/data/models/savings_goal_model.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/asset_sheet.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/budget_card.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/debt_sheet.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/savings_goal_sheet.dart';
import 'package:budget_master/features/home/presentation/view/widgets/monthly_check_in_card.dart';
import 'package:budget_master/features/nav_bar/presentation/manager/bottom_nav_cubit.dart';

class BudgetScreenBody extends StatefulWidget {
  const BudgetScreenBody({super.key});

  @override
  State<BudgetScreenBody> createState() => _BudgetScreenBodyState();
}

class _BudgetScreenBodyState extends State<BudgetScreenBody> {
  int _debtFilter = 0; // 0 = All, 1 = Owed to Me, 2 = I Owe, 3 = Settled

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedSegment = context.watch<BottomNavCubit>().state.wealthSubTab;

    return BlocBuilder<BudgetCubit, BudgetState>(
      builder: (context, state) {
        if (state is BudgetError) {
          return Center(child: Text(state.message));
        }
        if (state is! BudgetLoaded) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: BudgetShimmerLoader(),
          );
        }

        final budget = state.budget;
        final month = state.selectedMonth;
        final cubit = context.read<BudgetCubit>();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            // 4-Way Segmented Switcher: Budget | Goals | Assets | Debts
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark
                    ? ColorManager.darkCard
                    : ColorManager.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? ColorManager.darkDivider
                      : ColorManager.lightDivider,
                ),
              ),
              child: Row(
                children: [
                  _SegmentButton(
                    label: context.tr('budget'),
                    icon: Icons.pie_chart_outline_rounded,
                    selected: selectedSegment == 0,
                    onTap: () =>
                        context.read<BottomNavCubit>().setWealthSubTab(0),
                  ),
                  _SegmentButton(
                    label: context.tr('goals'),
                    icon: Icons.savings_outlined,
                    selected: selectedSegment == 1,
                    onTap: () =>
                        context.read<BottomNavCubit>().setWealthSubTab(1),
                  ),
                  _SegmentButton(
                    label: context.tr('assets'),
                    icon: Icons.workspace_premium_outlined,
                    selected: selectedSegment == 2,
                    onTap: () =>
                        context.read<BottomNavCubit>().setWealthSubTab(2),
                  ),
                  _SegmentButton(
                    label: context.tr('debts'),
                    icon: Icons.handshake_outlined,
                    selected: selectedSegment == 3,
                    onTap: () =>
                        context.read<BottomNavCubit>().setWealthSubTab(3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (selectedSegment == 0) ...[
              Center(
                child: MonthSelector(
                  selectedMonth: month,
                  onPrevious: () => cubit.shiftMonth(-1),
                  onNext: () => cubit.shiftMonth(1),
                  onResetToCurrent: () => cubit.selectMonth(DateTime.now()),
                ),
              ),
              const SizedBox(height: 16),
              MonthlyCheckInCard(budget: budget, selectedMonth: month),
              const SizedBox(height: 16),
              BudgetCard(budget: budget, selectedMonth: month),
            ] else if (selectedSegment == 1) ...[
              _buildGoalsSection(context, budget, isDark),
            ] else if (selectedSegment == 2) ...[
              _buildAssetsSection(context, budget, month, isDark),
            ] else ...[
              _buildDebtsSection(context, budget, isDark),
            ],
          ],
        );
      },
    );
  }

  Widget _buildAssetsSection(
    BuildContext context,
    BudgetModel budget,
    DateTime month,
    bool isDark,
  ) {
    final assets = budget.assets;
    final totalAssets = budget.totalAssetsValue;
    final netWorth = budget.totalNetWorthForMonth(month);
    final byType = budget.assetsByType();
    final code = budget.currencyCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Assets Portfolio Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFB45309), Color(0xFFD97706), Color(0xFF92400E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: ColorManager.warning.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Valuable Assets',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF92400E),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () =>
                        AssetSheet.show(context, currencyCode: code),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label:
                        const Text('Add Asset', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                CurrencyHelper.format(totalAssets, currencyCode: code),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Net Worth (Cash + Assets)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      CurrencyHelper.format(netWorth, currencyCode: code),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              if (byType.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: byType.entries.map((e) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${e.key}: ${CurrencyHelper.formatCompact(e.value, currencyCode: code)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),

        if (assets.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ColorManager.warning.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.workspace_premium_rounded,
                        size: 36, color: ColorManager.warning),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Add Gold & Valuable Assets',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Track gold grams, silver, cash reserves, stocks, crypto, or real estate and see your real net worth.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? ColorManager.darkTextSecondary
                          : ColorManager.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () =>
                        AssetSheet.show(context, currencyCode: code),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add First Asset'),
                  ),
                ],
              ),
            ),
          )
        else
          ...assets.map((asset) => _AssetCard(
                asset: asset,
                currencyCode: code,
              )),
      ],
    );
  }

  Widget _buildDebtsSection(
      BuildContext context, BudgetModel budget, bool isDark) {
    final code = budget.currencyCode;
    final owedToMe = budget.totalOwedToMe;
    final iOwe = budget.totalIOwe;
    final netPos = budget.netDebtPosition;

    final filtered = budget.debts.where((d) {
      if (_debtFilter == 1) return d.isOwedToMe && !d.isSettled;
      if (_debtFilter == 2) return d.isIOwe && !d.isSettled;
      if (_debtFilter == 3) return d.isSettled;
      return true;
    }).toList()
      ..sort((a, b) {
        if (a.isSettled != b.isSettled) return a.isSettled ? 1 : -1;
        return b.createdDate.compareTo(a.createdDate);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Debts Summary Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Net Debt Position',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF0F172A),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => DebtSheet.show(context),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label:
                        const Text('Add Entry', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                CurrencyHelper.format(netPos,
                    currencyCode: code, showSign: true),
                style: TextStyle(
                  color: netPos >= 0
                      ? const Color(0xFF6EE7B7)
                      : const Color(0xFFFDA4AF),
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Owed to Me',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 11)),
                          const SizedBox(height: 2),
                          Text(
                            CurrencyHelper.format(owedToMe, currencyCode: code),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF6EE7B7),
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 28, color: Colors.white24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('I Owe',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 11)),
                          const SizedBox(height: 2),
                          Text(
                            CurrencyHelper.format(iOwe, currencyCode: code),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFDA4AF),
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Filter Chips
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _debtFilterChip('All (${budget.debts.length})', 0),
              const SizedBox(width: 8),
              _debtFilterChip('Owed to Me', 1),
              const SizedBox(width: 8),
              _debtFilterChip('I Owe', 2),
              const SizedBox(width: 8),
              _debtFilterChip('Settled', 3),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ColorManager.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.handshake_rounded,
                        size: 36, color: ColorManager.primary),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'No debts or IOUs here',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Keep track of money you lent to friends or money you owe, with due dates and partial payments.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? ColorManager.darkTextSecondary
                          : ColorManager.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => DebtSheet.show(
                          context,
                          initialDirection: DebtDirection.iOwe,
                        ),
                        icon: const Icon(Icons.call_made_rounded, size: 16),
                        label: const Text('I Owe'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () => DebtSheet.show(
                          context,
                          initialDirection: DebtDirection.owedToMe,
                        ),
                        icon: const Icon(Icons.call_received_rounded, size: 16),
                        label: const Text('Owed to Me'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else
          ...filtered.map((debt) => _DebtCard(debt: debt, currencyCode: code)),
      ],
    );
  }

  Widget _debtFilterChip(String label, int index) {
    return ChoiceChip(
      label: Text(label),
      selected: _debtFilter == index,
      visualDensity: VisualDensity.compact,
      onSelected: (_) => setState(() => _debtFilter = index),
    );
  }

  Widget _buildGoalsSection(
      BuildContext context, BudgetModel budget, bool isDark) {
    final goals = budget.savingsGoals;
    final totalSaved = budget.totalSavedInGoals;
    final totalTarget =
        goals.fold<double>(0.0, (sum, g) => sum + g.targetAmount);
    final overallProgress =
        totalTarget > 0 ? (totalSaved / totalTarget).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [ColorManager.accent, ColorManager.accentDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: ColorManager.accent.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Saved in Goals',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: ColorManager.accentDark,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => SavingsGoalSheet.show(
                      context,
                      currencyCode: budget.currencyCode,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label:
                        const Text('New Goal', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                CurrencyHelper.format(
                  totalSaved,
                  currencyCode: budget.currencyCode,
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              if (totalTarget > 0) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: overallProgress,
                    minHeight: 7,
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(overallProgress * 100).toStringAsFixed(0)}% of ${CurrencyHelper.format(totalTarget, currencyCode: budget.currencyCode, decimals: 0)} total target',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),

        if (goals.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ColorManager.accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.savings_rounded,
                        size: 36, color: ColorManager.accent),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Start saving toward a goal',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Create goals for an emergency fund, travel, or a big purchase and track every contribution.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? ColorManager.darkTextSecondary
                          : ColorManager.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => SavingsGoalSheet.show(
                      context,
                      currencyCode: budget.currencyCode,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Create First Goal'),
                  ),
                ],
              ),
            ),
          )
        else
          ...goals.map((goal) => _GoalCard(
                goal: goal,
                currencyCode: budget.currencyCode,
              )),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? ColorManager.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? Colors.white : Colors.grey,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : Colors.grey,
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

class _AssetCard extends StatelessWidget {
  final AssetModel asset;
  final String currencyCode;

  const _AssetCard({
    required this.asset,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final qtyStr = asset.quantity == asset.quantity.roundToDouble()
        ? asset.quantity.toInt().toString()
        : asset.quantity.toStringAsFixed(2);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => AssetSheet.show(
          context,
          existingAsset: asset,
          currencyCode: currencyCode,
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: asset.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(asset.icon, color: asset.color, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            asset.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: asset.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            asset.assetType,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: asset.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$qtyStr ${asset.unit} × ${CurrencyHelper.format(asset.unitPrice, currencyCode: currencyCode)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : ColorManager.lightTextSecondary,
                      ),
                    ),
                    if (asset.note != null && asset.note!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        asset.note!,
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
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyHelper.format(
                      asset.totalValue,
                      currencyCode: currencyCode,
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    DateFormat('MMM d, yy').format(asset.acquiredDate),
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
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final SavingsGoalModel goal;
  final String currencyCode;

  const _GoalCard({
    required this.goal,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pct = (goal.progress * 100).round();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: goal.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(goal.icon, color: goal.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              goal.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (goal.isCompleted) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.verified_rounded,
                                size: 17, color: ColorManager.income),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        goal.isCompleted
                            ? 'Goal completed!'
                            : (goal.targetDate != null
                                ? 'Target: ${DateFormat('MMM d, yyyy').format(goal.targetDate!)}'
                                : '${CurrencyHelper.format(goal.remainingAmount, currencyCode: currencyCode)} to go'),
                        style: TextStyle(
                          fontSize: 12,
                          color: goal.isCompleted
                              ? ColorManager.income
                              : (isDark
                                  ? ColorManager.darkTextSecondary
                                  : ColorManager.lightTextSecondary),
                          fontWeight: goal.isCompleted
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'edit') {
                      SavingsGoalSheet.show(
                        context,
                        existingGoal: goal,
                        currencyCode: currencyCode,
                      );
                    } else if (action == 'delete') {
                      context.read<BudgetCubit>().deleteSavingsGoal(goal.id);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit goal')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete',
                          style: TextStyle(color: ColorManager.expense)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${CurrencyHelper.format(goal.savedAmount, currencyCode: currencyCode)} / ${CurrencyHelper.format(goal.targetAmount, currencyCode: currencyCode, decimals: 0)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  '$pct%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: goal.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: goal.progress,
                minHeight: 8,
                backgroundColor: isDark
                    ? ColorManager.darkDivider
                    : ColorManager.lightDivider,
                color: goal.isCompleted ? ColorManager.income : goal.color,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                  ),
                  onPressed: () => _showContributeDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: const Text('Add Funds'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showContributeDialog(BuildContext context) {
    final controller = TextEditingController();
    final symbol = CurrencyHelper.byCode(currencyCode).symbol.trim();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Add to ${goal.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '$symbol ',
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [25, 50, 100, 250].map((v) {
                return ActionChip(
                  label: Text('+$symbol$v'),
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    final cur = double.tryParse(controller.text) ?? 0;
                    controller.text = (cur + v).toStringAsFixed(0);
                  },
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text.trim());
              if (val != null && val > 0) {
                context.read<BudgetCubit>().contributeToGoal(goal.id, val);
              }
              Navigator.pop(dialogContext);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _DebtCard extends StatelessWidget {
  final DebtModel debt;
  final String currencyCode;

  const _DebtCard({
    required this.debt,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = debt.isSettled
        ? ColorManager.primary
        : (debt.isOwedToMe ? ColorManager.income : ColorManager.expense);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => DebtSheet.show(context, existingDebt: debt),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      debt.isSettled
                          ? Icons.verified_rounded
                          : (debt.isOwedToMe
                              ? Icons.call_received_rounded
                              : Icons.call_made_rounded),
                      color: color,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                debt.personName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                debt.isSettled
                                    ? 'Settled'
                                    : (debt.isOwedToMe
                                        ? 'Owed to Me'
                                        : 'I Owe'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _subtitleText(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: debt.isOverdue
                                ? ColorManager.expense
                                : (isDark
                                    ? ColorManager.darkTextSecondary
                                    : ColorManager.lightTextSecondary),
                            fontWeight: debt.isOverdue
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyHelper.format(
                          debt.isSettled ? debt.amount : debt.remainingAmount,
                          currencyCode: currencyCode,
                        ),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: color,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (!debt.isSettled && debt.paidAmount > 0)
                        Text(
                          'of ${CurrencyHelper.format(debt.amount, currencyCode: currencyCode, decimals: 0)}',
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
              if (debt.paidAmount > 0 && !debt.isSettled) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: debt.progress,
                    minHeight: 6,
                    backgroundColor: isDark
                        ? ColorManager.darkDivider
                        : ColorManager.lightDivider,
                    color: color,
                  ),
                ),
              ],
              if (!debt.isSettled) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                      ),
                      onPressed: () => _showPayDialog(context),
                      child: const Text('Record Payment',
                          style: TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                      ),
                      onPressed: () =>
                          context.read<BudgetCubit>().markDebtSettled(debt.id),
                      child: const Text('Mark Paid',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _subtitleText() {
    final parts = <String>[];
    if (debt.note != null && debt.note!.isNotEmpty) {
      parts.add(debt.note!);
    }
    if (debt.isOverdue && debt.dueDate != null) {
      parts.add('Overdue · ${DateFormat('MMM d').format(debt.dueDate!)}');
    } else if (debt.dueDate != null && !debt.isSettled) {
      parts.add('Due ${DateFormat('MMM d, yyyy').format(debt.dueDate!)}');
    } else {
      parts.add(DateFormat('MMM d, yyyy').format(debt.createdDate));
    }
    return parts.join(' · ');
  }

  void _showPayDialog(BuildContext context) {
    final controller = TextEditingController();
    final symbol = CurrencyHelper.byCode(currencyCode).symbol.trim();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Payment · ${debt.personName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Remaining: ${CurrencyHelper.format(debt.remainingAmount, currencyCode: currencyCode)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Payment Amount',
                prefixText: '$symbol ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text.trim());
              if (val != null && val > 0) {
                context.read<BudgetCubit>().recordDebtPayment(debt.id, val);
              }
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
