import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Quick Actions displayed as a semi-circular frosted dome holding 4 rounded
/// pastel annular wedges (`Create New Order`, `Add Customer`, `Add Fabric`, `View Orders`)
/// around a raised royal-purple scissors hub at the bottom center.
class AtelierQuickActionsSection extends StatelessWidget {
  final VoidCallback onCreateOrder;
  final VoidCallback onAddCustomer;
  final VoidCallback onAddFabric;
  final VoidCallback onViewOrders;
  final bool fitAvailableHeight;

  const AtelierQuickActionsSection({
    super.key,
    required this.onCreateOrder,
    required this.onAddCustomer,
    required this.onAddFabric,
    required this.onViewOrders,
    this.fitAvailableHeight = false,
  });

  @override
  Widget build(BuildContext context) {
    final domeContent = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boundedHeight =
                fitAvailableHeight && constraints.hasBoundedHeight;
            final width = boundedHeight
                ? math.min(
                    constraints.maxWidth,
                    math.max(80.0, (constraints.maxHeight - 2.0) / 0.545),
                  )
                : constraints.maxWidth;
            final height = width * 0.545;
            final cx = width * 0.5;
            final cy = height - 11.0;
            final outerR = math.min(width * 0.475, cy - 11.0);
            final wedgeInR = outerR * 0.425;
            final wedgeOutR = outerR * 0.895;
            final arcR = outerR * 0.935;
            final hubR = outerR * 0.345;
            const gapAngle = 0.036;
            const sectorSpan = math.pi / 4.0;

            final wedges = [
              _WedgeConfig(
                label: 'Create\nNew Order',
                startAngle: -math.pi + 0.025,
                endAngle: -3 * sectorSpan - gapAngle,
                fillLight: const Color(0xFFFCF9FF),
                fillDark: const Color(0xFFF0E4FE),
                arcStart: const Color(0xFFB374FF),
                arcEnd: AppColors.royalPurple,
                accentColor: AppColors.royalPurple,
                type: _WedgeVisualType.createOrder,
                onTap: onCreateOrder,
                yNudge: -4,
              ),
              _WedgeConfig(
                label: 'Add\nCustomer',
                startAngle: -3 * sectorSpan + gapAngle,
                endAngle: -2 * sectorSpan - gapAngle,
                fillLight: const Color(0xFFFFFDF7),
                fillDark: const Color(0xFFFFF1D4),
                arcStart: const Color(0xFFFFD84A),
                arcEnd: const Color(0xFFF5A912),
                accentColor: const Color(0xFFE6960B),
                type: _WedgeVisualType.addCustomer,
                onTap: onAddCustomer,
                yNudge: 2,
              ),
              _WedgeConfig(
                label: 'Add\nFabric',
                startAngle: -2 * sectorSpan + gapAngle,
                endAngle: -sectorSpan - gapAngle,
                fillLight: const Color(0xFFF7FBFF),
                fillDark: const Color(0xFFE1F2FE),
                arcStart: const Color(0xFF68C8FF),
                arcEnd: const Color(0xFF2896F2),
                accentColor: const Color(0xFF2086E8),
                type: _WedgeVisualType.addFabric,
                onTap: onAddFabric,
                yNudge: 2,
              ),
              _WedgeConfig(
                label: 'View\nOrders',
                startAngle: -sectorSpan + gapAngle,
                endAngle: -0.025,
                fillLight: const Color(0xFFFFF8FA),
                fillDark: const Color(0xFFFFE2EE),
                arcStart: const Color(0xFFFF7EB3),
                arcEnd: const Color(0xFFEC2E7C),
                accentColor: const Color(0xFFEC2E7C),
                type: _WedgeVisualType.viewOrders,
                onTap: onViewOrders,
                yNudge: -4,
              ),
            ];

            return SizedBox(
              width: width,
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Outer translucent frosted dome shell + subtle outer shadow
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _FrostedDomeShellPainter(
                        center: Offset(cx, cy),
                        outerRadius: outerR,
                        arcRadius: arcR,
                        wedges: wedges,
                      ),
                    ),
                  ),

                  // 4 interactive rounded annular pie wedges clipped exactly to their curves
                  for (final w in wedges)
                    _FanWedgeButton(
                      width: width,
                      height: height,
                      center: Offset(cx, cy),
                      rIn: wedgeInR,
                      rOut: wedgeOutR,
                      config: w,
                    ),

                  // Bottom-center raised royal-purple tailor scissors hub
                  Positioned(
                    left: cx - hubR,
                    top: cy - hubR,
                    width: hubR * 2,
                    height: hubR + 4,
                    child: _CenterScissorsHub(
                      radius: hubR,
                      onTap: onCreateOrder,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: fitAvailableHeight ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 4,
              height: 17,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.brightPurple,
                    AppColors.royalPurple,
                  ],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
                color: AppColors.obsidianDark,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text(
            'Start an atelier workflow in one tap.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.subtleText,
            ),
          ),
        ),
        SizedBox(height: fitAvailableHeight ? 4 : 10),
        if (fitAvailableHeight) Expanded(child: domeContent) else domeContent,
      ],
    );
  }
}

enum _WedgeVisualType {
  createOrder,
  addCustomer,
  addFabric,
  viewOrders,
}

class _WedgeConfig {
  final String label;
  final double startAngle;
  final double endAngle;
  final Color fillLight;
  final Color fillDark;
  final Color arcStart;
  final Color arcEnd;
  final Color accentColor;
  final _WedgeVisualType type;
  final VoidCallback onTap;
  final double yNudge;

  const _WedgeConfig({
    required this.label,
    required this.startAngle,
    required this.endAngle,
    required this.fillLight,
    required this.fillDark,
    required this.arcStart,
    required this.arcEnd,
    required this.accentColor,
    required this.type,
    required this.onTap,
    this.yNudge = 0,
  });
}

/// Builds a smooth rounded-corner annular pie wedge path cleanly centered at [center].
Path _buildRoundedAnnularWedgePath({
  required Offset center,
  required double rIn,
  required double rOut,
  required double startAngle,
  required double endAngle,
  double cornerRadius = 10.0,
}) {
  final rc = cornerRadius.clamp(2.0, (rOut - rIn) * 0.32);
  final dIn = rc / rIn;
  final dOut = rc / rOut;

  Offset polar(double r, double a) =>
      Offset(center.dx + r * math.cos(a), center.dy + r * math.sin(a));

  final aInStart = startAngle + dIn;
  final aInEnd = endAngle - dIn;
  final aOutStart = startAngle + dOut;
  final aOutEnd = endAngle - dOut;

  final pInnerStartVertex = polar(rIn, startAngle);
  final pInnerStartEdge = polar(rIn + rc, startAngle);
  final pOuterStartEdge = polar(rOut - rc, startAngle);
  final pOuterStartVertex = polar(rOut, startAngle);
  final pOuterStartArc = polar(rOut, aOutStart);

  final pOuterEndVertex = polar(rOut, endAngle);
  final pOuterEndEdge = polar(rOut - rc, endAngle);
  final pInnerEndEdge = polar(rIn + rc, endAngle);
  final pInnerEndVertex = polar(rIn, endAngle);
  final pInnerEndArc = polar(rIn, aInEnd);

  final path = Path()
    ..moveTo(pInnerStartEdge.dx, pInnerStartEdge.dy)
    ..lineTo(pOuterStartEdge.dx, pOuterStartEdge.dy)
    ..quadraticBezierTo(
      pOuterStartVertex.dx,
      pOuterStartVertex.dy,
      pOuterStartArc.dx,
      pOuterStartArc.dy,
    )
    ..arcTo(
      Rect.fromCircle(center: center, radius: rOut),
      aOutStart,
      aOutEnd - aOutStart,
      false,
    )
    ..quadraticBezierTo(
      pOuterEndVertex.dx,
      pOuterEndVertex.dy,
      pOuterEndEdge.dx,
      pOuterEndEdge.dy,
    )
    ..lineTo(pInnerEndEdge.dx, pInnerEndEdge.dy)
    ..quadraticBezierTo(
      pInnerEndVertex.dx,
      pInnerEndVertex.dy,
      pInnerEndArc.dx,
      pInnerEndArc.dy,
    )
    ..arcTo(
      Rect.fromCircle(center: center, radius: rIn),
      aInEnd,
      aInStart - aInEnd,
      false,
    )
    ..quadraticBezierTo(
      pInnerStartVertex.dx,
      pInnerStartVertex.dy,
      pInnerStartEdge.dx,
      pInnerStartEdge.dy,
    )
    ..close();

  return path;
}

class _FrostedDomeShellPainter extends CustomPainter {
  final Offset center;
  final double outerRadius;
  final double arcRadius;
  final List<_WedgeConfig> wedges;

  const _FrostedDomeShellPainter({
    required this.center,
    required this.outerRadius,
    required this.arcRadius,
    required this.wedges,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final domeR = outerRadius + 10.0;
    final bottomCorner = 16.0;
    final leftX = center.dx - domeR;
    final rightX = center.dx + domeR;
    final baseY = center.dy + 6.0;

    final domePath = Path()
      ..moveTo(leftX + bottomCorner, baseY)
      ..quadraticBezierTo(leftX, baseY, leftX, baseY - bottomCorner)
      ..arcTo(
        Rect.fromCircle(center: center, radius: domeR),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(rightX, baseY - bottomCorner)
      ..quadraticBezierTo(rightX, baseY, rightX - bottomCorner, baseY)
      ..close();

    // Soft lavender ambient drop shadow beneath the dome platform
    final shadowPaint = Paint()
      ..color = const Color(0x1C5B17C2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.save();
    canvas.translate(0, 5);
    canvas.drawPath(domePath, shadowPaint);
    canvas.restore();

    // Frosted translucent white shell fill
    final domeBounds = Rect.fromLTRB(leftX, center.dy - domeR, rightX, baseY);
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.96),
          const Color(0xFFF6F2FD).withValues(alpha: 0.96),
        ],
      ).createShader(domeBounds);
    canvas.drawPath(domePath, fillPaint);

    // Subtle white rim outline
    canvas.drawPath(
      domePath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Colored outer accent arcs hugging each wedge rim
    final arcRect = Rect.fromCircle(center: center, radius: arcRadius);
    for (final w in wedges) {
      const trim = 0.045;
      final start = w.startAngle + trim;
      final sweep = (w.endAngle - trim) - start;
      final arcPaint = Paint()
        ..shader = LinearGradient(
          colors: [w.arcStart, w.arcEnd],
        ).createShader(arcRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(arcRect, start, sweep, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FrostedDomeShellPainter oldDelegate) =>
      oldDelegate.center != center || oldDelegate.outerRadius != outerRadius;
}

class _AnnularWedgeClipper extends CustomClipper<Path> {
  final Offset center;
  final double rIn;
  final double rOut;
  final double startAngle;
  final double endAngle;

  const _AnnularWedgeClipper({
    required this.center,
    required this.rIn,
    required this.rOut,
    required this.startAngle,
    required this.endAngle,
  });

  @override
  Path getClip(Size size) {
    return _buildRoundedAnnularWedgePath(
      center: center,
      rIn: rIn,
      rOut: rOut,
      startAngle: startAngle,
      endAngle: endAngle,
      cornerRadius: 10.0,
    );
  }

  @override
  bool shouldReclip(covariant _AnnularWedgeClipper oldClipper) =>
      oldClipper.center != center ||
      oldClipper.rIn != rIn ||
      oldClipper.rOut != rOut ||
      oldClipper.startAngle != startAngle ||
      oldClipper.endAngle != endAngle;
}

class _WedgeSurfacePainter extends CustomPainter {
  final Offset center;
  final double rIn;
  final double rOut;
  final _WedgeConfig config;

  const _WedgeSurfacePainter({
    required this.center,
    required this.rIn,
    required this.rOut,
    required this.config,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildRoundedAnnularWedgePath(
      center: center,
      rIn: rIn,
      rOut: rOut,
      startAngle: config.startAngle,
      endAngle: config.endAngle,
      cornerRadius: 10.0,
    );

    final bounds = path.getBounds();
    final fillPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [config.fillLight, config.fillDark],
      ).createShader(bounds);
    canvas.drawPath(path, fillPaint);

    // Subtle crisp inner highlight border
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _WedgeSurfacePainter oldDelegate) =>
      oldDelegate.center != center ||
      oldDelegate.rIn != rIn ||
      oldDelegate.rOut != rOut ||
      oldDelegate.config != config;
}

class _FanWedgeButton extends StatelessWidget {
  final double width;
  final double height;
  final Offset center;
  final double rIn;
  final double rOut;
  final _WedgeConfig config;

  const _FanWedgeButton({
    required this.width,
    required this.height,
    required this.center,
    required this.rIn,
    required this.rOut,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final midAngle = (config.startAngle + config.endAngle) / 2.0;
    final rMid = rIn + (rOut - rIn) * 0.50;
    final cx = center.dx + rMid * math.cos(midAngle);
    final cy = center.dy + rMid * math.sin(midAngle) + config.yNudge;

    final boxW = (rOut - rIn) * 0.95;
    final boxH = (rOut - rIn) * 0.78;

    return Positioned.fill(
      child: ClipPath(
        clipper: _AnnularWedgeClipper(
          center: center,
          rIn: rIn,
          rOut: rOut,
          startAngle: config.startAngle,
          endAngle: config.endAngle,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: config.onTap,
            splashColor: config.accentColor.withValues(alpha: 0.16),
            highlightColor: config.accentColor.withValues(alpha: 0.08),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _WedgeSurfacePainter(
                      center: center,
                      rIn: rIn,
                      rOut: rOut,
                      config: config,
                    ),
                  ),
                ),
                Positioned(
                  left: cx - boxW / 2,
                  top: cy - boxH / 2,
                  width: boxW,
                  height: boxH,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildWedgeIcon(config),
                        const SizedBox(height: 4),
                        Text(
                          config.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.obsidianDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWedgeIcon(_WedgeConfig cfg) {
    switch (cfg.type) {
      case _WedgeVisualType.createOrder:
        return Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.brightPurple, AppColors.royalPurple],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.royalPurple.withValues(alpha: 0.28),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.add_rounded,
            size: 18,
            color: Colors.white,
          ),
        );
      case _WedgeVisualType.addCustomer:
        return Icon(
          Icons.groups_outlined,
          size: 23,
          color: cfg.accentColor,
        );
      case _WedgeVisualType.addFabric:
        return Icon(
          Icons.layers_rounded,
          size: 22,
          color: cfg.accentColor,
        );
      case _WedgeVisualType.viewOrders:
        return Icon(
          Icons.receipt_long_outlined,
          size: 21,
          color: cfg.accentColor,
        );
    }
  }
}

class _CenterScissorsHub extends StatelessWidget {
  final double radius;
  final VoidCallback onTap;

  const _CenterScissorsHub({
    required this.radius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _SemiCircleHubClipper(radius: radius),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.brightPurple,
                  AppColors.royalPurple,
                  AppColors.deepPurple,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.royalPurple.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Subtle top specular rim curve
                Positioned.fill(
                  child: CustomPaint(
                    painter: _HubRimPainter(radius: radius),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: radius * 0.22),
                  child: Transform.rotate(
                    angle: -math.pi / 4,
                    child: Icon(
                      Icons.content_cut_rounded,
                      size: (radius * 0.56).clamp(18.0, 26.0),
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SemiCircleHubClipper extends CustomClipper<Path> {
  final double radius;
  const _SemiCircleHubClipper({required this.radius});

  @override
  Path getClip(Size size) {
    final c = Offset(size.width / 2, radius);
    return Path()
      ..moveTo(c.dx - radius, c.dy)
      ..arcTo(
        Rect.fromCircle(center: c, radius: radius),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(c.dx + radius, c.dy + 2)
      ..lineTo(c.dx - radius, c.dy + 2)
      ..close();
  }

  @override
  bool shouldReclip(covariant _SemiCircleHubClipper oldClipper) =>
      oldClipper.radius != radius;
}

class _HubRimPainter extends CustomPainter {
  final double radius;
  const _HubRimPainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, radius);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: radius - 1),
      math.pi + 0.12,
      math.pi - 0.24,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _HubRimPainter oldDelegate) =>
      oldDelegate.radius != radius;
}
