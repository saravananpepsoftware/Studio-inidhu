import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import 'atelier_visuals.dart';
import 'status_badge.dart';

/// Displays an order summary card with Order ID, Customer, Garments, Amount, and Status badges.
class OrderCard extends StatelessWidget {
  final OrderModel order;
  final String currencySymbol;
  final VoidCallback onTap;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    this.currencySymbol = '₹',
  });

  @override
  Widget build(BuildContext context) {
    return AtelierCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge.neutral(order.orderId),
              const SizedBox(width: 6),
              Text(
                order.customerId,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.subtleText,
                ),
              ),
              const Spacer(),
              StatusBadge.orderStatus(order.orderStatus),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            order.customerName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoalBlack,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.checkroom_outlined,
                size: 15,
                color: AppColors.mutedCharcoal,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  order.garmentSummary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.mutedCharcoal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppFormatters.date(order.orderDate),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.subtleText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  StatusBadge.paymentStatus(order.paymentStatus),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Total Bill',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.subtleText,
                    ),
                  ),
                  Text(
                    AppFormatters.currency(
                      order.billing.totalAmount,
                      symbol: currencySymbol,
                    ),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoalBlack,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

