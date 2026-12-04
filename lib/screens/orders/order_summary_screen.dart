import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_fabric_model.dart';
import '../../models/customer_model.dart';
import '../../models/fabric_model.dart';
import '../../models/garment_model.dart';
import '../../models/lining_model.dart';
import '../../models/measurement_model.dart';
import '../../models/order_model.dart';
import '../../models/shawl_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/order_pdf_actions.dart';
import '../../widgets/punched_spec_cards.dart';
import '../../widgets/status_badge.dart';

/// Complete Order Summary display used in Step 10 (Order Review) and Order Detail.
class OrderSummaryPane extends StatelessWidget {
  final CustomerModel? customer;
  final MeasurementModel? measurement;
  final FabricSource fabricSource;
  final List<SelectedFabricItem> selectedFabrics;
  final List<CustomerFabricModel> customerFabrics;
  final List<GarmentModel> garments;
  final LiningModel lining;
  final ShawlModel shawl;
  final FabricConsumptionSummary consumption;
  final String assignedMaster;
  final String notes;
  final ValueChanged<String>? onNotesChanged;
  final void Function(int stepIndex)? onEditStep;
  final String? orderId;
  final DateTime? orderDate;
  final String? orderStatusLabel;
  final BillingModel? billing;
  final PaymentStatus? paymentStatus;

  const OrderSummaryPane({
    super.key,
    required this.customer,
    required this.measurement,
    required this.fabricSource,
    required this.selectedFabrics,
    required this.customerFabrics,
    required this.garments,
    required this.lining,
    required this.shawl,
    required this.consumption,
    this.assignedMaster = '',
    required this.notes,
    this.onNotesChanged,
    this.onEditStep,
    this.orderId,
    this.orderDate,
    this.orderStatusLabel,
    this.billing,
    this.paymentStatus,
  });

  @override
  Widget build(BuildContext context) {
    final currency = AtelierScope.of(context).billingService.currencySymbol;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Customer Information
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummarySectionHeader(
                title: 'Customer Information',
                onEdit: onEditStep != null ? () => onEditStep!(0) : null,
              ),
              const SizedBox(height: 10),
              if (customer != null) ...[
                _RowItem('Customer ID', customer!.customerId),
                _RowItem('Customer Name', customer!.name),
                _RowItem('Contact Number', customer!.primaryContact),
                if (customer!.address.isNotEmpty)
                  _RowItem('Address', customer!.address),
              ] else
                const Text('No customer selected'),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Measurements
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummarySectionHeader(
                title: 'Measurements',
                onEdit: onEditStep != null ? () => onEditStep!(2) : null,
              ),
              const SizedBox(height: 10),
              if (measurement != null) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    StatusBadge.neutral(
                      'Top Trial: ${measurement!.trialTopSize}',
                    ),
                    StatusBadge.neutral(
                      'Bottom Trial: ${measurement!.trialBottomSize}',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    _TinyStat(
                      'Chest',
                      AppFormatters.inches(measurement!.topMeasurements.chest),
                    ),
                    _TinyStat(
                      'Waist',
                      AppFormatters.inches(measurement!.topMeasurements.waist),
                    ),
                    _TinyStat(
                      'Seat',
                      AppFormatters.inches(measurement!.topMeasurements.seat),
                    ),
                    _TinyStat(
                      'Shoulder',
                      AppFormatters.inches(
                        measurement!.topMeasurements.shoulder,
                      ),
                    ),
                    _TinyStat(
                      'Kurti Len',
                      AppFormatters.inches(
                        measurement!.topMeasurements.garmentLengthKurti,
                      ),
                    ),
                    _TinyStat(
                      'Pant Len',
                      AppFormatters.inches(
                        measurement!.bottomMeasurements.pantLength,
                      ),
                    ),
                    _TinyStat(
                      'Elastic',
                      AppFormatters.inches(
                        measurement!.bottomMeasurements.elasticMeasurement,
                      ),
                    ),
                  ],
                ),
              ] else
                const Text('No measurement snapshot attached'),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Fabric Information
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummarySectionHeader(
                title: 'Fabric Information',
                onEdit: onEditStep != null ? () => onEditStep!(4) : null,
              ),
              const SizedBox(height: 10),
              _RowItem('Fabric Source', fabricSource.label),
              if (fabricSource == FabricSource.inHouse)
                for (final item in selectedFabrics) ...[
                  const Divider(height: 14),
                  Row(
                    children: [
                      FabricSwatchVisual.fromFabric(
                        item.fabric,
                        width: 44,
                        height: 44,
                        borderRadius: 10,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.fabric.fabricName} • U.No: ${item.fabric.fabricCode}',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'Material: ${item.fabric.category} • Meters: ${AppFormatters.meters(item.totalMeters)} • Stock: ${AppFormatters.meters(item.fabric.stockQuantity)} • ${AppFormatters.currency(item.totalCost, symbol: currency)}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.mutedCharcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ]
              else
                for (final cf in customerFabrics) ...[
                  const Divider(height: 14),
                  Row(
                    children: [
                      if (cf.topFabricImage.isNotEmpty) ...[
                        CustomerFabricPhotoVisual(
                          imageKey: cf.topFabricImage,
                          width: 48,
                          height: 48,
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cf.fabricDescription,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'Top: ${AppFormatters.meters(cf.topLength)} • Bottom: ${AppFormatters.meters(cf.bottomLength)} • Total: ${AppFormatters.meters(cf.totalFabricMeters)}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.mutedCharcoal,
                              ),
                            ),
                            Text(
                              'Top Lining: ${cf.liningAvailable ? 'Yes (${AppFormatters.meters(cf.liningQuantity)})' : 'No'} • Pant Lining: ${cf.pantLiningAvailable ? 'Yes (${AppFormatters.meters(cf.pantLiningQuantity)})' : 'No'}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.subtleText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              const Divider(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _TinyStat(
                    'Initial',
                    AppFormatters.meters(consumption.initialAvailable),
                  ),
                  if (consumption.additionalFabricReceived > 0)
                    _TinyStat(
                      'Extra Recd',
                      AppFormatters.meters(
                        consumption.additionalFabricReceived,
                      ),
                    ),
                  _TinyStat(
                    'Consumed',
                    AppFormatters.meters(consumption.fabricConsumed),
                  ),
                  _TinyStat(
                    consumption.isSufficient ? 'Remaining' : 'Shortage',
                    AppFormatters.meters(
                      consumption.isSufficient
                          ? consumption.remainingFabric
                          : consumption.shortage,
                    ),
                  ),
                  if (consumption.returnExcessToCustomer)
                    const StatusBadge(
                      label: 'Return Excess to Customer',
                      foregroundColor: AppColors.statusConfirmed,
                      backgroundColor: AppColors.statusConfirmedBg,
                    ),
                ],
              ),
            ],
          ),
        ),
        if ((customerFabrics.isNotEmpty) || shawl.shawlPhoto.isNotEmpty) ...[
          const SizedBox(height: 12),
          PunchedFabricPhotosCard(
            customerFabric:
                customerFabrics.isNotEmpty ? customerFabrics.first : null,
            shawl: shawl,
          ),
        ],
        if (customer != null && measurement != null) ...[
          const SizedBox(height: 12),
          PunchedMeasurementCard(customer: customer!, record: measurement!),
        ],
        const SizedBox(height: 12),

        // Garments
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummarySectionHeader(
                title: 'Garments (${garments.length})',
                onEdit: onEditStep != null ? () => onEditStep!(6) : null,
              ),
              const SizedBox(height: 8),
              if (garments.isEmpty)
                const Text('No garments added')
              else
                for (var i = 0; i < garments.length; i++) ...[
                  if (i > 0) const Divider(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GarmentIllustration(
                        category: garments[i].category,
                        size: 38,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${garments[i].quantity}× ${garments[i].category} — ${garments[i].styleName}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Style ${garments[i].styleNumber} • Fabric ${AppFormatters.meters(garments[i].totalFabricRequired)}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.mutedCharcoal,
                              ),
                            ),
                            if (garments[i].neckNote.isNotEmpty ||
                                garments[i].sleeveNote.isNotEmpty ||
                                garments[i].pantType.isNotEmpty)
                              Text(
                                [
                                  if (garments[i].neckNote.isNotEmpty)
                                    'Neck: ${garments[i].neckNote}',
                                  if (garments[i].sleeveNote.isNotEmpty)
                                    'Sleeve: ${garments[i].sleeveNote}',
                                  if (garments[i].pantType.isNotEmpty)
                                    'Pant: ${garments[i].pantType}',
                                ].join(' • '),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.royalPurple,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        AppFormatters.currency(
                          garments[i].totalPrice,
                          symbol: currency,
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Lining & Shawl
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummarySectionHeader(
                title: 'Lining & Shawl',
                onEdit: onEditStep != null ? () => onEditStep!(7) : null,
              ),
              const SizedBox(height: 10),
              _RowItem(
                'Lining Required',
                lining.liningRequired ? 'Yes' : 'No',
              ),
              if (lining.liningRequired) ...[
                _RowItem('Lining Source', lining.liningSource.label),
                _RowItem(
                  'Lining Qty',
                  '${AppFormatters.meters(lining.liningQuantity)} (${lining.liningFabricType})',
                ),
                if (lining.liningShortage > 0)
                  _RowItem(
                    'Lining Shortage',
                    AppFormatters.meters(lining.liningShortage),
                  ),
                if (lining.contrastLining)
                  _RowItem(
                    'Contrast Lining',
                    '${lining.contrastLiningType} (${AppFormatters.meters(lining.contrastLiningQuantity)})',
                  ),
                _RowItem(
                  'Lining Cost',
                  AppFormatters.currency(
                    lining.totalLiningCost,
                    symbol: currency,
                  ),
                ),
              ],
              const Divider(height: 16),
              _RowItem(
                'Shawl Included',
                shawl.shawlIncluded ? 'Yes' : 'No',
              ),
              if (shawl.shawlIncluded) ...[
                _RowItem(
                  'Shawl Fabric',
                  '${shawl.shawlFabric} (${shawl.shawlFabricType})',
                ),
                _RowItem('Shawl Quantity', '${shawl.shawlQuantity}'),
                _RowItem('Shawl Disposition', shawl.deliveryStatus.label),
                _RowItem(
                  'Shawl Price',
                  AppFormatters.currency(shawl.shawlPrice, symbol: currency),
                ),
              ],
              if (assignedMaster.isNotEmpty) ...[
                const Divider(height: 16),
                _RowItem('Assigned Master', assignedMaster),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Order Notes
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Order Notes',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (onNotesChanged != null)
                TextFormField(
                  initialValue: notes,
                  maxLines: 2,
                  onChanged: onNotesChanged,
                  decoration: const InputDecoration(
                    hintText:
                        'Add fitting schedule, delivery deadline, or special stitching notes...',
                  ),
                )
              else
                Text(
                  notes.isEmpty ? 'No order notes.' : notes,
                  style: const TextStyle(color: AppColors.mutedCharcoal),
                ),
            ],
          ),
        ),
        if (billing != null) ...[
          const SizedBox(height: 12),
          OrderPdfActionsCard(
            orderId: orderId ?? 'DRAFT-ORDER',
            orderDate: orderDate ?? DateTime.now(),
            orderStatusLabel: orderStatusLabel ?? 'Draft Review',
            customer: customer,
            measurement: measurement,
            fabricSource: fabricSource,
            selectedFabrics: selectedFabrics,
            customerFabrics: customerFabrics,
            garments: garments,
            lining: lining,
            shawl: shawl,
            consumption: consumption,
            billing: billing!,
            paymentStatus: paymentStatus ?? PaymentStatus.unpaid,
            assignedMaster: assignedMaster,
            notes: notes,
          ),
        ],
      ],
    );
  }
}

class _SummarySectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onEdit;

  const _SummarySectionHeader({required this.title, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          ),
        ),
        if (onEdit != null)
          TextButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('Edit'),
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
      ],
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;

  const _RowItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.subtleText),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoalBlack,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TinyStat extends StatelessWidget {
  final String label;
  final String value;

  const _TinyStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.softIvory,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.warmGreige),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Standalone screen wrapper for Order Summary.
class OrderSummaryScreen extends StatelessWidget {
  final OrderModel order;

  const OrderSummaryScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final customer = AtelierScope.of(context)
        .customerService
        .getByCustomerId(order.customerId);
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: 'Order Summary • ${order.orderId}',
        subtitle: order.customerName,
      ),
      body: ResponsivePageBody(
        maxWidth: 780,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: OrderSummaryPane(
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
        ),
      ),
    );
  }
}

