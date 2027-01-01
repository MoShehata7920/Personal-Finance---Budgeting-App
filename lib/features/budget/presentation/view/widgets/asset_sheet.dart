import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/asset_model.dart';
import 'package:budget_master/features/budget/data/models/monthly_check_in_model.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';

class AssetSheet extends StatefulWidget {
  final AssetModel? existingAsset;
  final String currencyCode;
  final bool initialConvertFromMonth;
  final DateTime? targetMonth;

  const AssetSheet({
    super.key,
    this.existingAsset,
    required this.currencyCode,
    this.initialConvertFromMonth = false,
    this.targetMonth,
  });

  static Future<void> show(
    BuildContext context, {
    AssetModel? existingAsset,
    required String currencyCode,
    bool initialConvertFromMonth = false,
    DateTime? targetMonth,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: context.read<BudgetCubit>(),
        child: AssetSheet(
          existingAsset: existingAsset,
          currencyCode: currencyCode,
          initialConvertFromMonth: initialConvertFromMonth,
          targetMonth: targetMonth,
        ),
      ),
    );
  }

  @override
  State<AssetSheet> createState() => _AssetSheetState();
}

class _AssetSheetState extends State<AssetSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _unitController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _noteController;

  late String _assetType;
  late DateTime _acquiredDate;
  late int _colorIndex;
  late bool _convertFromMonth;

  bool get _isEditing => widget.existingAsset != null;

  double get _computedTotal {
    final qty = double.tryParse(_quantityController.text.trim()) ?? 0.0;
    final price = double.tryParse(_unitPriceController.text.trim()) ?? 0.0;
    return qty * price;
  }

  @override
  void initState() {
    super.initState();
    final a = widget.existingAsset;
    _assetType = a?.assetType ?? 'Gold';
    _nameController = TextEditingController(text: a?.name ?? '');
    _quantityController = TextEditingController(
      text: a != null ? _fmtNum(a.quantity) : '1',
    );
    _unitController = TextEditingController(
      text: a?.unit ?? (AssetModel.defaultUnits[_assetType] ?? 'g'),
    );
    _unitPriceController = TextEditingController(
      text: a != null ? _fmtNum(a.unitPrice) : '',
    );
    _noteController = TextEditingController(text: a?.note ?? '');
    _acquiredDate = a?.acquiredDate ?? DateTime.now();
    _colorIndex = a?.colorIndex ?? 7; // Warm gold/amber
    _convertFromMonth =
        a?.isConvertedFromMonth ?? widget.initialConvertFromMonth;
  }

  String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _unitPriceController.dispose();
    _noteController.dispose();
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
    final activeColor = ColorManager.categoryColorAt(_colorIndex);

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
                  _isEditing ? 'Edit Valuable Asset' : 'Add Valuable Asset',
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
                          .deleteAsset(widget.existingAsset!.id);
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // Asset Type Chips
            const Text(
              'Asset Type',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AssetModel.assetTypes.map((type) {
                final selected = _assetType == type;
                return ChoiceChip(
                  label: Text(type),
                  selected: selected,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) {
                    setState(() {
                      _assetType = type;
                      _unitController.text =
                          AssetModel.defaultUnits[type] ?? 'item';
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Asset Name
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Asset Name',
                hintText: _assetType == 'Gold'
                    ? 'e.g., 21K Gold Coins, 24K Gold Bar'
                    : 'e.g., Emergency Cash, Apple Shares',
                prefixIcon: const Icon(Icons.workspace_premium_outlined),
              ),
            ),
            const SizedBox(height: 12),

            // Quantity, Unit, and Unit Price
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _quantityController,
                    onChanged: (_) => setState(() {}),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _unitController,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      hintText: 'g, oz, item',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _unitPriceController,
                    onChanged: (_) => setState(() {}),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Price / Unit',
                      prefixText: '$symbol ',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Live Total Value Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: isDark ? 0.16 : 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: activeColor.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Estimated Total Value',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    CurrencyHelper.format(
                      _computedTotal,
                      currencyCode: currencyCode,
                    ),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: activeColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Convert from This Month's Money Toggle
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? ColorManager.darkCardMuted
                    : ColorManager.lightCardMuted,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _convertFromMonth
                      ? ColorManager.warning.withValues(alpha: 0.6)
                      : (isDark
                          ? ColorManager.darkDivider
                          : ColorManager.lightDivider),
                ),
              ),
              child: SwitchListTile(
                dense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                secondary: const Icon(Icons.currency_exchange_rounded,
                    color: ColorManager.warning, size: 20),
                title: Text(
                  context.tr('convert_from_month_toggle'),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  context.tr('convert_from_month_sub'),
                  style: const TextStyle(fontSize: 11),
                ),
                value: _convertFromMonth,
                onChanged: (v) => setState(() => _convertFromMonth = v),
              ),
            ),
            const SizedBox(height: 12),

            // Date Acquired
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _acquiredDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2035),
                );
                if (picked != null) {
                  setState(() => _acquiredDate = picked);
                }
              },
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date Acquired / Updated',
                  prefixIcon: Icon(Icons.calendar_month_rounded, size: 18),
                ),
                child: Text(
                  DateFormat('MMM dd, yyyy').format(_acquiredDate),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Note
            TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g., Stored in safe, 21K purity...',
                prefixIcon: Icon(Icons.notes_rounded, size: 18),
              ),
            ),
            const SizedBox(height: 14),

            // Color Picker
            const Text('Accent Color',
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
                child: Text(_isEditing ? 'Save Asset' : 'Add Asset'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    final qty = double.tryParse(_quantityController.text.trim());
    final price = double.tryParse(_unitPriceController.text.trim());
    final unit = _unitController.text.trim().isEmpty
        ? 'item'
        : _unitController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an asset name')),
      );
      return;
    }
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity')),
      );
      return;
    }
    if (price == null || price < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid unit price')),
      );
      return;
    }

    final cubit = context.read<BudgetCubit>();
    final note =
        _noteController.text.trim().isEmpty ? null : _noteController.text.trim();
    final budgetState = cubit.state;
    final activeMonth = widget.targetMonth ??
        (budgetState is BudgetLoaded
            ? budgetState.selectedMonth
            : DateTime.now());
    final String? monthKey = _convertFromMonth
        ? (widget.existingAsset?.convertedFromMonthKey ??
            MonthlyCheckInModel.keyForMonth(activeMonth))
        : null;

    if (_isEditing) {
      cubit.updateAsset(
        widget.existingAsset!.copyWith(
          name: name,
          assetType: _assetType,
          quantity: qty,
          unit: unit,
          unitPrice: price,
          acquiredDate: _acquiredDate,
          note: note,
          colorIndex: _colorIndex,
          convertedFromMonthKey: monthKey,
          clearConvertedFromMonth: !_convertFromMonth,
        ),
      );
    } else {
      cubit.addAsset(
        AssetModel(
          id: const Uuid().v4(),
          name: name,
          assetType: _assetType,
          quantity: qty,
          unit: unit,
          unitPrice: price,
          acquiredDate: _acquiredDate,
          note: note,
          colorIndex: _colorIndex,
          convertedFromMonthKey: monthKey,
        ),
      );
    }
    Navigator.pop(context);
  }
}
