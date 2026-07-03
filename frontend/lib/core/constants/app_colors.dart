/// App color palette — curated medical theme.
///
/// Primary: Deep Medical Blue (#185FA5)
/// Secondary: Healing Teal (#0F6E56)
/// Accent: Warm Amber (#EF9F27)
/// Admin: Rich Terracotta (#993C1D)
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary (Medical Blue) ──
  static const Color primary = Color(0xFF185FA5);
  static const Color primaryLight = Color(0xFF3A7FCA);
  static const Color primaryDark = Color(0xFF0D4178);
  static const Color primarySurface = Color(0xFFE6F1FB);

  // ── Secondary (Healing Teal) ──
  static const Color secondary = Color(0xFF0F6E56);
  static const Color secondaryLight = Color(0xFF1A9B7A);
  static const Color secondaryDark = Color(0xFF084D3C);
  static const Color secondarySurface = Color(0xFFE1F5EE);

  // ── Accent (Warm Amber) ──
  static const Color accent = Color(0xFFEF9F27);
  static const Color accentLight = Color(0xFFF5BE5E);
  static const Color accentDark = Color(0xFFC47D0E);
  static const Color accentSurface = Color(0xFFFAEEDA);

  // ── Admin (Rich Terracotta) ──
  static const Color admin = Color(0xFF993C1D);
  static const Color adminLight = Color(0xFFBF5A3A);
  static const Color adminSurface = Color(0xFFFDE8E0);

  // ── Neutrals ──
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF8FAFB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F4F8);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F4F8);
  static const Color divider = Color(0xFFEEF2F6);

  // ── Text ──
  static const Color textPrimary = Color(0xFF1A202C);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // ── Semantic ──
  static const Color success = Color(0xFF10B981);
  static const Color successSurface = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSurface = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorSurface = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoSurface = Color(0xFFDBEAFE);

  // ── Dark mode ──
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF334155);
  static const Color darkBorder = Color(0xFF475569);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF2B7FD4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, Color(0xFF1DB389)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF0D4178), primary, Color(0xFF2B7FD4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
