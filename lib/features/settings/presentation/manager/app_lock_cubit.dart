import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:budget_master/core/services/biometric_auth_service.dart';

class AppLockState extends Equatable {
  final bool isEnabled;
  final bool isLocked;
  final bool isAuthenticating;
  final bool isSupported;

  const AppLockState({
    this.isEnabled = false,
    this.isLocked = false,
    this.isAuthenticating = false,
    this.isSupported = true,
  });

  AppLockState copyWith({
    bool? isEnabled,
    bool? isLocked,
    bool? isAuthenticating,
    bool? isSupported,
  }) {
    return AppLockState(
      isEnabled: isEnabled ?? this.isEnabled,
      isLocked: isLocked ?? this.isLocked,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      isSupported: isSupported ?? this.isSupported,
    );
  }

  @override
  List<Object?> get props => [isEnabled, isLocked, isAuthenticating, isSupported];
}

class AppLockCubit extends Cubit<AppLockState> {
  static const String lockKey = 'appLockEnabled';
  final BiometricAuthService _authService;

  AppLockCubit({BiometricAuthService? authService})
      : _authService = authService ?? BiometricAuthService(),
        super(const AppLockState()) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(lockKey) ?? false;
    final supported = await _authService.isDeviceSupported();
    emit(state.copyWith(
      isEnabled: enabled && supported,
      isLocked: enabled && supported,
      isSupported: supported,
    ));
  }

  Future<bool> setAppLockEnabled(
    bool enable, {
    required String reason,
  }) async {
    if (state.isAuthenticating) return false;

    final supported = await _authService.isDeviceSupported();
    if (enable && !supported) {
      emit(state.copyWith(isSupported: false));
      return false;
    }

    emit(state.copyWith(isAuthenticating: true));
    final verified = await _authService.authenticate(reason: reason);
    if (!verified) {
      emit(state.copyWith(isAuthenticating: false));
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(lockKey, enable);
    emit(state.copyWith(
      isEnabled: enable,
      isLocked: false,
      isAuthenticating: false,
      isSupported: supported,
    ));
    return true;
  }

  void lockIfEnabled() {
    if (state.isEnabled && !state.isAuthenticating && !state.isLocked) {
      emit(state.copyWith(isLocked: true));
    }
  }

  Future<void> unlock({required String reason}) async {
    if (!state.isLocked || state.isAuthenticating) return;

    emit(state.copyWith(isAuthenticating: true));
    final success = await _authService.authenticate(reason: reason);
    emit(state.copyWith(
      isLocked: !success,
      isAuthenticating: false,
    ));
  }
}
