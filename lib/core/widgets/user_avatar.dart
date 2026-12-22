import 'dart:io';
import 'package:flutter/material.dart';
import 'package:budget_master/core/resources/color_manager.dart';

class UserAvatar extends StatelessWidget {
  final String name;
  final String imagePath;
  final double radius;

  const UserAvatar({
    super.key,
    required this.name,
    required this.imagePath,
    this.radius = 22,
  });

  String get _initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'BM';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasValidFile = imagePath.isNotEmpty &&
        !imagePath.startsWith('assets/') &&
        File(imagePath).existsSync();

    if (hasValidFile) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(imagePath)),
      );
    }

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [ColorManager.primary, ColorManager.accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.72,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
