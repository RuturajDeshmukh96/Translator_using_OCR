import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette — clean dark/black theme
  static const Color background    = Color(0xFF0F0F0F); // Near black
  static const Color surface       = Color(0xFF1A1A1A); // Dark gray
  static const Color surfaceLight  = Color(0xFF2D2D2D); // Lighter gray
  static const Color card          = Color(0xFF1E1E1E);
  static const Color cardBorder    = Color(0xFF333333);

  // Accent
  static const Color accent        = Color(0xFF3B82F6); // Brighter blue for dark mode
  static const Color accentDark    = Color(0xFF2563EB);
  static const Color accentGlow    = Color(0x333B82F6);

  // Secondary
  static const Color secondary     = Color(0xFF8B5CF6);
  static const Color secondaryGlow = Color(0x338B5CF6);

  // Status
  static const Color success       = Color(0xFF22C55E);
  static const Color warning       = Color(0xFFFACC15);
  static const Color error         = Color(0xFFEF4444);
  static const Color info          = Color(0xFF3B82F6);

  // Text
  static const Color textPrimary   = Color(0xFFF8FAFC); // White/Very light gray
  static const Color textSecondary = Color(0xFF94A3B8); // Muted gray
  static const Color textMuted     = Color(0xFF64748B);

  // Language colors
  static const Color nepaliColor   = Color(0xFFEA580C);
  static const Color sinhalaColor  = Color(0xFF16A34A);
  static const Color marathiColor  = Color(0xFFE11D48); // Rose/Red for Marathi

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1A1A1A), Color(0xFF0F0F0F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1E1E1E), Color(0xFF1A1A1A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
