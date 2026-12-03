import 'package:flutter/material.dart';
import '../models/fabric_model.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import 'atelier_visuals.dart';
import 'status_badge.dart';

/// Displays an in-house fabric card with swatch image, code, stock, price/m, width, and QR icon.
class FabricCard extends StatelessWidget {
  final FabricModel fabric;
  final String currencySymbol;
  final VoidCallback onTap;
  final bool selected;
  final Widget? trailingAction;

  const FabricCard({
    super.key,
    required this.fabric,
    required this.onTap,
    this.currencySymbol = '₹',
    this.selected = false,
    this.trailingAction,
  });

  @override
  Widget build(BuildContext context) {
    return AtelierCard(
      onTap: onTap,
      borderColor: selected ? AppColors.crimsonRed : AppColors.warmGreige,
      backgroundColor: selected ? AppColors.crimsonSoft.withValues(alpha: 0.35) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FabricSwatchVisual.fromFabric(fabric, width: 78, height: 84),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          StatusBadge.neutral(fabric.fabricCode),
                          if (fabric.isLowStock)
                            StatusBadge.highlight('Low Stock'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.qr_code_2_rounded,
                      size: 20,
                      color: AppColors.mutedCharcoal,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  fabric.fabricName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoalBlack,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  fabric.category,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.subtleText,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${AppFormatters.currency(fabric.pricePerMeter, symbol: currencySymbol)}/m',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.crimsonRed,
                      ),
                    ),
                    Text(
                      'Stock: ${AppFormatters.meters(fabric.stockQuantity)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: fabric.isLowStock
                            ? AppColors.crimsonRed
                            : AppColors.charcoalBlack,
                      ),
                    ),
                    Text(
                      'Width: ${AppFormatters.cleanNumber(fabric.width)}"',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.mutedCharcoal,
                      ),
                    ),
                  ],
                ),
                if (trailingAction != null) ...[
                  const SizedBox(height: 10),
                  trailingAction!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
