import 'package:flutter/material.dart';
import '../models/fabric_model.dart';
import '../models/order_model.dart';
import '../utils/constants.dart';

/// Refined pill badge communicating status without loud visual clutter.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color? borderColor;
  final IconData? icon;
  final bool showDot;

  const StatusBadge({
    super.key,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    this.borderColor,
    this.icon,
    this.showDot = false,
  });

  factory StatusBadge.orderStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.draft:
        return const StatusBadge(
          label: 'Draft',
          foregroundColor: AppColors.mutedCharcoal,
          backgroundColor: AppColors.statusNeutralBg,
        );
      case OrderStatus.confirmed:
        return const StatusBadge(
          label: 'Confirmed',
          foregroundColor: AppColors.statusConfirmed,
          backgroundColor: AppColors.statusConfirmedBg,
        );
      case OrderStatus.inProgress:
        return const StatusBadge(
          label: 'In Progress',
          foregroundColor: AppColors.statusProgress,
          backgroundColor: AppColors.statusProgressBg,
        );
      case OrderStatus.ready:
        return const StatusBadge(
          label: 'Ready',
          foregroundColor: AppColors.statusReady,
          backgroundColor: AppColors.statusReadyBg,
        );
      case OrderStatus.delivered:
        return const StatusBadge(
          label: 'Delivered',
          foregroundColor: AppColors.charcoalBlack,
          backgroundColor: AppColors.softIvory,
          borderColor: AppColors.warmGreige,
        );
      case OrderStatus.cancelled:
        return const StatusBadge(
          label: 'Cancelled',
          foregroundColor: AppColors.errorRed,
          backgroundColor: AppColors.errorRedBg,
        );
    }
  }

  factory StatusBadge.paymentStatus(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return const StatusBadge(
          label: 'Paid',
          foregroundColor: AppColors.statusConfirmed,
          backgroundColor: AppColors.statusConfirmedBg,
          icon: Icons.check_circle_outline_rounded,
        );
      case PaymentStatus.partiallyPaid:
        return const StatusBadge(
          label: 'Partially Paid',
          foregroundColor: AppColors.statusProgress,
          backgroundColor: AppColors.statusProgressBg,
          icon: Icons.timelapse_rounded,
        );
      case PaymentStatus.unpaid:
        return const StatusBadge(
          label: 'Unpaid',
          foregroundColor: AppColors.errorRed,
          backgroundColor: AppColors.errorRedBg,
          icon: Icons.error_outline_rounded,
        );
    }
  }

  factory StatusBadge.swatchStatus(SwatchStatus status) {
    switch (status) {
      case SwatchStatus.givenToCustomer:
        return const StatusBadge(
          label: 'Swatch Given',
          foregroundColor: AppColors.statusProgress,
          backgroundColor: AppColors.statusProgressBg,
        );
      case SwatchStatus.returned:
        return const StatusBadge(
          label: 'Swatch Returned',
          foregroundColor: AppColors.mutedCharcoal,
          backgroundColor: AppColors.statusNeutralBg,
        );
      case SwatchStatus.selected:
        return const StatusBadge(
          label: 'Swatch Selected',
          foregroundColor: AppColors.statusConfirmed,
          backgroundColor: AppColors.statusConfirmedBg,
        );
    }
  }

  factory StatusBadge.neutral(String label, {IconData? icon}) {
    return StatusBadge(
      label: label,
      foregroundColor: AppColors.charcoalBlack,
      backgroundColor: AppColors.softIvory,
      borderColor: AppColors.warmGreige,
      icon: icon,
    );
  }

  factory StatusBadge.highlight(String label, {IconData? icon}) {
    return StatusBadge(
      label: label,
      foregroundColor: AppColors.royalPurple,
      backgroundColor: AppColors.crimsonSoft,
      icon: icon,
    );
  }

  /// Soft mint pill with a leading emerald indicator dot, used on Recent Customers rows.
  factory StatusBadge.activeDot(String label) {
    return StatusBadge(
      label: label,
      foregroundColor: AppColors.statusConfirmed,
      backgroundColor: AppColors.statusConfirmedBg,
      showDot: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.pillRadius),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: foregroundColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: foregroundColor,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

