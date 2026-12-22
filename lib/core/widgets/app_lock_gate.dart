import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:budget_master/core/localization/app_localizations.dart';
import 'package:budget_master/core/resources/assets_manager.dart';
import 'package:budget_master/core/resources/color_manager.dart';
import 'package:budget_master/features/settings/presentation/manager/app_lock_cubit.dart';

class AppLockGate extends StatefulWidget {
  final Widget child;

  const AppLockGate({super.key, required this.child});

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  bool _promptedForCurrentLock = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = context.read<AppLockCubit>();
    if (state == AppLifecycleState.paused) {
      cubit.lockIfEnabled();
      _promptedForCurrentLock = false;
    } else if (state == AppLifecycleState.resumed) {
      if (cubit.state.isLocked && !_promptedForCurrentLock) {
        _triggerUnlock();
      }
    }
  }

  void _triggerUnlock() {
    if (!mounted) return;
    _promptedForCurrentLock = true;
    context.read<AppLockCubit>().unlock(
          reason: context.tr('biometric_reason_unlock'),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppLockCubit, AppLockState>(
      listener: (context, state) {
        if (state.isLocked && !_promptedForCurrentLock) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _triggerUnlock();
          });
        } else if (!state.isLocked) {
          _promptedForCurrentLock = false;
        }
      },
      builder: (context, state) {
        return Stack(
          children: [
            widget.child,
            if (state.isLocked)
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF0F766E),
                          Color(0xFF0B1120),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(26),
                              child: Image.asset(
                                AppImages.appLogo,
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              context.tr('app_locked_title'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.tr('app_locked_sub'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 36),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorManager.primaryLight,
                                  foregroundColor: ColorManager.darkBackground,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: state.isAuthenticating
                                    ? null
                                    : () {
                                        context.read<AppLockCubit>().unlock(
                                              reason: context.tr(
                                                  'biometric_reason_unlock'),
                                            );
                                      },
                                icon: const Icon(Icons.fingerprint_rounded,
                                    size: 24),
                                label: Text(
                                  context.tr('unlock_biometrics'),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
