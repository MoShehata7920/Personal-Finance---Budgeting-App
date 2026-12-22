import 'package:flutter/material.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/features/settings/presentation/view/widgets/settings_screen_body.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('settings')),
      ),
      body: const SettingsScreenBody(),
    );
  }
}
