import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/widgets/app_guide_sheet.dart';
import 'package:budget_master/core/widgets/user_avatar.dart';
import 'package:budget_master/features/home/presentation/view/widgets/home_screen_body.dart';
import 'package:budget_master/features/set_up_user/presentation/manager/user_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greetingKey() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'good_morning';
    if (hour < 17) return 'good_afternoon';
    return 'good_evening';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserCubit>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 20,
        title: Row(
          children: [
            UserAvatar(name: user.name, imagePath: user.imagePath, radius: 21),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(_greetingKey()),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? ColorManager.darkTextSecondary
                          : ColorManager.lightTextSecondary,
                    ),
                  ),
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: IconButton.filledTonal(
              onPressed: () => AppGuideSheet.show(context),
              tooltip: context.tr('app_guide_title'),
              icon: const Icon(Icons.help_outline_rounded, size: 20),
            ),
          ),
        ],
      ),
      body: const HomeScreenBody(),
    );
  }
}
