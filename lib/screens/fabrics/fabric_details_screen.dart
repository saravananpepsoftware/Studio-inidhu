import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/fabric_model.dart';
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
import '../orders/order_workflow_screen.dart';
import 'fabric_swatch_screen.dart';

/// Displays full fabric specifications, QR tag, stock actions, and trial swatch issuance.
class FabricDetailsScreen extends StatelessWidget {
  final String fabricId;

  const FabricDetailsScreen({super.key, required this.fabricId});

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final fabricIdx =
        controller.fabricService.fabrics.indexWhere((f) => f.id == fabricId);

    if (fabricIdx == -1) {
      return Scaffold(
        backgroundColor: AppColors.softIvory,
        appBar: const CustomAppBar(title: 'Fabric Details'),
        body: const EmptyState(
          icon: Icons.layers_clear_outlined,
          title: 'Fabric not found',
          message: 'This fabric item is no longer in inventory.',
        ),
      );
    }

    final fabric = controller.fabricService.fabrics[fabricIdx];
    final currency = controller.billingService.currencySymbol;
    final relatedSwatches = controller.fabricService.swatches
        .where((s) => s.fabricId == fabric.id)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: fabric.fabricCode,
        subtitle: fabric.category,
      ),
      body: ResponsivePageBody(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            AtelierCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FabricSwatchVisual.fromFabric(
                        fabric,
                        width: 112,
                        height: 112,
                        borderRadius: 16,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                StatusBadge.neutral(fabric.fabricCode),
                                if (fabric.isLowStock)
                                  StatusBadge.highlight('Low Stock'),
                                if (fabric.liningAvailable)
                                  StatusBadge.neutral('Lining Suitable'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              fabric.fabricName,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${AppFormatters.currency(fabric.pricePerMeter, symbol: currency)} / meter',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.crimsonRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  Text(
                    fabric.description,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: AppColors.mutedCharcoal,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _SpecTile(
                        label: 'Available Stock',
                        value: AppFormatters.meters(fabric.stockQuantity),
                        highlight: fabric.isLowStock,
                      ),
                      const SizedBox(width: 10),
                      _SpecTile(
                        label: 'Bolt Length',
                        value: AppFormatters.meters(fabric.length),
                      ),
                      const SizedBox(width: 10),
                      _SpecTile(
                        label: 'Fabric Width',
                        value: '${AppFormatters.cleanNumber(fabric.width)}"',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // QR Code Tag Section
            AtelierCard(
              child: Row(
                children: [
                  QrMatrixGraphic(data: fabric.qrCode, size: 96),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Atelier QR Code Tag',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          fabric.qrCode,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.crimsonRed,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Scan during order creation to auto-populate stock, width, and pricing.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.subtleText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Swatches linked to this fabric
            AtelierCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Trial Swatch Activity (~1m)',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                FabricSwatchScreen(initialFabric: fabric),
                          ),
                        ),
                        child: const Text('Issue Swatch'),
                      ),
                    ],
                  ),
                  if (relatedSwatches.isEmpty)
                    const Text(
                      'No trial swatches currently issued for this fabric.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedCharcoal,
                      ),
                    )
                  else
                    for (final sw in relatedSwatches) ...[
                      const Divider(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${sw.customerName} (${sw.customerId})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${AppFormatters.meters(sw.trialLengthMeters)} • ${AppFormatters.date(sw.issuedDate)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.subtleText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge.swatchStatus(sw.status),
                        ],
                      ),
                    ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Create Order with This Fabric',
              icon: Icons.add_shopping_cart_outlined,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OrderWorkflowScreen(initialFabric: fabric),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Restock Meters',
                    icon: Icons.add_box_outlined,
                    expand: true,
                    onPressed: () => _showRestockDialog(context, fabric),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SecondaryButton(
                    label: 'Manage Swatches',
                    icon: Icons.style_outlined,
                    expand: true,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            FabricSwatchScreen(initialFabric: fabric),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRestockDialog(
    BuildContext context,
    FabricModel fabric,
  ) async {
    final result = await SingleValueInputDialog.show(
      context,
      title: 'Add Stock • ${fabric.fabricCode}',
      labelText: 'Meters to Add',
      initialValue: '5.0',
      suffixText: 'm',
      confirmLabel: 'Update Stock',
      validator: (v) => AppValidators.positiveNumber(v, label: 'Meters'),
    );

    if (result != null && context.mounted) {
      final meters = double.tryParse(result) ?? 0;
      AtelierScope.read(context).fabricService.addStock(fabric.id, meters);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Added ${AppFormatters.meters(meters)} to ${fabric.fabricName}.',
          ),
        ),
      );
    }
  }
}

class _SpecTile extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _SpecTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: highlight ? AppColors.crimsonSoft : AppColors.softIvory,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: highlight
                ? AppColors.crimsonRed.withValues(alpha: 0.35)
                : AppColors.warmGreige,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.subtleText),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: highlight
                    ? AppColors.crimsonRed
                    : AppColors.charcoalBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
