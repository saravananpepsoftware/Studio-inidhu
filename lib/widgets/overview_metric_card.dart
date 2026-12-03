import 'package:flutter/material.dart';

/// Visual variant corresponding to each of the 6 Atelier Overview KPI cards.
enum OverviewMetricStyle {
  totalCustomers,
  newCustomers,
  activeOrders,
  completedOrders,
  pendingOrders,
  todayOrders,
}

/// Glossy pastel ribbon KPI card with a glowing circular medallion on the left,
/// bold counter + label in the center, and a signature painted wing/wave accent on the right.
class OverviewMetricCard extends StatelessWidget {
  final OverviewMetricStyle style;
  final String value;
  final String label;
  final VoidCallback onTap;

  const OverviewMetricCard({
    super.key,
    required this.style,
    required this.value,
    required this.label,
    required this.onTap,
  });

  _MetricPalette get _palette {
    switch (style) {
      case OverviewMetricStyle.totalCustomers:
        return const _MetricPalette(
          medLight: Color(0xFFA05CFF),
          medDark: Color(0xFF5D15EA),
          wingLight: Color(0xFFAB6DFF),
          wingDark: Color(0xFF6B1BE8),
          bodyLeft: Color(0xFFFCF9FF),
          bodyRight: Color(0xFFEBDDFE),
          borderTint: Color(0xFFE7D7FF),
          shadowTint: Color(0xFF8B46FA),
          icon: Icons.groups_rounded,
        );
      case OverviewMetricStyle.newCustomers:
        return const _MetricPalette(
          medLight: Color(0xFFFF6BA8),
          medDark: Color(0xFFE91B6E),
          wingLight: Color(0xFFFF6BA8),
          wingDark: Color(0xFFEA1D70),
          bodyLeft: Color(0xFFFFF8FB),
          bodyRight: Color(0xFFFFDCEB),
          borderTint: Color(0xFFFFD5E7),
          shadowTint: Color(0xFFF2468E),
          icon: Icons.person_add_alt_1_rounded,
        );
      case OverviewMetricStyle.activeOrders:
        return const _MetricPalette(
          medLight: Color(0xFFFFDA3E),
          medDark: Color(0xFFF98900),
          wingLight: Color(0xFFFFD42A),
          wingDark: Color(0xFFFA8E00),
          bodyLeft: Color(0xFFFFFCF3),
          bodyRight: Color(0xFFFFEAC0),
          borderTint: Color(0xFFFFE5B0),
          shadowTint: Color(0xFFFA9D14),
          icon: Icons.content_cut_rounded,
        );
      case OverviewMetricStyle.completedOrders:
        return const _MetricPalette(
          medLight: Color(0xFF4BE95A),
          medDark: Color(0xFF0AA822),
          wingLight: Color(0xFF54EC5F),
          wingDark: Color(0xFF10AD28),
          bodyLeft: Color(0xFFF6FFF7),
          bodyRight: Color(0xFFD6FAD9),
          borderTint: Color(0xFFCEF6D3),
          shadowTint: Color(0xFF1BC238),
          icon: Icons.check_circle_outline_rounded,
        );
      case OverviewMetricStyle.pendingOrders:
        return const _MetricPalette(
          medLight: Color(0xFF4DBEFF),
          medDark: Color(0xFF0C6CEE),
          wingLight: Color(0xFF4BB8FF),
          wingDark: Color(0xFF0D6DEF),
          bodyLeft: Color(0xFFF6FBFF),
          bodyRight: Color(0xFFD3EBFF),
          borderTint: Color(0xFFCDE6FE),
          shadowTint: Color(0xFF2188F6),
          icon: Icons.access_time_rounded,
        );
      case OverviewMetricStyle.todayOrders:
        return const _MetricPalette(
          medLight: Color(0xFFC24EFF),
          medDark: Color(0xFF7217E5),
          wingLight: Color(0xFFC854FF),
          wingDark: Color(0xFF7519E6),
          bodyLeft: Color(0xFFFCF7FF),
          bodyRight: Color(0xFFECD8FD),
          borderTint: Color(0xFFE7CEFC),
          shadowTint: Color(0xFF912CF5),
          icon: Icons.calendar_today_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final medSize = (h * 0.84).clamp(44.0, 62.0);
        final barLeft = medSize * 0.44;
        final textLeft = medSize + 6.0;
        final wingReserved = (w * 0.24).clamp(36.0, 64.0);
        final countFont = (h * 0.28).clamp(18.0, 25.0);
        final labelFont = (h * 0.145).clamp(9.8, 12.2);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(32),
            child: SizedBox(
              width: w,
              height: h,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Custom painted ribbon card body + signature right accent + soft glow
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _OverviewRibbonPainter(
                        style: style,
                        palette: p,
                        barLeft: barLeft,
                        wingReserved: wingReserved,
                      ),
                    ),
                  ),

                  // Count & Label positioned cleanly in the center band
                  Positioned(
                    left: textLeft,
                    right: wingReserved + 4,
                    top: h * 0.10,
                    bottom: h * 0.10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: countFont,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF100F1E),
                            height: 1.0,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: labelFont,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF211C33),
                              height: 1.15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Right-side white accent symbol (trend / chevrons / bars / dots)
                  Positioned(
                    right: 4,
                    top: h * 0.14,
                    bottom: h * 0.14,
                    width: wingReserved - 4,
                    child: _buildRightAccentSymbol(wingReserved),
                  ),

                  // Left circular frosted-ring glowing medallion
                  Positioned(
                    left: 2,
                    top: (h - medSize) / 2,
                    child: _GlossyMedallion(
                      size: medSize,
                      palette: p,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRightAccentSymbol(double wingWidth) {
    final iconSize = (wingWidth * 0.42).clamp(14.0, 22.0);
    switch (style) {
      case OverviewMetricStyle.totalCustomers:
        return Align(
          alignment: const Alignment(0.15, 0.35),
          child: Icon(
            Icons.trending_up_rounded,
            size: iconSize + 1,
            color: Colors.white,
          ),
        );
      case OverviewMetricStyle.newCustomers:
        return Align(
          alignment: const Alignment(0.28, 0.28),
          child: Icon(
            Icons.double_arrow_rounded,
            size: iconSize,
            color: Colors.white,
          ),
        );
      case OverviewMetricStyle.activeOrders:
        return Align(
          alignment: const Alignment(0.45, 0.0),
          child: Icon(
            Icons.double_arrow_rounded,
            size: iconSize,
            color: Colors.white,
          ),
        );
      case OverviewMetricStyle.completedOrders:
        return Align(
          alignment: const Alignment(0.25, 0.18),
          child: SizedBox(
            width: iconSize,
            height: iconSize,
            child: CustomPaint(painter: _MiniBarsPainter()),
          ),
        );
      case OverviewMetricStyle.pendingOrders:
        return const SizedBox.shrink();
      case OverviewMetricStyle.todayOrders:
        return Align(
          alignment: const Alignment(0.15, 0.12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                Container(
                  width: (iconSize * 0.24).clamp(3.2, 5.2),
                  height: (iconSize * 0.24).clamp(3.2, 5.2),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                if (i < 2) const SizedBox(width: 2.5),
              ],
            ],
          ),
        );
    }
  }
}

class _GlossyMedallion extends StatelessWidget {
  final double size;
  final _MetricPalette palette;

  const _GlossyMedallion({
    required this.size,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final ringPad = (size * 0.085).clamp(3.0, 5.0);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.96),
            palette.borderTint.withValues(alpha: 0.92),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: palette.shadowTint.withValues(alpha: 0.34),
            blurRadius: 11,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.85),
            blurRadius: 4,
            offset: const Offset(-1, -1),
          ),
        ],
      ),
      padding: EdgeInsets.all(ringPad),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              palette.medLight,
              palette.medDark,
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft top-left specular crescent inside medallion
            Positioned(
              top: 2,
              left: 4,
              right: 4,
              height: size * 0.32,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.34),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Icon(
              palette.icon,
              size: size * 0.44,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniBarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final barW = size.width * 0.22;
    final gap = size.width * 0.12;
    final heights = [0.42, 0.68, 0.95];
    for (var i = 0; i < 3; i++) {
      final h = size.height * heights[i];
      final x = i * (barW + gap) + size.width * 0.06;
      final y = size.height - h;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barW, h),
          Radius.circular(barW * 0.4),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OverviewRibbonPainter extends CustomPainter {
  final OverviewMetricStyle style;
  final _MetricPalette palette;
  final double barLeft;
  final double wingReserved;

  const _OverviewRibbonPainter({
    required this.style,
    required this.palette,
    required this.barLeft,
    required this.wingReserved,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final barTop = h * 0.09;
    final barBot = h * 0.91;
    final barH = barBot - barTop;
    final midY = (barTop + barBot) / 2;

    switch (style) {
      case OverviewMetricStyle.totalCustomers:
        _paintTotalCustomers(canvas, w, h, barTop, barBot, barH);
      case OverviewMetricStyle.newCustomers:
        _paintNewCustomers(canvas, w, h, barTop, barBot, barH, midY);
      case OverviewMetricStyle.activeOrders:
        _paintActiveOrders(canvas, w, h, barTop, barBot, barH, midY);
      case OverviewMetricStyle.completedOrders:
        _paintCompletedOrders(canvas, w, h, barTop, barBot, barH);
      case OverviewMetricStyle.pendingOrders:
        _paintPendingOrders(canvas, w, h, barTop, barBot, barH);
      case OverviewMetricStyle.todayOrders:
        _paintTodayOrders(canvas, w, h, barTop, barBot, barH, midY);
    }
  }

  void _drawBarGlowAndFill(Canvas canvas, Path bodyPath, Rect bounds) {
    final shadowPaint = Paint()
      ..color = palette.shadowTint.withValues(alpha: 0.19)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.save();
    canvas.translate(0, 3.5);
    canvas.drawPath(bodyPath, shadowPaint);
    canvas.restore();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [palette.bodyLeft, palette.bodyRight],
      ).createShader(bounds);
    canvas.drawPath(bodyPath, fillPaint);

    final rimPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(bodyPath, rimPaint);
  }

  void _paintTotalCustomers(
    Canvas canvas,
    double w,
    double h,
    double barTop,
    double barBot,
    double barH,
  ) {
    final bodyRect = RRect.fromRectAndCorners(
      Rect.fromLTRB(barLeft, barTop, w - 2, barBot),
      topLeft: Radius.circular(barH * 0.45),
      bottomLeft: Radius.circular(barH * 0.45),
      topRight: Radius.circular(barH * 0.34),
      bottomRight: Radius.circular(barH * 0.46),
    );
    final bodyPath = Path()..addRRect(bodyRect);
    _drawBarGlowAndFill(canvas, bodyPath, bodyRect.outerRect);

    // Sweeping glossy purple fin along bottom-right edge
    final fin = Path()
      ..moveTo(w * 0.42, barBot)
      ..cubicTo(
        w * 0.62,
        barBot + 1,
        w * 0.72,
        barTop + barH * 0.42,
        w - 2.5,
        barTop + barH * 0.08,
      )
      ..quadraticBezierTo(
        w - 0.5,
        barBot - barH * 0.08,
        w - barH * 0.42,
        barBot + 2,
      )
      ..quadraticBezierTo(w * 0.65, barBot + 5, w * 0.42, barBot)
      ..close();

    final finShadow = Paint()
      ..color = palette.wingDark.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.save();
    canvas.translate(0, 2);
    canvas.drawPath(fin, finShadow);
    canvas.restore();

    final finPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [palette.wingLight, palette.wingDark],
      ).createShader(Rect.fromLTWH(w * 0.42, barTop, w * 0.58, barH));
    canvas.drawPath(fin, finPaint);
  }

  void _paintNewCustomers(
    Canvas canvas,
    double w,
    double h,
    double barTop,
    double barBot,
    double barH,
    double midY,
  ) {
    // Under-flap ribbon extending smoothly from left under medallion & pointing right on the right edge
    final underFlap = Path()
      ..moveTo(barLeft * 0.45, barTop + barH * 0.46)
      ..lineTo(w - 14, barTop + barH * 0.22)
      ..quadraticBezierTo(w - 6, barTop + barH * 0.22, w - 2, midY + 4)
      ..lineTo(w - 12, barBot + 3)
      ..lineTo(barLeft * 0.65, barBot + 3)
      ..quadraticBezierTo(barLeft * 0.30, barBot + 3, barLeft * 0.45, barTop + barH * 0.46)
      ..close();

    final flapShadow = Paint()
      ..color = palette.shadowTint.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(underFlap, flapShadow);
    canvas.restore();

    final flapPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          palette.wingLight.withValues(alpha: 0.72),
          palette.wingDark,
        ],
      ).createShader(Rect.fromLTWH(0, barTop, w, barH + 4));
    canvas.drawPath(underFlap, flapPaint);

    // Main top blush-pink ribbon leaving pointed pink wing exposed on bottom-right
    final mainTop = Path()
      ..moveTo(barLeft, barTop + 14)
      ..quadraticBezierTo(barLeft, barTop, barLeft + 16, barTop)
      ..lineTo(w - 16, barTop)
      ..quadraticBezierTo(w - 4, barTop, w - 6, barTop + barH * 0.28)
      ..lineTo(w - wingReserved * 0.85, barBot - barH * 0.22)
      ..quadraticBezierTo(w - wingReserved * 1.1, barBot - 2, barLeft + 16, barBot - 2)
      ..quadraticBezierTo(barLeft, barBot - 2, barLeft, barBot - 16)
      ..close();
    _drawBarGlowAndFill(canvas, mainTop, Rect.fromLTRB(barLeft, barTop, w, barBot));
  }

  void _paintActiveOrders(
    Canvas canvas,
    double w,
    double h,
    double barTop,
    double barBot,
    double barH,
    double midY,
  ) {
    // Back layered golden-amber chevron wing extending to pointed right tip
    final wingStart = w - wingReserved * 1.15;
    final wingPath = Path()
      ..moveTo(wingStart, barTop + 3)
      ..lineTo(w - 15, barTop + 3)
      ..quadraticBezierTo(w - 9, barTop + 3, w - 3, midY - 2)
      ..quadraticBezierTo(w - 1, midY, w - 3, midY + 2)
      ..lineTo(w - 9, barBot - 3)
      ..quadraticBezierTo(w - 13, barBot - 3, wingStart, barBot - 3)
      ..close();

    final wingShadow = Paint()
      ..color = palette.shadowTint.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(wingPath, wingShadow);
    canvas.restore();

    final wingPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.wingLight, palette.wingDark],
      ).createShader(Rect.fromLTRB(wingStart, barTop, w, barBot));
    canvas.drawPath(wingPath, wingPaint);

    // Foreground creamy-amber arrow body pointing into the wing
    final tipX = w - wingReserved * 0.56;
    final bodyPath = Path()
      ..moveTo(barLeft, barTop)
      ..lineTo(tipX - 14, barTop)
      ..quadraticBezierTo(tipX - 8, barTop, tipX - 3, midY - 3)
      ..quadraticBezierTo(tipX, midY, tipX - 3, midY + 3)
      ..lineTo(tipX - 10, barBot)
      ..lineTo(barLeft, barBot)
      ..close();
    _drawBarGlowAndFill(canvas, bodyPath, Rect.fromLTRB(barLeft, barTop, tipX, barBot));
  }

  void _paintCompletedOrders(
    Canvas canvas,
    double w,
    double h,
    double barTop,
    double barBot,
    double barH,
  ) {
    final bodyRect = RRect.fromRectAndCorners(
      Rect.fromLTRB(barLeft, barTop, w - 4, barBot),
      topLeft: Radius.circular(barH * 0.45),
      bottomLeft: Radius.circular(barH * 0.45),
      topRight: Radius.circular(barH * 0.34),
      bottomRight: Radius.circular(barH * 0.45),
    );
    final bodyPath = Path()..addRRect(bodyRect);
    _drawBarGlowAndFill(canvas, bodyPath, bodyRect.outerRect);

    // Sweeping emerald-green leaf fin curving up the right edge clear of label
    final fin = Path()
      ..moveTo(w * 0.62, barBot)
      ..cubicTo(
        w * 0.75,
        barBot,
        w * 0.78,
        barTop + barH * 0.25,
        w - 5,
        barTop - 1,
      )
      ..quadraticBezierTo(w - 1, barTop + barH * 0.30, w - 3, barBot - barH * 0.14)
      ..quadraticBezierTo(w - 10, barBot + 2, w * 0.62, barBot)
      ..close();

    final finShadow = Paint()
      ..color = palette.wingDark.withValues(alpha: 0.24)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.save();
    canvas.translate(0, 2);
    canvas.drawPath(fin, finShadow);
    canvas.restore();

    final finPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [palette.wingLight, palette.wingDark],
      ).createShader(Rect.fromLTWH(w * 0.62, barTop, w * 0.38, barH));
    canvas.drawPath(fin, finPaint);
  }

  void _paintPendingOrders(
    Canvas canvas,
    double w,
    double h,
    double barTop,
    double barBot,
    double barH,
  ) {
    // Sky-blue aerodynamic flow card body tapering on the right edge
    final mainPath = Path()
      ..moveTo(barLeft, barTop)
      ..lineTo(w - wingReserved * 0.80, barTop)
      ..cubicTo(
        w - wingReserved * 0.25,
        barTop,
        w - wingReserved * 0.45,
        barBot - barH * 0.12,
        w - wingReserved * 0.80,
        barBot,
      )
      ..lineTo(barLeft, barBot)
      ..close();
    _drawBarGlowAndFill(
      canvas,
      mainPath,
      Rect.fromLTRB(barLeft, barTop, w - wingReserved * 0.3, barBot),
    );

    // 3 sleek blue speed-trail waves/streaks on the right
    final streakShader = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [palette.wingLight, palette.wingDark],
    ).createShader(Rect.fromLTWH(w - wingReserved * 1.1, barTop, wingReserved, barH));
    final streakPaint = Paint()..shader = streakShader;

    // Top streak pill
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          w - wingReserved * 0.85,
          barTop + barH * 0.16,
          wingReserved * 0.78,
          barH * 0.14,
        ),
        Radius.circular(barH * 0.07),
      ),
      streakPaint,
    );

    // Middle sweeping bottom-right streak wave connecting smoothly to base
    final waveStreak = Path()
      ..moveTo(w * 0.52, barBot)
      ..cubicTo(
        w * 0.70,
        barBot,
        w - wingReserved * 0.90,
        barTop + barH * 0.42,
        w - wingReserved * 0.35,
        barTop + barH * 0.44,
      )
      ..lineTo(w - 2, barTop + barH * 0.44)
      ..arcToPoint(
        Offset(w - 2, barTop + barH * 0.60),
        radius: Radius.circular(barH * 0.08),
      )
      ..lineTo(w - wingReserved * 0.62, barTop + barH * 0.60)
      ..cubicTo(
        w - wingReserved * 0.95,
        barTop + barH * 0.65,
        w - wingReserved * 0.65,
        barBot,
        w - wingReserved * 0.95,
        barBot,
      )
      ..close();
    canvas.drawPath(waveStreak, streakPaint);

    // Bottom short accent pill
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          w - wingReserved * 0.62,
          barBot - barH * 0.22,
          wingReserved * 0.48,
          barH * 0.13,
        ),
        Radius.circular(barH * 0.065),
      ),
      streakPaint,
    );
  }

  void _paintTodayOrders(
    Canvas canvas,
    double w,
    double h,
    double barTop,
    double barBot,
    double barH,
    double midY,
  ) {
    final bodyRect = RRect.fromRectAndCorners(
      Rect.fromLTRB(barLeft, barTop, w - 6, barBot),
      topLeft: Radius.circular(barH * 0.45),
      bottomLeft: Radius.circular(barH * 0.45),
      topRight: Radius.circular(barH * 0.38),
      bottomRight: Radius.circular(barH * 0.38),
    );
    final bodyPath = Path()..addRRect(bodyRect);
    _drawBarGlowAndFill(canvas, bodyPath, bodyRect.outerRect);

    // Organic purple bulbous wave crest on the right containing the 3 dots
    final lobeStart = w - wingReserved * 1.45;
    final lobe = Path()
      ..moveTo(lobeStart, barBot)
      ..cubicTo(
        lobeStart + wingReserved * 0.42,
        barBot + 1,
        w - wingReserved * 0.92,
        barTop + barH * 0.22,
        w - wingReserved * 0.25,
        barTop + barH * 0.22,
      )
      ..cubicTo(
        w + 2,
        barTop + barH * 0.24,
        w + 2,
        barBot - barH * 0.14,
        w - wingReserved * 0.28,
        barBot - barH * 0.14,
      )
      ..cubicTo(
        w - wingReserved * 0.65,
        barBot - barH * 0.10,
        lobeStart + wingReserved * 0.35,
        barBot + 5,
        lobeStart,
        barBot,
      )
      ..close();

    final lobeShadow = Paint()
      ..color = palette.wingDark.withValues(alpha: 0.24)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.save();
    canvas.translate(0, 2);
    canvas.drawPath(lobe, lobeShadow);
    canvas.restore();

    final lobePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [palette.wingLight, palette.wingDark],
      ).createShader(Rect.fromLTRB(lobeStart, barTop, w, barBot));
    canvas.drawPath(lobe, lobePaint);
  }

  @override
  bool shouldRepaint(covariant _OverviewRibbonPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.barLeft != barLeft ||
      oldDelegate.wingReserved != wingReserved;
}

class _MetricPalette {
  final Color medLight;
  final Color medDark;
  final Color wingLight;
  final Color wingDark;
  final Color bodyLeft;
  final Color bodyRight;
  final Color borderTint;
  final Color shadowTint;
  final IconData icon;

  const _MetricPalette({
    required this.medLight,
    required this.medDark,
    required this.wingLight,
    required this.wingDark,
    required this.bodyLeft,
    required this.bodyRight,
    required this.borderTint,
    required this.shadowTint,
    required this.icon,
  });
}

