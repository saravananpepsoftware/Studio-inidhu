import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/order_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';
import '../billing/billing_screen.dart';
import '../customers/customer_profile_screen.dart';
import 'order_summary_screen.dart';

/// Order Detail screen to manage order status, extra fabric intake, billing, and summary.
class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final idx = controller.orderService.orders.indexWhere((o) => o.id == orderId);

    if (idx == -1) {
      return Scaffold(
        backgroundColor: AppColors.softIvory,
        appBar: const CustomAppBar(title: 'Order Detail'),
        body: const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Order not found',
          message: 'This order may have been deleted.',
        ),
      );
    }

    final order = controller.orderService.orders[idx];
    final customer =
        controller.customerService.getByCustomerId(order.customerId);
    final currency = controller.billingService.currencySymbol;

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: order.orderId,
        subtitle: '${order.customerId} • ${order.customerName}',
        actions: [
          IconButton(
            tooltip: 'Delete order',
            onPressed: () async {
              final ok = await ConfirmationDialog.show(
                context,
                title: 'Delete ${order.orderId}?',
                message:
                    'Permanently remove this order from the atelier order board?',
                confirmLabel: 'Delete',
                isDestructive: true,
              );
              if (ok && context.mounted) {
                controller.orderService.deleteOrder(order.id);
                Navigator.of(context).pop();
              }
            },
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.crimsonRed,
            ),
          ),
        ],
      ),
      body: ResponsivePageBody(
        maxWidth: 780,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Status & Quick Billing Header
            AtelierCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusBadge.orderStatus(order.orderStatus),
                      StatusBadge.paymentStatus(order.paymentStatus),
                      Text(
                        AppFormatters.date(order.orderDate),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.subtleText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Update Order Status',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final st in OrderStatus.values)
                        ChoiceChip(
                          label: Text(st.label),
                          selected: order.orderStatus == st,
                          selectedColor: AppColors.charcoalBlack,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: order.orderStatus == st
                                ? Colors.white
                                : AppColors.charcoalBlack,
                          ),
                          onSelected: (_) => controller.orderService
                              .updateOrderStatus(order.id, st),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Invoice',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.subtleText,
                              ),
                            ),
                            Text(
                              AppFormatters.currency(
                                order.billing.totalAmount,
                                symbol: currency,
                              ),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.crimsonRed,
                              ),
                            ),
                            Text(
                              'Balance Due: ${AppFormatters.currency(order.billing.balanceDue, symbol: currency)}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.mutedCharcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SecondaryButton(
                        label: 'Manage Billing',
                        icon: Icons.receipt_long_outlined,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BillingScreen(order: order),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Extra Fabric Received Action
            AtelierCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fabric Tracking',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Available: ${AppFormatters.meters(order.consumption.totalAvailable)} • Consumed: ${AppFormatters.meters(order.consumption.fabricConsumed)} • Remaining: ${AppFormatters.meters(order.consumption.remainingFabric)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.mutedCharcoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SecondaryButton(
                    label: '+ Extra Fabric',
                    height: 38,
                    onPressed: () => _recordExtraFabric(context, order),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            OrderSummaryPane(
              customer: customer,
              measurement: order.measurements,
              fabricSource: order.fabricSource,
              selectedFabrics: order.selectedFabrics,
              customerFabrics: order.customerFabrics,
              garments: order.garments,
              lining: order.lining,
              shawl: order.shawl,
              consumption: order.consumption,
              assignedMaster: order.assignedMaster,
              notes: order.notes,
              orderId: order.orderId,
              orderDate: order.orderDate,
              orderStatusLabel: order.orderStatus.label,
              billing: order.billing,
              paymentStatus: order.paymentStatus,
            ),
            const SizedBox(height: 16),
            if (customer != null)
              PrimaryButton(
                label: 'Open Customer Profile (${customer.customerId})',
                icon: Icons.person_outline_rounded,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CustomerProfileScreen(
                      customerId: customer.customerId,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _recordExtraFabric(
    BuildContext context,
    OrderModel order,
  ) async {
    final result = await SingleValueInputDialog.show(
      context,
      title: 'Record Additional Fabric Received',
      labelText: 'Additional Fabric (m)',
      initialValue: '1.00',
      suffixText: 'm',
      confirmLabel: 'Save',
      validator: (v) => AppValidators.positiveNumber(v, label: 'Meters'),
    );

    if (result != null && context.mounted) {
      final extra = double.tryParse(result) ?? 0;
      AtelierScope.read(context)
          .orderService
          .recordAdditionalFabric(order.id, extra);
    }
  }
}
