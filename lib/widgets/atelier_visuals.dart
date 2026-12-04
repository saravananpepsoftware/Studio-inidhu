import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/fabric_model.dart';
import '../utils/constants.dart';

/// White rounded atelier card container with subtle Warm Greige border and soft shadow.
class AtelierCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final double radius;

  const AtelierCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.radius = AppConstants.cardRadius,
  });

  @override
  Widget build(BuildContext context) {
    final shadowBox = BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A131313),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(
        color: borderColor ?? AppColors.warmGreige,
        width: 1,
      ),
    );

    return DecoratedBox(
      decoration: shadowBox,
      child: Material(
        color: backgroundColor ?? AppColors.cardWhite,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                customBorder: shape,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}

/// Centers content cleanly on tablets & large screens while staying full-width on mobile.
class ResponsivePageBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsivePageBody({
    super.key,
    required this.child,
    this.maxWidth = AppConstants.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Circular dark Studio Indhu monogram emblem with red accent dot.
class AtelierLogoMark extends StatelessWidget {
  final double size;

  const AtelierLogoMark({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.obsidianDark,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: Color(0x18141322),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            'SI',
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.39,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.9,
            ),
          ),
          Transform.translate(
            offset: Offset(size * 0.02, -size * 0.01),
            child: Container(
              width: size * 0.145,
              height: size * 0.145,
              decoration: const BoxDecoration(
                color: AppColors.dotRed,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom-painted fabric swatch preview showing authentic weave/print textures.
class FabricSwatchVisual extends StatelessWidget {
  final Color primaryColor;
  final Color accentColor;
  final FabricPatternType patternType;
  final double width;
  final double height;
  final double borderRadius;
  final String? badgeText;

  const FabricSwatchVisual({
    super.key,
    required this.primaryColor,
    required this.accentColor,
    required this.patternType,
    this.width = 76,
    this.height = 76,
    this.borderRadius = 14,
    this.badgeText,
  });

  factory FabricSwatchVisual.fromFabric(
    FabricModel fabric, {
    double width = 76,
    double height = 76,
    double borderRadius = 14,
    String? badgeText,
  }) {
    return FabricSwatchVisual(
      primaryColor: fabric.primaryColor,
      accentColor: fabric.accentColor,
      patternType: fabric.patternType,
      width: width,
      height: height,
      borderRadius: borderRadius,
      badgeText: badgeText,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.warmGreige),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _FabricPatternPainter(
                primary: primaryColor,
                accent: accentColor,
                pattern: patternType,
              ),
            ),
            if (badgeText != null)
              Positioned(
                bottom: 6,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.charcoalBlack.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badgeText!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FabricPatternPainter extends CustomPainter {
  final Color primary;
  final Color accent;
  final FabricPatternType pattern;

  const _FabricPatternPainter({
    required this.primary,
    required this.accent,
    required this.pattern,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = primary;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final strokePaint = Paint()
      ..color = accent.withValues(alpha: 0.55)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    final fillAccent = Paint()
      ..color = accent.withValues(alpha: 0.42)
      ..style = PaintingStyle.fill;

    switch (pattern) {
      case FabricPatternType.solid:
        final sheen = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.16),
              Colors.transparent,
              accent.withValues(alpha: 0.18),
            ],
          ).createShader(Offset.zero & size);
        canvas.drawRect(Offset.zero & size, sheen);
        break;
      case FabricPatternType.linenWeave:
        for (double x = 4; x < size.width; x += 6) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), strokePaint);
        }
        for (double y = 4; y < size.height; y += 6) {
          canvas.drawLine(
            Offset(0, y),
            Offset(size.width, y),
            strokePaint..color = accent.withValues(alpha: 0.3),
          );
        }
        break;
      case FabricPatternType.stripe:
        for (double x = 6; x < size.width; x += 10) {
          canvas.drawLine(
            Offset(x, 0),
            Offset(x, size.height),
            strokePaint..strokeWidth = 1.6,
          );
        }
        break;
      case FabricPatternType.ikat:
        for (double y = 10; y < size.height + 12; y += 20) {
          for (double x = 10; x < size.width + 12; x += 20) {
            final path = Path()
              ..moveTo(x, y - 7)
              ..lineTo(x + 7, y)
              ..lineTo(x, y + 7)
              ..lineTo(x - 7, y)
              ..close();
            canvas.drawPath(path, fillAccent);
          }
        }
        break;
      case FabricPatternType.floralBlock:
      case FabricPatternType.embroidered:
        for (double y = 14; y < size.height; y += 22) {
          for (double x = 14; x < size.width; x += 22) {
            canvas.drawCircle(Offset(x, y), 4.2, fillAccent);
            canvas.drawCircle(Offset(x, y), 6.8, strokePaint);
          }
        }
        break;
      case FabricPatternType.silkBrocade:
      case FabricPatternType.jamdani:
        for (double y = 12; y < size.height; y += 18) {
          for (double x = (y ~/ 18).isEven ? 10 : 19; x < size.width; x += 18) {
            canvas.drawCircle(Offset(x, y), 2.8, fillAccent);
            canvas.drawLine(
              Offset(x - 5, y),
              Offset(x + 5, y),
              strokePaint..strokeWidth = 0.9,
            );
          }
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _FabricPatternPainter oldDelegate) {
    return oldDelegate.primary != primary ||
        oldDelegate.accent != accent ||
        oldDelegate.pattern != pattern;
  }
}

/// Sample photo preset catalog for simulated customer-owned fabric uploads.
class SampleFabricPhotoPreset {
  final String key;
  final String label;
  final Color primary;
  final Color accent;
  final FabricPatternType pattern;

  const SampleFabricPhotoPreset({
    required this.key,
    required this.label,
    required this.primary,
    required this.accent,
    required this.pattern,
  });

  static const List<SampleFabricPhotoPreset> presets = [
    SampleFabricPhotoPreset(
      key: 'crimson_silk',
      label: 'Crimson Silk Brocade',
      primary: Color(0xFFB52B24),
      accent: Color(0xFFE1B86B),
      pattern: FabricPatternType.silkBrocade,
    ),
    SampleFabricPhotoPreset(
      key: 'ivory_santoon',
      label: 'Ivory Raw Silk',
      primary: Color(0xFFF3ECE0),
      accent: Color(0xFFC9BCA7),
      pattern: FabricPatternType.linenWeave,
    ),
    SampleFabricPhotoPreset(
      key: 'emerald_ikat',
      label: 'Emerald Double Ikat',
      primary: Color(0xFF28594B),
      accent: Color(0xFFE7D9C2),
      pattern: FabricPatternType.ikat,
    ),
    SampleFabricPhotoPreset(
      key: 'gold_organza',
      label: 'Gold Tissue Organza',
      primary: Color(0xFFEAD9BA),
      accent: Color(0xFFB89658),
      pattern: FabricPatternType.solid,
    ),
    SampleFabricPhotoPreset(
      key: 'plum_banarasi',
      label: 'Plum Vintage Zari',
      primary: Color(0xFF5D2A42),
      accent: Color(0xFFD8B572),
      pattern: FabricPatternType.floralBlock,
    ),
    SampleFabricPhotoPreset(
      key: 'ivory_cotton',
      label: 'Natural Cotton Mulmul',
      primary: Color(0xFFF8F4EC),
      accent: Color(0xFFB5ACA0),
      pattern: FabricPatternType.jamdani,
    ),
  ];

  static SampleFabricPhotoPreset resolve(String key) {
    return presets.firstWhere(
      (p) => p.key == key,
      orElse: () => SampleFabricPhotoPreset(
        key: key,
        label: key.isEmpty ? 'Uploaded Fabric' : key,
        primary: const Color(0xFFD6D0C4),
        accent: const Color(0xFF8C8478),
        pattern: FabricPatternType.linenWeave,
      ),
    );
  }
}

/// Visual preview of a customer-owned fabric photo placeholder.
class CustomerFabricPhotoVisual extends StatelessWidget {
  final String imageKey;
  final double width;
  final double height;

  const CustomerFabricPhotoVisual({
    super.key,
    required this.imageKey,
    this.width = 76,
    this.height = 76,
  });

  @override
  Widget build(BuildContext context) {
    final preset = SampleFabricPhotoPreset.resolve(imageKey);
    return FabricSwatchVisual(
      primaryColor: preset.primary,
      accentColor: preset.accent,
      patternType: preset.pattern,
      width: width,
      height: height,
      badgeText: 'Photo',
    );
  }
}

/// Deterministic QR code graphic rendered via CustomPainter for fabric tags & scanner UI.
class QrMatrixGraphic extends StatelessWidget {
  final String data;
  final double size;
  final Color color;

  const QrMatrixGraphic({
    super.key,
    required this.data,
    this.size = 110,
    this.color = AppColors.charcoalBlack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warmGreige),
      ),
      child: CustomPaint(
        painter: _QrPainter(data: data, color: color),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final String data;
  final Color color;

  const _QrPainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const grid = 15;
    final cell = size.width / grid;
    final paint = Paint()..color = color;

    void drawFinder(int gx, int gy) {
      for (var y = 0; y < 5; y++) {
        for (var x = 0; x < 5; x++) {
          final isBorder = x == 0 || x == 4 || y == 0 || y == 4;
          final isCenter = x == 2 && y == 2;
          if (isBorder || isCenter) {
            canvas.drawRect(
              Rect.fromLTWH((gx + x) * cell, (gy + y) * cell, cell * 0.92, cell * 0.92),
              paint,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(grid - 5, 0);
    drawFinder(0, grid - 5);

    final seed = data.codeUnits.fold<int>(17, (a, b) => (a * 31 + b) & 0x7fffffff);
    final rng = math.Random(seed);

    for (var y = 0; y < grid; y++) {
      for (var x = 0; x < grid; x++) {
        final inTopLeft = x < 6 && y < 6;
        final inTopRight = x >= grid - 6 && y < 6;
        final inBottomLeft = x < 6 && y >= grid - 6;
        if (inTopLeft || inTopRight || inBottomLeft) continue;
        if (rng.nextBool()) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell * 0.88, cell * 0.88),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.color != color;
}

/// Tailoring silhouette illustration rendered with crisp atelier line art for garment cards.
class GarmentIllustration extends StatelessWidget {
  final String category;
  final double size;
  final Color color;

  const GarmentIllustration({
    super.key,
    required this.category,
    this.size = 48,
    this.color = AppColors.charcoalBlack,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GarmentSilhouettePainter(category: category, color: color),
      ),
    );
  }
}

class _GarmentSilhouettePainter extends CustomPainter {
  final String category;
  final Color color;

  const _GarmentSilhouettePainter({required this.category, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentFill = Paint()
      ..color = AppColors.crimsonRed.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    final path = Path();
    switch (category) {
      case 'Pant':
        path
          ..moveTo(w * 0.30, h * 0.16)
          ..lineTo(w * 0.70, h * 0.16)
          ..lineTo(w * 0.74, h * 0.88)
          ..lineTo(w * 0.56, h * 0.88)
          ..lineTo(w * 0.50, h * 0.44)
          ..lineTo(w * 0.44, h * 0.88)
          ..lineTo(w * 0.26, h * 0.88)
          ..close();
        break;
      case 'Shirt':
      case 'Top':
      case 'Short Top':
        final bottomY = category == 'Short Top' ? 0.68 : 0.78;
        path
          ..moveTo(w * 0.36, h * 0.16)
          ..lineTo(w * 0.50, h * 0.24)
          ..lineTo(w * 0.64, h * 0.16)
          ..lineTo(w * 0.82, h * 0.28)
          ..lineTo(w * 0.75, h * 0.46)
          ..lineTo(w * 0.66, h * 0.40)
          ..lineTo(w * 0.68, h * bottomY)
          ..lineTo(w * 0.32, h * bottomY)
          ..lineTo(w * 0.34, h * 0.40)
          ..lineTo(w * 0.25, h * 0.46)
          ..lineTo(w * 0.18, h * 0.28)
          ..close();
        break;
      case 'Gown':
      case 'Maxi':
      case 'Midi':
        final flare = category == 'Gown' ? 0.84 : (category == 'Maxi' ? 0.78 : 0.74);
        final hemY = category == 'Midi' ? 0.82 : 0.90;
        path
          ..moveTo(w * 0.37, h * 0.14)
          ..lineTo(w * 0.50, h * 0.22)
          ..lineTo(w * 0.63, h * 0.14)
          ..lineTo(w * 0.70, h * 0.36)
          ..lineTo(w * flare, h * hemY)
          ..lineTo(w * (1 - flare), h * hemY)
          ..lineTo(w * 0.30, h * 0.36)
          ..close();
        break;
      case 'Kurti':
      case 'Single Garment':
      default:
        path
          ..moveTo(w * 0.36, h * 0.14)
          ..lineTo(w * 0.50, h * 0.22)
          ..lineTo(w * 0.64, h * 0.14)
          ..lineTo(w * 0.80, h * 0.28)
          ..lineTo(w * 0.74, h * 0.44)
          ..lineTo(w * 0.65, h * 0.38)
          ..lineTo(w * 0.70, h * 0.86)
          ..lineTo(w * 0.30, h * 0.86)
          ..lineTo(w * 0.35, h * 0.38)
          ..lineTo(w * 0.26, h * 0.44)
          ..lineTo(w * 0.20, h * 0.28)
          ..close();
        break;
    }

    canvas.drawPath(path, accentFill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _GarmentSilhouettePainter oldDelegate) =>
      oldDelegate.category != category || oldDelegate.color != color;
}

/// Clean pill dropdown for filtering fabric categories (`All`, `Running Fabrics`, `Unstitched Salwar Materials`).
class FabricCategoryDropdown extends StatelessWidget {
  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  const FabricCategoryDropdown({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      initialValue: selected,
      tooltip: 'Filter fabric category',
      onSelected: onSelected,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (_) => [
        for (final cat in categories)
          PopupMenuItem<String>(
            value: cat,
            child: Row(
              children: [
                Icon(
                  Icons.layers_outlined,
                  size: 17,
                  color: cat == selected
                      ? AppColors.royalPurple
                      : AppColors.obsidianDark,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    cat,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          cat == selected ? FontWeight.w700 : FontWeight.w500,
                      color: cat == selected
                          ? AppColors.royalPurple
                          : AppColors.obsidianDark,
                    ),
                  ),
                ),
                if (cat == selected)
                  const Icon(
                    Icons.check_rounded,
                    size: 17,
                    color: AppColors.royalPurple,
                  ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.lavenderBorder),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0B141322),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.layers_outlined,
              size: 17,
              color: AppColors.royalPurple,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                selected,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.obsidianDark,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 19,
              color: AppColors.mutedCharcoal,
            ),
          ],
        ),
      ),
    );
  }
}
