import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/routes_manager.dart';
import 'package:budget_master/core/resources/strings_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';

class BudgetControlScreenBody extends StatelessWidget {
  const BudgetControlScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BudgetCubit, BudgetState>(
      builder: (context, state) {
        if (state is BudgetError) {
          return Center(
            child: Text(state.message,
                style: const TextStyle(color: ColorManager.expense)),
          );
        }
        if (state is! BudgetLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        final budget = state.budget;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${AppStrings.categories} (${budget.categories.length})',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800),
                ),
                TextButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.addCategoryRoute),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add New'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: budget.categories.length,
                separatorBuilder: (_, _) => const Divider(indent: 64),
                itemBuilder: (context, index) {
                  final cat = budget.categories[index];
                  return ListTile(
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: cat.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(cat.icon, color: cat.color, size: 20),
                    ),
                    title: Text(cat.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      cat.isIncomeCategory
                          ? 'Income'
                          : (cat.totalAmount > 0
                              ? 'Limit: ${CurrencyHelper.format(cat.totalAmount, currencyCode: budget.currencyCode, decimals: 0)}'
                              : 'No limit'),
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: ColorManager.expense),
                      onPressed: () =>
                          context.read<BudgetCubit>().deleteCategory(cat.name),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: ColorManager.expense,
                side: const BorderSide(color: ColorManager.expense),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _confirmReset(context),
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text(AppStrings.resetBudget),
            ),
          ],
        );
      },
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset All Budget Data?'),
        content: const Text(
          'This will clear all transactions, savings goals, assets, debts, and reset your categories to defaults.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.expense,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              context.read<BudgetCubit>().resetBudget();
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Budget data has been reset')),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
