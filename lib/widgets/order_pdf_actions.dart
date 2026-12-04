import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../app/app_state.dart';
import '../models/customer_fabric_model.dart';
import '../models/customer_model.dart';
import '../models/fabric_model.dart';
import '../models/garment_model.dart';
import '../models/lining_model.dart';
import '../models/measurement_model.dart';
import '../models/order_model.dart';
import '../models/shawl_model.dart';
import '../utils/atelier_pdf_generator.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../utils/pdf_exporter.dart';
import 'atelier_visuals.dart';
import 'primary_button.dart';
import 'secondary_button.dart';
import 'status_badge.dart';

/// Shared PDF export bar displaying **Overall Details PDF** and **Bill PDF**
/// buttons with an in-app printable preview sheet and binary `.pdf` download.
class OrderPdfActionsCard extends StatelessWidget {
  final String orderId;
  final DateTime orderDate;
  final String orderStatusLabel;
  final CustomerModel? customer;
  final MeasurementModel? measurement;
  final FabricSource fabricSource;
  final List<SelectedFabricItem> selectedFabrics;
  final List<CustomerFabricModel> customerFabrics;
  final List<GarmentModel> garments;
  final LiningModel lining;
  final ShawlModel shawl;
  final FabricConsumptionSummary consumption;
  final BillingModel billing;
  final PaymentStatus paymentStatus;
  final String assignedMaster;
  final String notes;

  const OrderPdfActionsCard({
    super.key,
    required this.orderId,
    required this.orderDate,
    required this.orderStatusLabel,
    required this.customer,
    required this.measurement,
    required this.fabricSource,
    required this.selectedFabrics,
    required this.customerFabrics,
    required this.garments,
    required this.lining,
    required this.shawl,
    required this.consumption,
    required this.billing,
    required this.paymentStatus,
    required this.assignedMaster,
    required this.notes,
  });

  factory OrderPdfActionsCard.fromOrder({
    Key? key,
    required OrderModel order,
    required CustomerModel? customer,
  }) {
    return OrderPdfActionsCard(
      key: key,
      orderId: order.orderId,
      orderDate: order.orderDate,
      orderStatusLabel: order.orderStatus.label,
      customer: customer,
      measurement: order.measurements,
      fabricSource: order.fabricSource,
      selectedFabrics: order.selectedFabrics,
      customerFabrics: order.customerFabrics,
      garments: order.garments,
      lining: order.lining,
      shawl: order.shawl,
      consumption: order.consumption,
      billing: order.billing,
      paymentStatus: order.paymentStatus,
      assignedMaster: order.assignedMaster,
      notes: order.notes,
    );
  }

  Future<void> _openOverallDetailsPdf(BuildContext context) async {
    final controller = AtelierScope.read(context);
    final brand = controller.billingService.atelierName;
    final currency = controller.billingService.currencySymbol;

    final bytes = AtelierPdfGenerator.buildOverallDetailsPdf(
      brandName: brand,
      orderId: orderId,
      orderDate: orderDate,
      orderStatusLabel: orderStatusLabel,
      customer: customer,
      measurement: measurement,
      fabricSource: fabricSource,
      selectedFabrics: selectedFabrics,
      customerFabrics: customerFabrics,
      garments: garments,
      lining: lining,
      shawl: shawl,
      consumption: consumption,
      billing: billing,
      paymentStatus: paymentStatus,
      currencySymbol: currency,
      assignedMaster: assignedMaster,
      notes: notes,
    );

    final safeId = orderId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    await _showPdfPreviewDialog(
      context,
      title: 'Overall Order Details PDF',
      fileName: '${safeId}_Overall_Details.pdf',
      pdfBytes: bytes,
      previewSections: _buildOverallSections(currency),
    );
  }

  Future<void> _openBillPdf(BuildContext context) async {
    final controller = AtelierScope.read(context);
    final brand = controller.billingService.atelierName;
    final currency = controller.billingService.currencySymbol;

    final bytes = AtelierPdfGenerator.buildBillPdf(
      brandName: brand,
      orderId: orderId,
      orderDate: orderDate,
      customer: customer,
      fabricSource: fabricSource,
      selectedFabrics: selectedFabrics,
      garments: garments,
      lining: lining,
      shawl: shawl,
      billing: billing,
      paymentStatus: paymentStatus,
      currencySymbol: currency,
      totalFabricConsumed: consumption.fabricConsumed,
    );

    final safeId = orderId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    await _showPdfPreviewDialog(
      context,
      title: 'Bill Invoice PDF',
      fileName: '${safeId}_Bill.pdf',
      pdfBytes: bytes,
      previewSections: _buildBillSections(currency),
    );
  }

  List<_PdfPreviewSection> _buildOverallSections(String currency) {
    final fabricLines = <String>[
      'Fabric Source: ${fabricSource.label}',
      if (fabricSource == FabricSource.inHouse)
        for (final item in selectedFabrics) ...[
          '${item.fabric.fabricName} (U.No: ${item.fabric.fabricCode} • QR: ${item.fabric.qrCode})',
          '  Material: ${item.fabric.category} • Meters: ${AppFormatters.meters(item.totalMeters)} • Stock: ${AppFormatters.meters(item.fabric.stockQuantity)}',
        ]
      else
        for (final cf in customerFabrics) ...[
          '${cf.fabricDescription} (${cf.fabricType})',
          '  Top: ${AppFormatters.meters(cf.topLength)} × ${AppFormatters.cleanNumber(cf.topWidth)}" | Bottom: ${AppFormatters.meters(cf.bottomLength)} × ${AppFormatters.cleanNumber(cf.bottomWidth)}"',
          '  Top Lining: ${cf.liningAvailable ? 'Yes (${AppFormatters.meters(cf.liningQuantity)})' : 'No'} | Pant Lining: ${cf.pantLiningAvailable ? 'Yes (${AppFormatters.meters(cf.pantLiningQuantity)})' : 'No'}',
        ],
    ];

    final garmentLines = <String>[
      for (final g in garments)
        '${g.quantity}× ${g.category} (${g.styleName} / ${g.styleNumber})'
            '${g.neckNote.isNotEmpty ? ' • Neck: ${g.neckNote}' : ''}'
            '${g.sleeveNote.isNotEmpty ? ' • Sleeve: ${g.sleeveNote}' : ''}'
            '${g.pantType.isNotEmpty ? ' • Pant: ${g.pantType}' : ''}',
      'Lining: ${lining.liningRequired ? 'Yes (${AppFormatters.meters(lining.liningQuantity)} ${lining.liningFabricType})' : 'No'}',
      'Shawl: ${shawl.shawlIncluded ? 'Yes (${shawl.shawlQuantity}× ${shawl.shawlFabric})' : 'No'}',
    ];

    return [
      _PdfPreviewSection('Customer & Order', [
        'Order: $orderId • Date: ${AppFormatters.date(orderDate)} • $orderStatusLabel',
        if (customer != null)
          '${customer!.customerId} • ${customer!.name} (${customer!.primaryContact})',
        if (assignedMaster.isNotEmpty) 'Assigned Master: $assignedMaster',
      ]),
      _PdfPreviewSection('Fabric Details', fabricLines),
      _PdfPreviewSection('Style, Lining & Shawl', garmentLines),
      _PdfPreviewSection('Billing Summary', [
        'Total Bill: ${AppFormatters.currency(billing.totalAmount, symbol: currency)} (${billing.billMode.label})',
        'Paid: ${AppFormatters.currency(billing.amountPaid, symbol: currency)} • Balance: ${AppFormatters.currency(billing.balanceDue, symbol: currency)} (${paymentStatus.label})',
      ]),
    ];
  }

  List<_PdfPreviewSection> _buildBillSections(String currency) {
    final consumedMeters = consumption.fabricConsumed > 0
        ? consumption.fabricConsumed
        : garments.fold<double>(0, (s, g) => s + g.totalFabricRequired);
    final items = <String>[
      'Fabric Source: ${fabricSource.label}',
      'Total Fabric Consumed: ${AppFormatters.meters(consumedMeters)} • Price: ${AppFormatters.currency(billing.fabricCost, symbol: currency)}',
      if (fabricSource == FabricSource.inHouse)
        for (final item in selectedFabrics)
          '  ${item.fabric.fabricName} (${item.fabric.fabricCode}) × ${AppFormatters.meters(item.totalMeters)}: ${AppFormatters.currency(item.totalCost, symbol: currency)}',
      for (final g in garments) ...[
        'Garment Type (${g.quantity}× ${g.category}): ${AppFormatters.currency(g.totalTypePrice, symbol: currency)}',
        'Style Chosen (${g.quantity}× ${g.styleName} / ${g.styleNumber}): ${AppFormatters.currency(g.totalStylePrice, symbol: currency)}',
      ],
      'Total Garment Type Price: ${AppFormatters.currency(billing.garmentTypeCost, symbol: currency)}',
      'Total Style Price: ${AppFormatters.currency(billing.styleCost, symbol: currency)}',
      'Price for Lining (${lining.liningRequired ? '${lining.liningSource.label}, ${AppFormatters.meters(lining.totalProvidedMeters)}' : 'None'}): ${AppFormatters.currency(billing.liningCost, symbol: currency)}',
      if (lining.liningRequired && lining.contrastLining)
        'Contrast Lining (${lining.contrastLiningType}): ${AppFormatters.currency(billing.contrastLiningCost, symbol: currency)}',
      if (shawl.shawlIncluded && shawl.shawlPrice > 0)
        'Shawl (${shawl.shawlQuantity}× ${shawl.shawlFabric}): ${AppFormatters.currency(shawl.shawlPrice, symbol: currency)}',
      for (final extra in billing.additionalChargeItems)
        '${extra.label}: ${AppFormatters.currency(extra.amount, symbol: currency)}',
    ];

    return [
      _PdfPreviewSection('Billed To', [
        'Bill Ref: $orderId • ${AppFormatters.date(orderDate)}',
        if (customer != null)
          '${customer!.customerId} — ${customer!.name} (${customer!.primaryContact})',
      ]),
      _PdfPreviewSection('Charges', items),
      _PdfPreviewSection('Payment Totals', [
        'Subtotal: ${AppFormatters.currency(billing.subtotal, symbol: currency)}',
        if (billing.discount > 0)
          'Discount: -${AppFormatters.currency(billing.discount, symbol: currency)}',
        'Total Invoice: ${AppFormatters.currency(billing.totalAmount, symbol: currency)}',
        'Paid: ${AppFormatters.currency(billing.amountPaid, symbol: currency)} • Balance Due: ${AppFormatters.currency(billing.balanceDue, symbol: currency)}',
      ]),
    ];
  }

  Future<void> _showPdfPreviewDialog(
    BuildContext context, {
    required String title,
    required String fileName,
    required Uint8List pdfBytes,
    required List<_PdfPreviewSection> previewSections,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(
              Icons.picture_as_pdf_rounded,
              color: AppColors.royalPurple,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusBadge.neutral(
                  '$fileName (${(pdfBytes.length / 1024).toStringAsFixed(1)} KB)',
                ),
                const SizedBox(height: 12),
                for (final sec in previewSections) ...[
                  Text(
                    sec.heading,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.royalPurple,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final line in sec.lines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        line,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.obsidianDark,
                          height: 1.35,
                        ),
                      ),
                    ),
                  const Divider(height: 16),
                ],
              ],
            ),
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final savedLocation = await saveOrDownloadPdf(
                bytes: pdfBytes,
                fileName: fileName,
              );
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
              }
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('PDF ready: $savedLocation'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.download_rounded, size: 17),
            label: const Text('Download PDF'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AtelierCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.picture_as_pdf_outlined,
                size: 19,
                color: AppColors.royalPurple,
              ),
              SizedBox(width: 8),
              Text(
                'Order & Billing PDFs',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Export complete order specifications (${fabricSource.label}) and itemized bill invoice as PDF.',
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.subtleText,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 400) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SecondaryButton(
                      label: 'Overall Details PDF',
                      icon: Icons.description_outlined,
                      expand: true,
                      onPressed: () => _openOverallDetailsPdf(context),
                    ),
                    const SizedBox(height: 10),
                    PrimaryButton(
                      label: 'Bill PDF',
                      icon: Icons.receipt_long_rounded,
                      height: 48,
                      onPressed: () => _openBillPdf(context),
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Overall Details PDF',
                      icon: Icons.description_outlined,
                      expand: true,
                      onPressed: () => _openOverallDetailsPdf(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Bill PDF',
                      icon: Icons.receipt_long_rounded,
                      height: 48,
                      onPressed: () => _openBillPdf(context),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PdfPreviewSection {
  final String heading;
  final List<String> lines;
  const _PdfPreviewSection(this.heading, this.lines);
}

