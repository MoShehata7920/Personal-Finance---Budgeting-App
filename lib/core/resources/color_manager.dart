import 'package:flutter/material.dart';

class ColorManager {
  // Brand Primary (Emerald Teal Fintech)
  static const Color primary = Color(0xFF0D9488);
  static const Color primaryLight = Color(0xFF2DD4BF);
  static const Color primaryDark = Color(0xFF0F766E);
  static const Color primaryDeep = Color(0xFF115E59);

  // Secondary Accent (Indigo Violet for Goals & Analytics)
  static const Color accent = Color(0xFF6366F1);
  static const Color accentLight = Color(0xFF818CF8);
  static const Color accentDark = Color(0xFF4F46E5);

  // Financial Indicators
  static const Color income = Color(0xFF10B981);
  static const Color incomeLight = Color(0xFFD1FAE5);
  static const Color incomeDarkBg = Color(0xFF064E3B);

  static const Color expense = Color(0xFFF43F5E);
  static const Color expenseLight = Color(0xFFFFE4E6);
  static const Color expenseDarkBg = Color(0xFF4C0519);

  // Light Mode Surfaces & Text
  static const Color lightBackground = Color(0xFFF3F6F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightCardMuted = Color(0xFFF8FAFC);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightDivider = Color(0xFFE2E8F0);

  // Dark Mode Surfaces & Text (Obsidian Slate)
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111A2E);
  static const Color darkCard = Color(0xFF152036);
  static const Color darkCardMuted = Color(0xFF1B2842);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkDivider = Color(0xFF23324D);

  // Status & Utility
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFF43F5E);

  // Curated Category & Chart Palette
  static const List<Color> categoryPalette = [
    Color(0xFF0D9488), // Teal
    Color(0xFFF97316), // Orange
    Color(0xFF6366F1), // Indigo
    Color(0xFFF43F5E), // Rose
    Color(0xFF0EA5E9), // Sky
    Color(0xFF8B5CF6), // Violet
    Color(0xFF10B981), // Emerald
    Color(0xFFEAB308), // Amber
    Color(0xFFEC4899), // Pink
    Color(0xFF14B8A6), // Cyan-Teal
    Color(0xFF3B82F6), // Blue
    Color(0xFF84CC16), // Lime
  ];

  static Color categoryColorAt(int index) {
    return categoryPalette[index.abs() % categoryPalette.length];
  }
}
