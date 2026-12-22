import 'package:flutter/material.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/features/budget/presentation/view/widgets/budget_screen_body.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('wealth')),
      ),
      body: const BudgetScreenBody(),
    );
  }
}
