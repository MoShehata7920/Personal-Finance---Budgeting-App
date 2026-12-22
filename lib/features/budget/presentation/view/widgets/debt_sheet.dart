import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/debt_model.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';

class DebtSheet extends StatefulWidget {
  final DebtModel? existingDebt;
  final DebtDirection? initialDirection;

  const DebtSheet({
    super.key,
    this.existingDebt,
    this.initialDirection,
  });

  static Future<void> show(
    BuildContext context, {
    DebtModel? existingDebt,
    DebtDirection? initialDirection,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: context.read<BudgetCubit>(),
        child: DebtSheet(
          existingDebt: existingDebt,
          initialDirection: initialDirection,
        ),
      ),
    );
  }

  @override
  State<DebtSheet> createState() => _DebtSheetState();
}

class _DebtSheetState extends State<DebtSheet> {
  late final TextEditingController _personController;
  late final TextEditingController _amountController;
  late final TextEditingController _paidController;
  late final TextEditingController _noteController;

  late DebtDirection _direction;
  late DateTime _createdDate;
  DateTime? _dueDate;

  bool get _isEditing => widget.existingDebt != null;

  @override
  void initState() {
    super.initState();
    final d = widget.existingDebt;
    _direction =
        d?.direction ?? widget.initialDirection ?? DebtDirection.owedToMe;
    _personController = TextEditingController(text: d?.personName ?? '');
    _amountController = TextEditingController(
      text: d != null ? _fmtNum(d.amount) : '',
    );
    _paidController = TextEditingController(
      text: d != null ? _fmtNum(d.paidAmount) : '0',
    );
    _noteController = TextEditingController(text: d?.note ?? '');
    _createdDate = d?.createdDate ?? DateTime.now();
    _dueDate = d?.dueDate;
  }

  String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  @override
  void dispose() {
    _personController.dispose();
    _amountController.dispose();
    _paidController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final budgetState = context.watch<BudgetCubit>().state;
    final currencyCode =
        budgetState is BudgetLoaded ? budgetState.budget.currencyCode : 'USD';
    final symbol = CurrencyHelper.byCode(currencyCode).symbol.trim();
    final activeColor = _direction == DebtDirection.owedToMe
        ? ColorManager.income
        : ColorManager.expense;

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isEditing ? 'Edit Debt / IOU' : 'New Debt / IOU',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (_isEditing)
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: ColorManager.expense),
                    onPressed: () {
                      context
                          .read<BudgetCubit>()
                          .deleteDebt(widget.existingDebt!.id);
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // Segmented Direction Toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark
                    ? ColorManager.darkCardMuted
                    : ColorManager.lightBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  _DirectionTab(
                    label: 'Owed to Me',
                    icon: Icons.call_received_rounded,
                    selected: _direction == DebtDirection.owedToMe,
                    activeColor: ColorManager.income,
                    onTap: () =>
                        setState(() => _direction = DebtDirection.owedToMe),
                  ),
                  _DirectionTab(
                    label: 'I Owe',
                    icon: Icons.call_made_rounded,
                    selected: _direction == DebtDirection.iOwe,
                    activeColor: ColorManager.expense,
                    onTap: () =>
                        setState(() => _direction = DebtDirection.iOwe),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Person Name
            TextField(
              controller: _personController,
              textCapitalization: TextCapitalization.words,
              autofocus: !_isEditing,
              decoration: InputDecoration(
                labelText: _direction == DebtDirection.owedToMe
                    ? 'Who owes you?'
                    : 'Who do you owe?',
                hintText: 'e.g., Ahmed, Sara, Bank Loan',
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),

            // Amount + Already Paid
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Total Amount',
                      prefixText: '$symbol ',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _paidController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Paid So Far',
                      prefixText: '$symbol ',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Created Date & Optional Due Date
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _createdDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) {
                        setState(() => _createdDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        prefixIcon:
                            Icon(Icons.calendar_today_rounded, size: 17),
                      ),
                      child: Text(
                        DateFormat('MMM d, yyyy').format(_createdDate),
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _dueDate ??
                            DateTime.now().add(const Duration(days: 14)),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2040),
                      );
                      if (picked != null) {
                        setState(() => _dueDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Due Date (opt.)',
                        prefixIcon: Icon(Icons.event_rounded, size: 17),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _dueDate != null
                                  ? DateFormat('MMM d, yy').format(_dueDate!)
                                  : 'None',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _dueDate != null
                                    ? null
                                    : (isDark
                                        ? ColorManager.darkTextSecondary
                                        : ColorManager.lightTextSecondary),
                              ),
                            ),
                          ),
                          if (_dueDate != null)
                            GestureDetector(
                              onTap: () => setState(() => _dueDate = null),
                              child: const Icon(Icons.close_rounded, size: 16),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Note
            TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g., Dinner split, Car repair...',
                prefixIcon: Icon(Icons.notes_rounded, size: 18),
              ),
            ),
            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: activeColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: _save,
                child: Text(_isEditing
                    ? 'Save Changes'
                    : (_direction == DebtDirection.owedToMe
                        ? 'Add Owed to Me'
                        : 'Add Money I Owe')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final person = _personController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    final paid = double.tryParse(_paidController.text.trim()) ?? 0.0;

    if (person.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a person or lender name')),
      );
      return;
    }
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    final clampedPaid = paid.clamp(0.0, amount);
    final note =
        _noteController.text.trim().isEmpty ? null : _noteController.text.trim();
    final cubit = context.read<BudgetCubit>();

    if (_isEditing) {
      cubit.updateDebt(
        widget.existingDebt!.copyWith(
          personName: person,
          amount: amount,
          paidAmount: clampedPaid,
          direction: _direction,
          createdDate: _createdDate,
          dueDate: _dueDate,
          clearDueDate: _dueDate == null,
          note: note,
          clearNote: note == null,
        ),
      );
    } else {
      cubit.addDebt(
        DebtModel(
          id: const Uuid().v4(),
          personName: person,
          amount: amount,
          paidAmount: clampedPaid,
          direction: _direction,
          createdDate: _createdDate,
          dueDate: _dueDate,
          note: note,
        ),
      );
    }
    Navigator.pop(context);
  }
}

class _DirectionTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _DirectionTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? Colors.white : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
