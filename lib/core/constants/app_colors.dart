import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // ── Primary brand palette ──
  static const Color primary = Color(0xFF2EA1B8);
  static const Color primaryDark = Color(0xFF1A7A8C);
  static const Color primaryLight = Color(0xFF5EC4D8);

  // ── App background ──
  static const Color scaffoldBg = Color(0xFFF2F7F8);
  static const Color bgWhite = Colors.white;
  static const Color bgGradientTop = Colors.white;
  static const Color bgGradientMid = Color(0xFFF0F9FA);
  static const Color bgGradientBottom = Color(0xFFE6F4F6);

  // ── Text on light ──
  static const Color textPrimary = Color(0xFF0F1A24);
  static const Color textSecondary = Color(0xFF5A7B8C);
  static const Color textMuted = Color(0xFF7B96A8);
  static const Color textHint = Color(0xFF6A8699);

  // ── Card / Surface ──
  static const Color cardBg = Colors.white;
  static const Color cardBorder = Color(0xFFEFF5F6);
  static const Color surfaceTint = Color(0xFFE3F4F6);
  static const Color surfaceLight = Color(0xFFEFF7F8);
  static const Color surfaceTrack = Color(0xFFE8F6F8);

  // ── Icon circles ──
  static const Color iconCircleBg = Color(0xFFB9E2E9);
  static const Color iconCircleFg = Color(0xFF0F7F95);

  // ── Onboarding gradient backgrounds (dark - legacy) ──
  static const Color onboardingGradientStart = Color(0xFF0A1628);
  static const Color onboardingGradientMid = Color(0xFF0D2137);
  static const Color onboardingGradientEnd = Color(0xFF132E4A);

  // ── Accent orbs (decorative floating circles) ──
  static const Color accentCyan = Color(0xFF2DD4BF);
  static const Color accentBlue = Color(0xFF38BDF8);
  static const Color accentIndigo = Color(0xFF818CF8);
  static const Color accentViolet = Color(0xFFA78BFA);
  static const Color accentTeal = Color(0xFF14B8A6);

  // ── Glassmorphism (legacy dark) ──
  static const Color glassWhite = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color glassBorderSubtle = Color(0x1AFFFFFF);
  static const Color glassSurface = Color(0x0DFFFFFF);
  static const Color glassHighlight = Color(0x26FFFFFF);
  static const Color dropdownBackground = Color(0xFF1A2E45);

  // ── Text on dark (legacy) ──
  static const Color textOnDark = Color(0xFFF1F5F9);
  static const Color textOnDarkMuted = Color(0xB3CBD5E1);
  static const Color textOnDarkSubtle = Color(0x8094A3B8);

  // ── Functional ──
  static const Color success = Color(0xFF34D399);
  static const Color successSurface = Color(0x1A34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color warningSurface = Color(0x1AFBBF24);
  static const Color error = Color(0xFFEF4444);
  static const Color errorSurface = Color(0x1AEF4444);

  // ── Primary button gradient (teal) ──
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient buttonGradientPressed = LinearGradient(
    colors: [Color(0xFF20B2A0), Color(0xFF2CA8E0)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // ── Light card shadow ──
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: primary.withValues(alpha: 13),
      offset: const Offset(0, 4),
      blurRadius: 12,
    ),
  ];
}
