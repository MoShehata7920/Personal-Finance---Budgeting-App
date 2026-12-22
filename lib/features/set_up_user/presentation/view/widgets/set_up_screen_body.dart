import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/routes_manager.dart';
import 'package:budget_master/core/resources/strings_manager.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/monthly_check_in_model.dart';
import 'package:budget_master/features/budget/presentation/manager/budget_cubit.dart';
import 'package:budget_master/features/set_up_user/presentation/manager/user_cubit.dart';
import 'package:budget_master/features/settings/presentation/manager/locale_cubit.dart';

class SetUpScreenBody extends StatefulWidget {
  const SetUpScreenBody({super.key});

  @override
  State<SetUpScreenBody> createState() => _SetUpScreenBodyState();
}

class _SetUpScreenBodyState extends State<SetUpScreenBody> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _startingMoneyController = TextEditingController();
  File? _image;
  String _selectedCurrency = 'USD';

  @override
  void dispose() {
    _nameController.dispose();
    _startingMoneyController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveAndContinue() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.pleaseEnterName)),
      );
      return;
    }

    final userCubit = context.read<UserCubit>();
    final budgetCubit = context.read<BudgetCubit>();

    try {
      await userCubit.updateUserName(name);
      if (_image != null) {
        await userCubit.updateUserImage(_image!.path);
      }
      await budgetCubit.updateCurrency(_selectedCurrency);
      final startingMoney =
          double.tryParse(_startingMoneyController.text.trim());
      if (startingMoney != null && startingMoney > 0) {
        final now = DateTime.now();
        await budgetCubit.saveMonthlyCheckIn(
          MonthlyCheckInModel(
            monthKey: MonthlyCheckInModel.keyForMonth(now),
            startingAmount: startingMoney,
            startDate: now,
          ),
        );
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, Routes.navBarRoute);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.failedSAvingDatA)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final symbol = CurrencyHelper.byCode(_selectedCurrency).symbol.trim();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: ColorManager.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      context.tr('welcome_badge'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ColorManager.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SegmentedButton<String>(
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
              ],
            ),
            const SizedBox(height: 14),
            Text(
              context.tr('onboarding_title'),
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                height: 1.15,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('onboarding_sub'),
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? ColorManager.darkTextSecondary
                    : ColorManager.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 28),

            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor:
                          ColorManager.primary.withValues(alpha: 0.14),
                      backgroundImage:
                          _image != null ? FileImage(_image!) : null,
                      child: _image == null
                          ? const Icon(
                              Icons.person_rounded,
                              size: 44,
                              color: ColorManager.primary,
                            )
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: ColorManager.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            width: 2.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                context.tr('photo_optional'),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? ColorManager.darkTextSecondary
                      : ColorManager.lightTextSecondary,
                ),
              ),
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: context.tr('your_name'),
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              initialValue: _selectedCurrency,
              decoration: InputDecoration(
                labelText: context.tr('preferred_currency'),
                prefixIcon: const Icon(Icons.currency_exchange_rounded),
              ),
              items: CurrencyHelper.supportedCurrencies.map((c) {
                return DropdownMenuItem(
                  value: c.code,
                  child: Text('${c.code} (${c.symbol.trim()}) — ${c.name}'),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCurrency = val);
              },
            ),
            const SizedBox(height: 14),

            TextField(
              controller: _startingMoneyController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: context.tr('starting_money_optional'),
                prefixText: '$symbol ',
                prefixIcon: const Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveAndContinue,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(context.tr('get_started')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
