import 'package:flutter/material.dart';

/// Brand colors and design constants matching the Studio Indhu purple-lilac atelier UI.
class AppColors {
  AppColors._();

  // Primary Brand Palette (matching reference UI design)
  static const Color royalPurple = Color(0xFF7C2AE8);
  static const Color deepPurple = Color(0xFF5B17C2);
  static const Color brightPurple = Color(0xFF9E55F0);
  static const Color softLavender = Color(0xFFF7F5FC);
  static const Color lavenderBorder = Color(0xFFE7E1F4);
  static const Color obsidianDark = Color(0xFF141322);
  static const Color dotRed = Color(0xFFE53935);

  // Semantic aliases preserving existing references across modules
  static const Color charcoalBlack = obsidianDark;
  static const Color crimsonRed = royalPurple;
  static const Color warmGreige = lavenderBorder;
  static const Color softIvory = softLavender;

  // Surface and typography tones
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color softSurface = Color(0xFFF2ECFC);
  static const Color mutedCharcoal = Color(0xFF5E5A6D);
  static const Color subtleText = Color(0xFF7D788D);
  static const Color crimsonSoft = Color(0xFFEEE4FC);

  // Hero Banner Gradient
  static const Color heroGradStart = Color(0xFFF2EDFE);
  static const Color heroGradMid = Color(0xFFE0D1FC);
  static const Color heroGradEnd = Color(0xFFC8B0FA);

  // Semantic & Status Colors
  static const Color statusConfirmed = Color(0xFF1E9E5A);
  static const Color statusConfirmedBg = Color(0xFFE7F9EE);
  static const Color statusProgress = Color(0xFFE58A1E);
  static const Color statusProgressBg = Color(0xFFFEF5E7);
  static const Color statusReady = Color(0xFF288CE0);
  static const Color statusReadyBg = Color(0xFFEAF4FD);
  static const Color statusNeutralBg = Color(0xFFEEEAF7);
  static const Color errorRed = Color(0xFFD93848);
  static const Color errorRedBg = Color(0xFFFCECEF);

  // Dashboard 6 Pastel Metric Card Palettes
  static const Color metricTotalBg = Color(0xFFF2ECFE);
  static const Color metricTotalWave = Color(0xFFE2D3FD);
  static const Color metricTotalIcon = Color(0xFF7C2AE8);

  static const Color metricNewBg = Color(0xFFFDEFF6);
  static const Color metricNewWave = Color(0xFFF8D0E4);
  static const Color metricNewIcon = Color(0xFFE03E8C);

  static const Color metricActiveBg = Color(0xFFFEF6EA);
  static const Color metricActiveWave = Color(0xFFFDE0B5);
  static const Color metricActiveIcon = Color(0xFFE68A1E);

  static const Color metricCompletedBg = Color(0xFFECFDF3);
  static const Color metricCompletedWave = Color(0xFFBDF0D1);
  static const Color metricCompletedIcon = Color(0xFF1FA75F);

  static const Color metricPendingBg = Color(0xFFEEF7FE);
  static const Color metricPendingWave = Color(0xFFC4E2FA);
  static const Color metricPendingIcon = Color(0xFF258CE0);

  static const Color metricTodayBg = Color(0xFFF9EEFE);
  static const Color metricTodayWave = Color(0xFFEBCBF9);
  static const Color metricTodayIcon = Color(0xFF9A2EE0);
}

/// Shared spacing, radii, and domain constants across the application.
class AppConstants {
  AppConstants._();

  static const String brandName = 'Studio Indhu';
  static const String brandTagline = 'Bespoke Tailoring Atelier';
  static const String defaultOwnerName = 'Vasuki';

  static const double cardRadius = 20.0;
  static const double inputRadius = 14.0;
  static const double buttonRadius = 14.0;
  static const double pillRadius = 999.0;

  static const double pagePadding = 16.0;
  static const double cardPadding = 16.0;
  static const double maxContentWidth = 1040.0;
  static const double tabletBreakpoint = 720.0;

  static const List<String> trialSizes = [
    'XS',
    'S',
    'M',
    'L',
    'XL',
    'XXL',
    '3XL',
    '4XL',
    'Custom',
  ];

  static const List<String> fabricCategories = [
    'Running Fabrics',
    'Unstitched Salwar Materials',
  ];

  static const List<String> garmentCategories = [
    'Single Garment',
    'Midi',
    'Maxi',
    'Gown',
    'Top',
    'Shirt',
    'Short Top',
    'Kurti',
    'Pant',
  ];

  static const double defaultTrialSwatchMeters = 1.0;
  static const double defaultInHouseLiningPricePerMeter = 120.0;
  static const double defaultContrastLiningPricePerMeter = 160.0;
  static const double defaultLiningMetersPerGarment = 2.0;

  static const String measurementUnit = 'in';
  static const String fabricUnit = 'm';
}
