import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/core/widgets/budget_shimmer.dart';
import 'package:budget_master/core/widgets/month_selector.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/transactions/data/models/transactions_model.dart';
import 'package:budget_master/features/transactions/presentation/view/widgets/add_transaction_sheet.dart';

enum _TypeFilter { all, expense, income }

class TransactionsScreenBody extends StatefulWidget {
  const TransactionsScreenBody({super.key});

  @override
  State<TransactionsScreenBody> createState() => _TransactionsScreenBodyState();
}

class _TransactionsScreenBodyState extends State<TransactionsScreenBody> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterCategory = 'All';
  _TypeFilter _typeFilter = _TypeFilter.all;
  bool _showAllTime = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _dayHeaderLabel(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final d = DateTime(date.year, date.month, date.day);

    if (d == today) return context.tr('today');
    if (d == yesterday) return context.tr('yesterday');
    return DateFormat('EEE, MMM d, yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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

        final baseList = _showAllTime
            ? List<TransactionModel>.from(budget.transactions)
            : budget.transactionsForMonth(month);

        final filtered = baseList.where((t) {
          if (_typeFilter == _TypeFilter.expense && !t.isExpense) return false;
          if (_typeFilter == _TypeFilter.income && !t.isIncome) return false;
          if (_filterCategory != 'All' && t.categoryName != _filterCategory) {
            return false;
          }
          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            final inCat = t.categoryName.toLowerCase().contains(q);
            final inNote = (t.note ?? '').toLowerCase().contains(q);
            final inMethod = t.paymentMethod.toLowerCase().contains(q);
            if (!inCat && !inNote && !inMethod) return false;
          }
          return true;
        }).toList()
          ..sort((a, b) => b.date.compareTo(a.date));

        final totalIn = filtered
            .where((t) => t.isIncome)
            .fold<double>(0.0, (s, t) => s + t.amount);
        final totalOut = filtered
            .where((t) => t.isExpense)
            .fold<double>(0.0, (s, t) => s + t.amount);

        // Group filtered transactions by calendar day
        final Map<DateTime, List<TransactionModel>> grouped = {};
        for (final tx in filtered) {
          final key = DateTime(tx.date.year, tx.date.month, tx.date.day);
          grouped.putIfAbsent(key, () => []).add(tx);
        }
        final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Column(
                children: [
                  // Month selector + All Time toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (!_showAllTime)
                        MonthSelector(
                          selectedMonth: month,
                          onPrevious: () => cubit.shiftMonth(-1),
                          onNext: () => cubit.shiftMonth(1),
                          onResetToCurrent: () =>
                              cubit.selectMonth(DateTime.now()),
                        )
                      else
                        Text(
                          context.tr('all_time_history'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      FilterChip(
                        label: Text(context.tr('all_time')),
                        selected: _showAllTime,
                        visualDensity: VisualDensity.compact,
                        onSelected: (v) => setState(() => _showAllTime = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Summary Bar
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SummaryMini(
                              label: context.tr('income'),
                              value: CurrencyHelper.format(
                                totalIn,
                                currencyCode: budget.currencyCode,
                              ),
                              color: ColorManager.income,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: isDark
                                ? ColorManager.darkDivider
                                : ColorManager.lightDivider,
                          ),
                          Expanded(
                            child: _SummaryMini(
                              label: context.tr('expenses'),
                              value: CurrencyHelper.format(
                                totalOut,
                                currencyCode: budget.currencyCode,
                              ),
                              color: ColorManager.expense,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: isDark
                                ? ColorManager.darkDivider
                                : ColorManager.lightDivider,
                          ),
                          Expanded(
                            child: _SummaryMini(
                              label: context.tr('net'),
                              value: CurrencyHelper.format(
                                totalIn - totalOut,
                                currencyCode: budget.currencyCode,
                              ),
                              color: (totalIn - totalOut) >= 0
                                  ? ColorManager.primary
                                  : ColorManager.expense,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Search Field
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: context.tr('search_hint'),
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      isDense: true,
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Type + Category Filter Strip
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildTypeChip(context.tr('all'), _TypeFilter.all),
                        const SizedBox(width: 6),
                        _buildTypeChip(
                            context.tr('expenses'), _TypeFilter.expense),
                        const SizedBox(width: 6),
                        _buildTypeChip(
                            context.tr('income'), _TypeFilter.income),
                        const SizedBox(width: 10),
                        ...budget.categories.map((cat) {
                          final selected = _filterCategory == cat.name;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(cat.name),
                              selected: selected,
                              visualDensity: VisualDensity.compact,
                              onSelected: (v) {
                                setState(() {
                                  _filterCategory = v ? cat.name : 'All';
                                });
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            // Grouped Transactions List
            Expanded(
              child: filtered.isEmpty
                  ? _buildEmptyState(context, isDark)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: sortedDays.length,
                      itemBuilder: (context, dayIndex) {
                        final day = sortedDays[dayIndex];
                        final dayTxs = grouped[day]!;
                        final dayNet = dayTxs.fold<double>(
                          0.0,
                          (sum, t) => sum + (t.isIncome ? t.amount : -t.amount),
                        );

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _dayHeaderLabel(context, day),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? ColorManager.darkTextSecondary
                                          : ColorManager.lightTextSecondary,
                                    ),
                                  ),
                                  Text(
                                    CurrencyHelper.format(
                                      dayNet,
                                      currencyCode: budget.currencyCode,
                                      showSign: true,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: dayNet >= 0
                                          ? ColorManager.income
                                          : ColorManager.expense,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures()
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Card(
                              child: Column(
                                children: List.generate(dayTxs.length, (i) {
                                  final tx = dayTxs[i];
                                  return Column(
                                    children: [
                                      _buildDismissibleTile(
                                          context, budget, tx, isDark),
                                      if (i != dayTxs.length - 1)
                                        const Divider(indent: 68),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTypeChip(String label, _TypeFilter value) {
    return ChoiceChip(
      label: Text(label),
      selected: _typeFilter == value,
      visualDensity: VisualDensity.compact,
      onSelected: (_) => setState(() => _typeFilter = value),
    );
  }

  Widget _buildDismissibleTile(
    BuildContext context,
    BudgetModel budget,
    TransactionModel tx,
    bool isDark,
  ) {
    final cat = budget.findCategory(tx.categoryName);
    final color = cat?.color ??
        (tx.isIncome ? ColorManager.income : ColorManager.expense);
    final icon = cat?.icon ??
        (tx.isIncome ? Icons.north_east_rounded : Icons.south_west_rounded);

    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: ColorManager.expense,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        final cubit = context.read<BudgetCubit>();
        cubit.deleteTransaction(tx.id);
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deleted "${tx.categoryName}"'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => cubit.addTransaction(tx),
            ),
          ),
        );
      },
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
          '${tx.note != null && tx.note!.isNotEmpty ? '${tx.note} · ' : ''}${DateFormat('h:mm a').format(tx.date)} · ${tx.paymentMethod}',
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
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: ColorManager.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 40,
                color: ColorManager.primary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No matching transactions',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Try adjusting your filters or tap + to add a transaction.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? ColorManager.darkTextSecondary
                    : ColorManager.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => AddTransactionSheet.show(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Transaction'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMini extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryMini({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
