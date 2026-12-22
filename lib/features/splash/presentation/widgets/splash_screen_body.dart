import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:budget_master/core/resources/assets_manager.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/core/resources/strings_manager.dart';

class SplashScreenBody extends StatelessWidget {
  const SplashScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0F766E),
            Color(0xFF0D9488),
            Color(0xFF0B1120),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(height: 24),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  child: Image.asset(AppImages.appLogo, fit: BoxFit.contain),
                )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .scale(begin: const Offset(0.85, 0.85)),
                const SizedBox(height: 22),
                const Text(
                  AppStrings.appName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ).animate().fadeIn(delay: 200.ms, duration: 450.ms),
                const SizedBox(height: 6),
                Text(
                  'Track · Plan · Save Smarter',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.4,
                  ),
                ).animate().fadeIn(delay: 350.ms, duration: 450.ms),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: Column(
                children: [
                  Text(
                    AppStrings.developedBy,
                    style: TextStyle(
                      color: ColorManager.primaryLight.withValues(alpha: 0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    AppStrings.mohamedShehata,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 450.ms, duration: 450.ms),
            ),
          ],
        ),
      ),
    );
  }
}
