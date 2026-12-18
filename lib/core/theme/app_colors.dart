import 'package:flutter/material.dart';

/// MOTHERMIND design tokens adhering strictly to the required calming palette.
class AppColors {
  AppColors._();

  static const Color primaryPurple = Color(0xFF5017D5);
  static const Color secondaryViolet = Color(0xFF8654F5);
  static const Color lavender = Color(0xFFC4B5FD);
  static const Color lightLavender = Color(0xFFE7DFFF);
  static const Color background = Color(0xFFF9F8FC);
  static const Color textColor = Color(0xFF101B3D);

  // Supporting semantic & surface shades
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF535B78);
  static const Color borderSoft = Color(0xFFE2D9FB);

  static const Color successCalm = Color(0xFF1B8A5A);
  static const Color successSurface = Color(0xFFE6F6EE);
  static const Color warningWarm = Color(0xFFB45309);
  static const Color warningSurface = Color(0xFFFEF3C7);
  static const Color urgentRed = Color(0xFFB91C1C);
  static const Color urgentSurface = Color(0xFFFEE2E2);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPurple, secondaryViolet],
  );

  static const LinearGradient softLavenderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lightLavender, background],
  );

  static const LinearGradient cardGlowGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF3EEFF), surfaceWhite],
  );
}
