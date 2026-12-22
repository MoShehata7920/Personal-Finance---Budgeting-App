import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/icons_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/savings_goal_model.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';

class SavingsGoalSheet extends StatefulWidget {
  final SavingsGoalModel? existingGoal;
  final String currencyCode;

  const SavingsGoalSheet({
    super.key,
    this.existingGoal,
    required this.currencyCode,
  });

  static Future<void> show(
    BuildContext context, {
    SavingsGoalModel? existingGoal,
    required String currencyCode,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: context.read<BudgetCubit>(),
        child: SavingsGoalSheet(
          existingGoal: existingGoal,
          currencyCode: currencyCode,
        ),
      ),
    );
  }

  @override
  State<SavingsGoalSheet> createState() => _SavingsGoalSheetState();
}

class _SavingsGoalSheetState extends State<SavingsGoalSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _savedController;
  late int _iconIndex;
  late int _colorIndex;
  DateTime? _targetDate;

  bool get _isEditing => widget.existingGoal != null;

  static const List<int> _goalIconIndices = [
    26, // account_balance
    10, // flight
    3, // home
    2, // directions_car
    14, // laptop_mac
    13, // school
    5, // medical_services
    20, // shopping_bag
    22, // volunteer_activism
    17, // fitness_center
  ];

  @override
  void initState() {
    super.initState();
    final g = widget.existingGoal;
    _nameController = TextEditingController(text: g?.name ?? '');
    _targetController = TextEditingController(
      text: g != null ? g.targetAmount.toStringAsFixed(0) : '',
    );
    _savedController = TextEditingController(
      text: g != null ? g.savedAmount.toStringAsFixed(0) : '0',
    );
    _iconIndex = g?.iconIndex ?? 26;
    _colorIndex = g?.colorIndex ?? 2;
    _targetDate = g?.targetDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final budgetState = context.watch<BudgetCubit>().state;
    final currencyCode = budgetState is BudgetLoaded
        ? budgetState.budget.currencyCode
        : widget.currencyCode;
    final symbol = CurrencyHelper.byCode(currencyCode).symbol.trim();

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
              _isEditing ? 'Edit Savings Goal' : 'New Savings Goal',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Goal Name',
                hintText: 'e.g., Emergency Fund, Vacation, New Laptop',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _targetController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Target Amount',
                      prefixText: '$symbol ',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _savedController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Saved So Far',
                      prefixText: '$symbol ',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate:
                      _targetDate ?? DateTime.now().add(const Duration(days: 90)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2040),
                );
                if (picked != null) {
                  setState(() => _targetDate = picked);
                }
              },
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Target Date (optional)',
                  prefixIcon: Icon(Icons.event_rounded),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _targetDate != null
                          ? DateFormat('MMM dd, yyyy').format(_targetDate!)
                          : 'No deadline set',
                      style: TextStyle(
                        color: _targetDate != null
                            ? null
                            : (isDark
                                ? ColorManager.darkTextSecondary
                                : ColorManager.lightTextSecondary),
                      ),
                    ),
                    if (_targetDate != null)
                      GestureDetector(
                        onTap: () => setState(() => _targetDate = null),
                        child: const Icon(Icons.close_rounded, size: 18),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Icon',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _goalIconIndices.map((idx) {
                final selected = _iconIndex == idx;
                final activeColor = ColorManager.categoryColorAt(_colorIndex);
                return GestureDetector(
                  onTap: () => setState(() => _iconIndex = idx),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected
                          ? activeColor.withValues(alpha: 0.2)
                          : (isDark
                              ? ColorManager.darkCardMuted
                              : ColorManager.lightCardMuted),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? activeColor
                            : (isDark
                                ? ColorManager.darkDivider
                                : ColorManager.lightDivider),
                      ),
                    ),
                    child: Icon(
                      AppIcons.categoriesIcons[idx],
                      size: 21,
                      color: selected ? activeColor : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const Text('Color',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: List.generate(8, (i) {
                final c = ColorManager.categoryColorAt(i);
                final selected = _colorIndex == i;
                return GestureDetector(
                  onTap: () => setState(() => _colorIndex = i),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(
                              color: isDark ? Colors.white : Colors.black87,
                              width: 2.5,
                            )
                          : null,
                    ),
                    child: selected
                        ? const Icon(Icons.check_rounded,
                            size: 16, color: Colors.white)
                        : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(_isEditing ? 'Save Goal' : 'Create Goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    final target = double.tryParse(_targetController.text.trim());
    final saved = double.tryParse(_savedController.text.trim()) ?? 0.0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a goal name')),
      );
      return;
    }
    if (target == null || target <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid target amount')),
      );
      return;
    }

    final cubit = context.read<BudgetCubit>();
    if (_isEditing) {
      cubit.updateSavingsGoal(
        widget.existingGoal!.copyWith(
          name: name,
          targetAmount: target,
          savedAmount: saved.clamp(0.0, double.infinity),
          iconIndex: _iconIndex,
          colorIndex: _colorIndex,
          targetDate: _targetDate,
          clearTargetDate: _targetDate == null,
        ),
      );
    } else {
      cubit.addSavingsGoal(
        SavingsGoalModel(
          id: const Uuid().v4(),
          name: name,
          targetAmount: target,
          savedAmount: saved.clamp(0.0, double.infinity),
          iconIndex: _iconIndex,
          colorIndex: _colorIndex,
          targetDate: _targetDate,
        ),
      );
    }
    Navigator.pop(context);
  }
}
