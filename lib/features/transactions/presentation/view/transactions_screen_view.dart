import 'package:flutter/material.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/features/transactions/presentation/view/widgets/transactions_screen_body.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('activity')),
      ),
      body: const TransactionsScreenBody(),
    );
  }
}
