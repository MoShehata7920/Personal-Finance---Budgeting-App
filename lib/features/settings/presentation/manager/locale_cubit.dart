import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  static const String localeKey = 'appLocale';

  LocaleCubit() : super(const Locale('en')) {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(localeKey) ?? 'en';
    emit(Locale(code));
  }

  Future<void> setLocale(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(localeKey, languageCode);
    emit(Locale(languageCode));
  }

  Future<void> toggleLocale() async {
    final next = state.languageCode == 'ar' ? 'en' : 'ar';
    await setLocale(next);
  }
}
