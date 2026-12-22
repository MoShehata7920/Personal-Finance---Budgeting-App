import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/routes_manager.dart';
import 'package:budget_master/core/resources/strings_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/category/data/models/category_model.dart';

class CategoryScreenBody extends StatelessWidget {
  const CategoryScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BudgetCubit, BudgetState>(
      builder: (context, state) {
        if (state is BudgetError) {
          return Center(child: Text(state.message));
        }
        if (state is! BudgetLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        final budget = state.budget;
        if (budget.categories.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(AppStrings.noCategoryAvailable),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.addCategoryRoute),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(AppStrings.addCategory),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: budget.categories.length + 1,
          itemBuilder: (context, index) {
            if (index == budget.categories.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.addCategoryRoute),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(AppStrings.addCategory),
                ),
              );
            }
            final cat = budget.categories[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: cat.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(cat.icon, color: cat.color, size: 22),
                ),
                title: Text(cat.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  cat.isIncomeCategory
                      ? 'Income category'
                      : (cat.totalAmount > 0
                          ? 'Monthly limit: ${CurrencyHelper.format(cat.totalAmount, currencyCode: budget.currencyCode, decimals: 0)}'
                          : 'No monthly limit'),
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!cat.isIncomeCategory)
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        tooltip: 'Edit limit',
                        onPressed: () => _showEditLimit(
                            context, cat, budget.currencyCode),
                      ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          size: 20, color: ColorManager.expense),
                      tooltip: 'Delete category',
                      onPressed: () =>
                          context.read<BudgetCubit>().deleteCategory(cat.name),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditLimit(
      BuildContext context, CategoryBudget cat, String currencyCode) {
    final controller = TextEditingController(
      text: cat.totalAmount > 0 ? cat.totalAmount.toStringAsFixed(0) : '',
    );
    final symbol = CurrencyHelper.byCode(currencyCode).symbol.trim();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${cat.name} Limit'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Monthly Limit',
            prefixText: '$symbol ',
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
                    cat.name,
                    cat.copyWith(totalAmount: val.clamp(0.0, double.infinity)),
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
