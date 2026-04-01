import 'package:flutter/material.dart';

abstract final class NexusColors {
  // ── Brand ──────────────────────────────────────────────────
  static const Color brand = Color(0xFF6C5CE7);
  static const Color brandLight = Color(0xFFA78BFA);
  static const Color brandDark = Color(0xFF4C3FB5);

  // ── Accent ─────────────────────────────────────────────────
  static const Color accent = Color(0xFF00D2FF);
  static const Color accentWarm = Color(0xFFFF6B9D);

  // ── Semantic ───────────────────────────────────────────────
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFD600);
  static const Color error = Color(0xFFFF5252);
  static const Color info = Color(0xFF448AFF);

  // ────────────────────────────────────────────────────────────
  // DARK THEME PALETTE
  // ────────────────────────────────────────────────────────────
  static const Color darkBg = Color(0xFF0A0A10);
  static const Color darkSurface = Color(0xFF12121C);
  static const Color darkSurfaceVariant = Color(0xFF1A1A28);
  static const Color darkCard = Color(0xFF161622);
  static const Color darkCardGlass = Color(0x2016162A);
  static const Color darkBorder = Color(0xFF252538);
  static const Color darkDivider = Color(0xFF1E1E30);

  static const Color darkTextPrimary = Color(0xFFF0F0FA);
  static const Color darkTextSecondary = Color(0xFFA0A0BC);
  static const Color darkTextTertiary = Color(0xFF6A6A84);
  static const Color darkTextInverse = Color(0xFF0A0A10);

  // ────────────────────────────────────────────────────────────
  // LIGHT THEME PALETTE
  // ────────────────────────────────────────────────────────────
  static const Color lightBg = Color(0xFFF6F6FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF0F0F8);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightCardGlass = Color(0xB0FFFFFF);
  static const Color lightBorder = Color(0xFFE2E2EE);
  static const Color lightDivider = Color(0xFFECECF4);

  static const Color lightTextPrimary = Color(0xFF1A1A2E);
  static const Color lightTextSecondary = Color(0xFF5C5C78);
  static const Color lightTextTertiary = Color(0xFF9898AE);
  static const Color lightTextInverse = Color(0xFFF0F0FA);

  // ── Gradients ──────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brand, Color(0xFF8B5CF6), accent],
  );

  static const LinearGradient darkSurfaceGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF12121C), Color(0xFF0A0A10)],
  );

  static const LinearGradient shimmerGradient = LinearGradient(
    begin: Alignment(-1.0, -0.3),
    end: Alignment(1.0, 0.3),
    colors: [
      Color(0xFF1A1A28),
      Color(0xFF252538),
      Color(0xFF1A1A28),
    ],
  );

  // ── Online / Presence ──────────────────────────────────────
  static const Color online = Color(0xFF00E676);
  static const Color idle = Color(0xFFFFD600);
  static const Color offline = Color(0xFF6A6A84);
  static const Color busy = Color(0xFFFF5252);

  // ── Message Bubble ─────────────────────────────────────────
  static const Color ownBubbleDark = Color(0xFF2A2458);
  static const Color otherBubbleDark = Color(0xFF1A1A28);
  static const Color ownBubbleLight = Color(0xFFE8E0FF);
  static const Color otherBubbleLight = Color(0xFFF0F0F8);
}
