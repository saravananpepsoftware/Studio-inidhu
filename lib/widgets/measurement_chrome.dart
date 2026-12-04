import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'atelier_visuals.dart';

/// Shared page shell for all measurement screens matching the Studio Indhu
/// soft-lavender editorial layout with circular back button, summary banner,
/// and pill bottom actions.
class MeasurementScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? headerAction;
  final Widget body;
  final Widget? bottomBar;
  final double maxWidth;

  const MeasurementScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.headerAction,
    this.bottomBar,
    this.maxWidth = 780,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softLavender,
      body: Stack(
        children: [
          // Soft top-right lavender ambient wave behind header action
          Positioned(
            top: -54,
            right: -40,
            width: 220,
            height: 170,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      const Color(0x2EA66CFF),
                      const Color(0x14DFC8FF),
                      AppColors.softLavender.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: ResponsivePageBody(
              maxWidth: maxWidth,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: Row(
                      children: [
                        _CircularBackButton(
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.obsidianDark,
                                  letterSpacing: -0.35,
                                  height: 1.12,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.subtleText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (headerAction != null) ...[
                          const SizedBox(width: 8),
                          headerAction!,
                        ],
                      ],
                    ),
                  ),
                  Expanded(child: body),
                  ?bottomBar,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CircularBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFECE6F6)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0E141322),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            size: 19,
            color: AppColors.obsidianDark,
          ),
        ),
      ),
    );
  }
}

/// Top summary hero banner card with purple pill badge(s), optional spec columns,
/// and subtle boutique mannequin artwork on the right.
class MeasurementSummaryBanner extends StatelessWidget {
  final String badgeText;
  final IconData badgeIcon;
  final bool badgeActive;
  final VoidCallback? onBadgeTap;
  final String? secondaryBadgeText;
  final IconData? secondaryBadgeIcon;
  final bool secondaryBadgeActive;
  final VoidCallback? onSecondaryBadgeTap;
  final IconData? metric1Icon;
  final String? metric1Text;
  final IconData? metric2Icon;
  final String? metric2Text;

  const MeasurementSummaryBanner({
    super.key,
    required this.badgeText,
    this.badgeIcon = Icons.checkroom_rounded,
    this.badgeActive = true,
    this.onBadgeTap,
    this.secondaryBadgeText,
    this.secondaryBadgeIcon,
    this.secondaryBadgeActive = false,
    this.onSecondaryBadgeTap,
    this.metric1Icon,
    this.metric1Text,
    this.metric2Icon,
    this.metric2Text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFF6EFFD),
            Color(0xFFEBDDFC),
          ],
          stops: [0.0, 0.62, 1.0],
        ),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x145B17C2),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.5),
        child: Stack(
          children: [
            Positioned(
              right: 6,
              bottom: -2,
              top: 2,
              width: 84,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/customers_empty_illustration.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomRight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 15, 92, 15),
              child: Row(
                children: [
                  _BannerTabPill(
                    text: badgeText,
                    icon: badgeIcon,
                    active: badgeActive,
                    onTap: onBadgeTap,
                  ),
                  if (secondaryBadgeText != null) ...[
                    const SizedBox(width: 8),
                    _BannerTabPill(
                      text: secondaryBadgeText!,
                      icon: secondaryBadgeIcon ?? Icons.height_rounded,
                      active: secondaryBadgeActive,
                      onTap: onSecondaryBadgeTap,
                    ),
                  ],
                  if (metric1Icon != null && metric1Text != null) ...[
                    Container(
                      width: 1,
                      height: 36,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: const Color(0xFFE5DBF5),
                    ),
                    Expanded(
                      child: _BannerMetricColumn(
                        icon: metric1Icon!,
                        label: metric1Text!,
                      ),
                    ),
                  ],
                  if (metric2Icon != null && metric2Text != null) ...[
                    Container(
                      width: 1,
                      height: 36,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: const Color(0xFFE5DBF5),
                    ),
                    Expanded(
                      child: _BannerMetricColumn(
                        icon: metric2Icon!,
                        label: metric2Text!,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerTabPill extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool active;
  final VoidCallback? onTap;

  const _BannerTabPill({
    required this.text,
    required this.icon,
    required this.active,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: active
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.brightPurple,
                      AppColors.royalPurple,
                    ],
                  )
                : null,
            color: active ? null : Colors.white,
            border: active
                ? null
                : Border.all(color: const Color(0xFFE5DBF5)),
            boxShadow: [
              BoxShadow(
                color: active
                    ? const Color(0x307C2AE8)
                    : const Color(0x0A141322),
                blurRadius: active ? 10 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: active ? Colors.white : AppColors.royalPurple,
              ),
              const SizedBox(width: 5),
              Text(
                text,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : AppColors.obsidianDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerMetricColumn extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BannerMetricColumn({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.royalPurple),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.obsidianDark,
          ),
        ),
      ],
    );
  }
}

/// Section header with royal-purple vertical accent bar, icon, and bold title.
class MeasurementSectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? trailing;

  const MeasurementSectionHeader({
    super.key,
    required this.title,
    this.icon = Icons.straighten_rounded,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3.5,
          height: 18,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.brightPurple, AppColors.royalPurple],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, size: 18, color: AppColors.deepPurple),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.obsidianDark,
              letterSpacing: -0.2,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Rounded white card grouping measurement rows with subtle lavender dividers.
class MeasurementGroupCard extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  const MeasurementGroupCard({
    super.key,
    required this.children,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEEE7F8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D5B17C2),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF3EEFA),
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// White pill button used in measurement headers & bottom secondary actions.
class MeasurementOutlinePillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const MeasurementOutlinePillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFE7DFF5)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0B141322),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: AppColors.royalPurple),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.obsidianDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Royal-purple gradient pill CTA button used in measurement bottom bars.
class MeasurementPrimaryPillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const MeasurementPrimaryPillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AppColors.brightPurple,
                AppColors.royalPurple,
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x3D7C2AE8),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sticky bottom bar with subtle white card backdrop and SafeArea.
class MeasurementBottomBar extends StatelessWidget {
  final Widget child;

  const MeasurementBottomBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEE8F7))),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D141322),
            blurRadius: 14,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: child,
      ),
    );
  }
}
