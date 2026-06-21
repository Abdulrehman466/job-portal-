import 'package:flutter/material.dart';

/// Centralized color palette so light & dark themes stay consistent.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF2F6FED);
  static const Color primaryDark = Color(0xFF4C8DFF);
  static const Color secondary = Color(0xFF13C296);
  static const Color accent = Color(0xFFFF8A3D);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Light theme neutrals
  static const Color lightBackground = Color(0xFFF6F8FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE5E9F0);
  static const Color lightTextPrimary = Color(0xFF101828);
  static const Color lightTextSecondary = Color(0xFF667085);

  // Dark theme neutrals
  static const Color darkBackground = Color(0xFF0E1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkBorder = Color(0xFF2A2F3A);
  static const Color darkTextPrimary = Color(0xFFF2F4F7);
  static const Color darkTextSecondary = Color(0xFF9AA4B2);

  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'shortlisted':
      case 'offered':
        return success;
      case 'underreview':
      case 'under_review':
      case 'interview':
        return warning;
      case 'rejected':
      case 'withdrawn':
        return error;
      default:
        return info;
    }
  }
}
