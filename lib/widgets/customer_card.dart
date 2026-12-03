import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import 'atelier_visuals.dart';
import 'status_badge.dart';

/// Displays customer details with View and Edit actions.
class CustomerCard extends StatelessWidget {
  final CustomerModel customer;
  final VoidCallback onView;
  final VoidCallback onEdit;

  const CustomerCard({
    super.key,
    required this.customer,
    required this.onView,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final initials = customer.name
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    return AtelierCard(
      onTap: onView,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.softIvory,
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoalBlack,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        StatusBadge.neutral(customer.customerId),
                        if (customer.whatsappVerified)
                          const StatusBadge(
                            label: 'WhatsApp',
                            foregroundColor: AppColors.statusConfirmed,
                            backgroundColor: AppColors.statusConfirmedBg,
                            icon: Icons.verified_outlined,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      customer.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoalBlack,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: customer.isActive ? 'Active' : 'Inactive',
                foregroundColor: customer.isActive
                    ? AppColors.statusConfirmed
                    : AppColors.mutedCharcoal,
                backgroundColor: customer.isActive
                    ? AppColors.statusConfirmedBg
                    : AppColors.statusNeutralBg,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          _InfoLine(
            icon: Icons.phone_outlined,
            label: 'Primary',
            value: customer.primaryContact,
          ),
          if (customer.secondaryContact.isNotEmpty) ...[
            const SizedBox(height: 4),
            _InfoLine(
              icon: Icons.phone_forwarded_outlined,
              label: 'Secondary',
              value: customer.secondaryContact,
            ),
          ],
          if (customer.address.isNotEmpty) ...[
            const SizedBox(height: 4),
            _InfoLine(
              icon: Icons.location_on_outlined,
              label: 'Address',
              value: customer.address,
              maxLines: 2,
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Registered ${AppFormatters.date(customer.createdAt)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.subtleText,
                  ),
                ),
              ),
              Text(
                customer.latestOrderDate != null
                    ? 'Latest: ${AppFormatters.date(customer.latestOrderDate!)}'
                    : 'No orders yet',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedCharcoal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ActionChip(
                icon: Icons.visibility_outlined,
                label: 'View',
                onTap: onView,
              ),
              _ActionChip(
                icon: Icons.edit_outlined,
                label: 'Edit',
                onTap: onEdit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final int maxLines;

  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: AppColors.subtleText),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.mutedCharcoal,
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.charcoalBlack,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.softIvory,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.warmGreige,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: AppColors.charcoalBlack,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoalBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
