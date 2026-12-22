import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/routes_manager.dart';
import 'package:budget_master/core/resources/strings_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/core/services/pdf_export_service.dart';
import 'package:budget_master/core/widgets/app_guide_sheet.dart';
import 'package:budget_master/core/widgets/user_avatar.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_state.dart';
import 'package:budget_master/features/set_up_user/presentation/manager/user_cubit.dart';
import 'package:budget_master/features/settings/presentation/manager/app_lock_cubit.dart';
import 'package:budget_master/features/settings/presentation/manager/locale_cubit.dart';
import 'package:budget_master/features/settings/presentation/manager/theme_cubit.dart';

class SettingsScreenBody extends StatelessWidget {
  const SettingsScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserCubit>().state;
    final budgetState = context.watch<BudgetCubit>().state;
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final currencyCode =
        budgetState is BudgetLoaded ? budgetState.budget.currencyCode : 'USD';
    final currencyOption = CurrencyHelper.byCode(currencyCode);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        // Profile Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                UserAvatar(
                  name: user.name,
                  imagePath: user.imagePath,
                  radius: 30,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${currencyOption.code} (${currencyOption.symbol.trim()}) · Personal Finance',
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
                IconButton.filledTonal(
                  onPressed: () => _showEditProfileDialog(context, user.name),
                  icon: const Icon(Icons.edit_outlined, size: 19),
                  tooltip: 'Edit profile',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        _SectionHeader(context.tr('preferences')),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: _IconBadge(
                  icon: isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: ColorManager.accent,
                ),
                title: Text(
                  context.tr('dark_mode'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                subtitle: Text(
                  isDark
                      ? context.tr('dark_theme_sub')
                      : context.tr('light_theme_sub'),
                  style: const TextStyle(fontSize: 12),
                ),
                value: isDark,
                onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
              ),
              const Divider(indent: 68),
              ListTile(
                leading: const _IconBadge(
                  icon: Icons.translate_rounded,
                  color: ColorManager.income,
                ),
                title: Text(
                  context.tr('language'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                subtitle: Text(
                  context.isArabic ? 'العربية' : 'English',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: SegmentedButton<String>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('EN')),
                    ButtonSegment(value: 'ar', label: Text('عربي')),
                  ],
                  selected: {context.isArabic ? 'ar' : 'en'},
                  onSelectionChanged: (sel) {
                    context.read<LocaleCubit>().setLocale(sel.first);
                  },
                ),
              ),
              const Divider(indent: 68),
              BlocBuilder<AppLockCubit, AppLockState>(
                builder: (context, lockState) {
                  return SwitchListTile(
                    secondary: const _IconBadge(
                      icon: Icons.fingerprint_rounded,
                      color: ColorManager.primary,
                    ),
                    title: Text(
                      context.tr('biometric_lock'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    subtitle: Text(
                      context.tr('biometric_lock_sub'),
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: lockState.isEnabled,
                    onChanged: (val) async {
                      final ok =
                          await context.read<AppLockCubit>().setAppLockEnabled(
                                val,
                                reason: context.tr(val
                                    ? 'biometric_reason_enable'
                                    : 'biometric_reason_disable'),
                              );
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              lockState.isSupported
                                  ? context.tr('biometric_failed')
                                  : context.tr('biometric_unavailable'),
                            ),
                          ),
                        );
                      }
                    },
                  );
                },
              ),
              const Divider(indent: 68),
              ListTile(
                leading: const _IconBadge(
                  icon: Icons.currency_exchange_rounded,
                  color: ColorManager.primary,
                ),
                title: Text(
                  context.tr('currency'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                subtitle: Text(
                  '${currencyOption.code} — ${currencyOption.name}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showCurrencyPicker(context, currencyCode),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _SectionHeader(context.tr('planning_reports')),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const _IconBadge(
                  icon: Icons.picture_as_pdf_outlined,
                  color: ColorManager.expense,
                ),
                title: Text(
                  context.tr('export_pdf'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                subtitle: Text(
                  context.tr('export_pdf_sub'),
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  if (budgetState is BudgetLoaded) {
                    PdfExportService.generateAndPrintReport(
                      budgetState.budget,
                      selectedMonth: budgetState.selectedMonth,
                    );
                  }
                },
              ),
              const Divider(indent: 68),
              ListTile(
                leading: const _IconBadge(
                  icon: Icons.tune_rounded,
                  color: ColorManager.warning,
                ),
                title: Text(
                  context.tr('budget_control'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                subtitle: Text(
                  context.tr('budget_control_sub'),
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    Navigator.pushNamed(context, Routes.budgetControlRoute),
              ),
              const Divider(indent: 68),
              ListTile(
                leading: const _IconBadge(
                  icon: Icons.category_outlined,
                  color: ColorManager.income,
                ),
                title: Text(
                  context.tr('manage_categories'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                subtitle: Text(
                  context.tr('manage_categories_sub'),
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pushNamed(context, Routes.categoryRoute),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _SectionHeader(context.tr('app_section')),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const _IconBadge(
                  icon: Icons.help_outline_rounded,
                  color: ColorManager.primary,
                ),
                title: Text(
                  context.tr('app_guide_title'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                subtitle: Text(
                  context.tr('app_guide_sub'),
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => AppGuideSheet.show(context),
              ),
              const Divider(indent: 68),
              ListTile(
                leading: const _IconBadge(
                  icon: Icons.info_outline_rounded,
                  color: Colors.blueGrey,
                ),
                title: Text(
                  context.tr('about_app'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                subtitle: const Text(AppStrings.appVersion,
                    style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pushNamed(context, Routes.aboutRoute),
              ),
              const Divider(indent: 68),
              ListTile(
                leading: const _IconBadge(
                  icon: Icons.logout_rounded,
                  color: ColorManager.expense,
                ),
                title: Text(
                  context.tr('reset_sign_out'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: ColorManager.expense,
                  ),
                ),
                subtitle: Text(
                  context.tr('reset_sign_out_sub'),
                  style: const TextStyle(fontSize: 12),
                ),
                onTap: () => _confirmSignOut(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showEditProfileDialog(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Display Name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await ImagePicker()
                    .pickImage(source: ImageSource.gallery);
                if (picked != null && context.mounted) {
                  await context.read<UserCubit>().updateUserImage(picked.path);
                }
              },
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: const Text('Change Profile Photo'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final next = controller.text.trim();
              if (next.isNotEmpty) {
                context.read<UserCubit>().updateUserName(next);
              }
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, String currentCode) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Row(
                children: [
                  Text(
                    'Select Currency',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: CurrencyHelper.supportedCurrencies.length,
                itemBuilder: (_, index) {
                  final c = CurrencyHelper.supportedCurrencies[index];
                  final selected = c.code == currentCode;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: ColorManager.primary.withValues(alpha: 0.12),
                      child: Text(
                        c.symbol.trim(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: ColorManager.primary,
                        ),
                      ),
                    ),
                    title: Text('${c.code} — ${c.name}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: selected
                        ? const Icon(Icons.check_circle_rounded,
                            color: ColorManager.primary)
                        : null,
                    onTap: () {
                      context.read<BudgetCubit>().updateCurrency(c.code);
                      Navigator.pop(sheetContext);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset & Sign Out?'),
        content: const Text(
          'This will clear your profile, transactions, budgets, and savings goals on this device. This action cannot be undone.',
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
            onPressed: () async {
              Navigator.pop(dialogContext);
              await context.read<UserCubit>().clearUserData();
              if (!context.mounted) return;
              await context.read<BudgetCubit>().resetBudget();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                Routes.setUpRoute,
                (_) => false,
              );
            },
            child: const Text('Reset & Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.9,
          color: isDark
              ? ColorManager.darkTextSecondary
              : ColorManager.lightTextSecondary,
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _IconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
