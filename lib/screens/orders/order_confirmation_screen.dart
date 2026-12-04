import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/order_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/order_pdf_actions.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';
import 'order_detail_screen.dart';
import 'order_workflow_screen.dart';

/// Celebratory yet minimal Order Confirmation screen after Step 12 (Save Order).
class OrderConfirmationScreen extends StatelessWidget {
  final OrderModel order;
  final String currencySymbol;

  const OrderConfirmationScreen({
    super.key,
    required this.order,
    this.currencySymbol = '₹',
  });

  @override
  Widget build(BuildContext context) {
    final customer = AtelierScope.of(context)
        .customerService
        .getByCustomerId(order.customerId);

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      body: SafeArea(
        child: ResponsivePageBody(
          maxWidth: 620,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AtelierCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(
                          color: AppColors.statusConfirmedBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 36,
                          color: AppColors.statusConfirmed,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Order Saved Successfully',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${order.orderId} has been recorded for ${order.customerName} (${order.customerId}).',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.mutedCharcoal,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          StatusBadge.orderStatus(order.orderStatus),
                          StatusBadge.paymentStatus(order.paymentStatus),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1),
                      const SizedBox(height: 14),
                      _ConfirmRow('Garments', order.garmentSummary),
                      _ConfirmRow('Fabric Source', order.fabricSource.label),
                      _ConfirmRow(
                        'Fabric Consumed',
                        AppFormatters.meters(order.consumption.fabricConsumed),
                      ),
                      _ConfirmRow(
                        'Total Bill',
                        AppFormatters.currency(
                          order.billing.totalAmount,
                          symbol: currencySymbol,
                        ),
                      ),
                      _ConfirmRow(
                        'Balance Due',
                        AppFormatters.currency(
                          order.billing.balanceDue,
                          symbol: currencySymbol,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'View Order Details',
                  icon: Icons.receipt_long_outlined,
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => OrderDetailScreen(orderId: order.id),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                OrderPdfActionsCard.fromOrder(
                  order: order,
                  customer: customer,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Back to Home',
                        expand: true,
                        onPressed: () => Navigator.of(context)
                            .popUntil((route) => route.isFirst),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SecondaryButton(
                        label: 'Create Another',
                        expand: true,
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const OrderWorkflowScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  final String label;
  final String value;

  const _ConfirmRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.subtleText),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

