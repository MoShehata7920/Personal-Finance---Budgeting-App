import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/features/budget/presentation/view/budget_screen_view.dart';
import 'package:budget_master/features/home/presentation/view/home_screen_view.dart';
import 'package:budget_master/features/nav_bar/presentation/manager/bottom_nav_cubit.dart';
import 'package:budget_master/features/nav_bar/presentation/manager/bottom_nav_state.dart';
import 'package:budget_master/features/nav_bar/presentation/views/widgets/quick_action_sheet.dart';
import 'package:budget_master/features/settings/presentation/view/settings_screen_view.dart';
import 'package:budget_master/features/transactions/presentation/view/transactions_screen_view.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BottomNavCubit(),
      child: Builder(
        builder: (context) {
          const List<Widget> screens = [
            HomeScreen(),
            TransactionsScreen(),
            BudgetScreen(),
            SettingsScreen(),
          ];

          return BlocBuilder<BottomNavCubit, BottomNavState>(
            builder: (context, state) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final selectedColor =
                  isDark ? ColorManager.primaryLight : ColorManager.primary;
              final unselectedColor = isDark
                  ? ColorManager.darkTextSecondary
                  : ColorManager.lightTextSecondary;

              return Scaffold(
                body: IndexedStack(
                  index: state.selectedIndex,
                  children: screens,
                ),
                floatingActionButton: FloatingActionButton(
                  heroTag: 'quick_add_tx_fab',
                  onPressed: () => QuickActionSheet.show(context),
                  backgroundColor: ColorManager.primary,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  child: const Icon(Icons.add_rounded, size: 30),
                ),
                floatingActionButtonLocation:
                    FloatingActionButtonLocation.centerDocked,
                bottomNavigationBar: BottomAppBar(
                  shape: const CircularNotchedRectangle(),
                  notchMargin: 8,
                  color: isDark
                      ? ColorManager.darkSurface
                      : ColorManager.lightSurface,
                  surfaceTintColor: Colors.transparent,
                  elevation: 8,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  height: 68,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _NavItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: context.tr('home'),
                        isSelected: state.selectedIndex == 0,
                        selectedColor: selectedColor,
                        unselectedColor: unselectedColor,
                        onTap: () =>
                            context.read<BottomNavCubit>().changeTab(0),
                      ),
                      _NavItem(
                        icon: Icons.receipt_long_outlined,
                        activeIcon: Icons.receipt_long_rounded,
                        label: context.tr('activity'),
                        isSelected: state.selectedIndex == 1,
                        selectedColor: selectedColor,
                        unselectedColor: unselectedColor,
                        onTap: () =>
                            context.read<BottomNavCubit>().changeTab(1),
                      ),
                      const SizedBox(width: 44),
                      _NavItem(
                        icon: Icons.pie_chart_outline_rounded,
                        activeIcon: Icons.pie_chart_rounded,
                        label: context.tr('wealth'),
                        isSelected: state.selectedIndex == 2,
                        selectedColor: selectedColor,
                        unselectedColor: unselectedColor,
                        onTap: () =>
                            context.read<BottomNavCubit>().changeTab(2),
                      ),
                      _NavItem(
                        icon: Icons.settings_outlined,
                        activeIcon: Icons.settings_rounded,
                        label: context.tr('settings'),
                        isSelected: state.selectedIndex == 3,
                        selectedColor: selectedColor,
                        unselectedColor: unselectedColor,
                        onTap: () =>
                            context.read<BottomNavCubit>().changeTab(3),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final Color selectedColor;
  final Color unselectedColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.unselectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? selectedColor : unselectedColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSelected ? activeIcon : icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
