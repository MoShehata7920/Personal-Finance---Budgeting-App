import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/resources/strings_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/category/data/models/category_model.dart';

class BudgetCategoryWidget extends StatelessWidget {
  final CategoryBudget category;

  const BudgetCategoryWidget({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final budgetState = context.watch<BudgetCubit>().state;
    final currencyCode =
        budgetState is BudgetLoaded ? budgetState.budget.currencyCode : 'USD';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ListTile(
        leading: Icon(category.icon, color: category.color, size: 28),
        title: Text(
          category.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${AppStrings.spent} ${CurrencyHelper.format(category.spentAmount, currencyCode: currencyCode)} / ${CurrencyHelper.format(category.totalAmount, currencyCode: currencyCode)}',
        ),
      ),
    );
  }
}
