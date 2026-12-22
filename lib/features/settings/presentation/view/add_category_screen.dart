import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/icons_manager.dart';
import 'package:budget_master/core/resources/strings_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/category/data/models/category_model.dart';

class AddCategoryScreen extends StatefulWidget {
  final Function(CategoryBudget) onCategoryAdded;

  const AddCategoryScreen({super.key, required this.onCategoryAdded});

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _limitController = TextEditingController();
  int _selectedIconIndex = 0;
  int _selectedColorIndex = 0;
  bool _isIncomeCategory = false;

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final budgetState = context.watch<BudgetCubit>().state;
    final currencyCode =
        budgetState is BudgetLoaded ? budgetState.budget.currencyCode : 'USD';
    final symbol = CurrencyHelper.byCode(currencyCode).symbol.trim();
    final activeColor = ColorManager.categoryColorAt(_selectedColorIndex);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addCategory)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Live Preview Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: activeColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      AppIcons.categoriesIcons[_selectedIconIndex],
                      color: activeColor,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nameController.text.trim().isEmpty
                              ? 'Category Preview'
                              : _nameController.text.trim(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isIncomeCategory
                              ? 'Income Category'
                              : 'Expense Category',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? ColorManager.darkTextSecondary
                                : ColorManager.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Type Toggle
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Expense')),
                  selected: !_isIncomeCategory,
                  onSelected: (_) => setState(() => _isIncomeCategory = false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Income')),
                  selected: _isIncomeCategory,
                  onSelected: (_) => setState(() => _isIncomeCategory = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: AppStrings.categoryName,
              hintText: 'e.g., Coffee, Subscriptions, Bonus',
              prefixIcon: Icon(Icons.label_outline_rounded),
            ),
          ),
          if (!_isIncomeCategory) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _limitController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Monthly Limit (optional)',
                prefixText: '$symbol ',
                prefixIcon: const Icon(Icons.speed_rounded),
              ),
            ),
          ],
          const SizedBox(height: 20),

          const Text(
            'Pick a Color',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(ColorManager.categoryPalette.length, (i) {
              final color = ColorManager.categoryPalette[i];
              final isSelected = _selectedColorIndex == i;
              return GestureDetector(
                onTap: () => setState(() => _selectedColorIndex = i),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(
                            color: isDark ? Colors.white : Colors.black87,
                            width: 2.5,
                          )
                        : null,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check_rounded,
                          size: 18, color: Colors.white)
                      : null,
                ),
              );
            }),
          ),
          const SizedBox(height: 22),

          const Text(
            AppStrings.selectIcon,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: AppIcons.categoriesIcons.length,
            itemBuilder: (context, index) {
              final iconData = AppIcons.categoriesIcons[index];
              final isSelected = _selectedIconIndex == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedIconIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? activeColor.withValues(alpha: 0.18)
                        : (isDark
                            ? ColorManager.darkCard
                            : ColorManager.lightSurface),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? activeColor
                          : (isDark
                              ? ColorManager.darkDivider
                              : ColorManager.lightDivider),
                      width: isSelected ? 1.8 : 1,
                    ),
                  ),
                  child: Icon(
                    iconData,
                    size: 26,
                    color: isSelected ? activeColor : null,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final name = _nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please enter a category name')),
                  );
                  return;
                }
                final limit = _isIncomeCategory
                    ? 0.0
                    : (double.tryParse(_limitController.text.trim()) ?? 0.0)
                        .clamp(0.0, double.infinity);

                final newCategory = CategoryBudget(
                  name: name,
                  totalAmount: limit,
                  spentAmount: 0,
                  iconIndex: _selectedIconIndex,
                  colorIndex: _selectedColorIndex,
                  isIncomeCategory: _isIncomeCategory,
                );
                widget.onCategoryAdded(newCategory);
                Navigator.pop(context);
              },
              child: const Text(AppStrings.addCategory),
            ),
          ),
        ],
      ),
    );
  }
}
