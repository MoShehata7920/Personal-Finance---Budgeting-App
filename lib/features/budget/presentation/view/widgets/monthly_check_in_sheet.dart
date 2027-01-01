import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/monthly_check_in_model.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';

class MonthlyCheckInSheet extends StatefulWidget {
  final DateTime selectedMonth;
  final MonthlyCheckInModel? existingCheckIn;
  final String currencyCode;
  final bool focusEndOfMonth;

  const MonthlyCheckInSheet({
    super.key,
    required this.selectedMonth,
    this.existingCheckIn,
    required this.currencyCode,
    this.focusEndOfMonth = false,
  });

  static Future<void> show(
    BuildContext context, {
    required DateTime selectedMonth,
    MonthlyCheckInModel? existingCheckIn,
    required String currencyCode,
    bool focusEndOfMonth = false,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: context.read<BudgetCubit>(),
        child: MonthlyCheckInSheet(
          selectedMonth: selectedMonth,
          existingCheckIn: existingCheckIn,
          currencyCode: currencyCode,
          focusEndOfMonth: focusEndOfMonth,
        ),
      ),
    );
  }

  @override
  State<MonthlyCheckInSheet> createState() => _MonthlyCheckInSheetState();
}

class _MonthlyCheckInSheetState extends State<MonthlyCheckInSheet> {
  late final TextEditingController _startAmountController;
  late final TextEditingController _targetGoalController;
  late final TextEditingController _endAmountController;
  late final TextEditingController _noteController;

  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    final c = widget.existingCheckIn;
    final month = widget.selectedMonth;
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0);

    _startAmountController = TextEditingController(
      text: c?.startingAmount != null
          ? _fmtInput(c!.startingAmount!)
          : '',
    );
    _targetGoalController = TextEditingController(
      text: c?.targetEndAmount != null
          ? _fmtInput(c!.targetEndAmount!)
          : '',
    );
    _endAmountController = TextEditingController(
      text: c?.endingAmount != null ? _fmtInput(c!.endingAmount!) : '',
    );
    _noteController = TextEditingController(text: c?.note ?? '');

    _startDate = c?.startDate ?? DateTime(month.year, month.month, 1);
    _endDate = c?.endDate ?? lastDayOfMonth;
  }

  String _fmtInput(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  @override
  void dispose() {
    _startAmountController.dispose();
    _targetGoalController.dispose();
    _endAmountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final budgetState = context.watch<BudgetCubit>().state;
    final currencyCode = budgetState is BudgetLoaded
        ? budgetState.budget.currencyCode
        : widget.currencyCode;
    final symbol = CurrencyHelper.byCode(currencyCode).symbol.trim();
    final monthLabel = DateFormat('MMMM yyyy').format(widget.selectedMonth);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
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
              'Monthly Check-In · $monthLabel',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Track how much money you start with, your desired end-of-month goal, and your actual closing balance.',
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? ColorManager.darkTextSecondary
                    : ColorManager.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 18),

            // 1. Beginning of Month Section
            const Text(
              '1. Beginning of Month',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _startAmountController,
                    autofocus: !widget.focusEndOfMonth,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Starting Money',
                      prefixText: '$symbol ',
                      hintText: '0.00',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _DateButton(
                    label: 'Start Date',
                    date: _startDate,
                    onTap: () => _pickDate(isStart: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2. Desired End-of-Month Goal
            const Text(
              '2. Desired End-of-Month Goal',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _targetGoalController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Target Balance at Month End',
                hintText: 'How much do you want to have left?',
                prefixText: '$symbol ',
                prefixIcon: const Icon(Icons.flag_rounded,
                    size: 19, color: ColorManager.accent),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Actual End of Month (Optional until month closes)
            const Text(
              '3. Actual End-of-Month Balance (Optional)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _endAmountController,
                    autofocus: widget.focusEndOfMonth,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Actual Ending Money',
                      prefixText: '$symbol ',
                      hintText: 'Leave empty if ongoing',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _DateButton(
                    label: 'End Date',
                    date: _endDate,
                    onTap: () => _pickDate(isStart: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g., Saving for summer trip',
                prefixIcon: Icon(Icons.notes_rounded, size: 18),
              ),
            ),
            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Save Monthly Check-In'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final startText = _startAmountController.text.trim();
    final targetText = _targetGoalController.text.trim();
    final endText = _endAmountController.text.trim();

    final double? startVal =
        startText.isEmpty ? null : double.tryParse(startText);
    final double? targetVal =
        targetText.isEmpty ? null : double.tryParse(targetText);
    final double? endVal = endText.isEmpty ? null : double.tryParse(endText);

    if (startText.isNotEmpty && startVal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid starting amount')),
      );
      return;
    }
    if (targetText.isNotEmpty && (targetVal == null || targetVal < 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid target goal')),
      );
      return;
    }
    if (endText.isNotEmpty && endVal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid ending amount')),
      );
      return;
    }

    final checkIn = MonthlyCheckInModel(
      monthKey: MonthlyCheckInModel.keyForMonth(widget.selectedMonth),
      startingAmount: startVal,
      startDate: startVal != null ? _startDate : null,
      carriedOverAmount: widget.existingCheckIn?.carriedOverAmount,
      carriedOverFromMonth: widget.existingCheckIn?.carriedOverFromMonth,
      targetEndAmount: targetVal,
      endingAmount: endVal,
      endDate: endVal != null ? _endDate : null,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    context.read<BudgetCubit>().saveMonthlyCheckIn(checkIn);
    Navigator.pop(context);
  }
}

class _DateButton extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DateButton({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color:
              isDark ? ColorManager.darkCardMuted : ColorManager.lightCardMuted,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                isDark ? ColorManager.darkDivider : ColorManager.lightDivider,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isDark
                    ? ColorManager.darkTextSecondary
                    : ColorManager.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 13),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    DateFormat('MMM d').format(date),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
