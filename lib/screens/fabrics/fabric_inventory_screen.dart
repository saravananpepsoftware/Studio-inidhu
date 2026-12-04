import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/fabric_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fabric_card.dart';
import 'add_fabric_screen.dart';
import 'fabric_details_screen.dart';
import 'fabric_swatch_screen.dart';
import 'qr_scanner_screen.dart';

/// In-house Fabric Inventory & Stock Monitor screen for tracking, restocking,
/// and updating atelier fabric stock used across customer orders.
class FabricInventoryScreen extends StatefulWidget {
  const FabricInventoryScreen({super.key});

  @override
  State<FabricInventoryScreen> createState() => _FabricInventoryScreenState();
}

class _FabricInventoryScreenState extends State<FabricInventoryScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  bool _lowStockOnly = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openQrScanner() async {
    final scanned = await Navigator.of(context).push<FabricModel>(
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (scanned != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => FabricDetailsScreen(fabricId: scanned.id),
        ),
      );
    }
  }

  Future<void> _restockFabric(FabricModel fabric) async {
    final result = await SingleValueInputDialog.show(
      context,
      title: 'Add Stock • ${fabric.fabricCode}',
      labelText: 'Meters to Add',
      initialValue: '5.0',
      suffixText: 'm',
      confirmLabel: 'Add Stock',
      validator: (v) => AppValidators.positiveNumber(v, label: 'Meters'),
    );
    if (result != null && mounted) {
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

  Future<void> _setExactStock(FabricModel fabric) async {
    final result = await SingleValueInputDialog.show(
      context,
      title: 'Update Stock • ${fabric.fabricCode}',
      labelText: 'Exact Available Stock (m)',
      initialValue: AppFormatters.cleanNumber(fabric.stockQuantity),
      suffixText: 'm',
      confirmLabel: 'Save Stock',
      validator: (v) => AppValidators.positiveNumber(
        v,
        label: 'Stock meters',
        allowZero: true,
      ),
    );
    if (result != null && mounted) {
      final newStock = double.tryParse(result) ?? fabric.stockQuantity;
      AtelierScope.read(context)
          .fabricService
          .updateFabric(fabric.copyWith(stockQuantity: newStock));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Updated ${fabric.fabricName} stock to ${AppFormatters.meters(newStock)}.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final fabricSvc = controller.fabricService;
    final allFabrics = fabricSvc.fabrics;
    final totalStockMeters = allFabrics.fold<double>(
      0,
      (sum, f) => sum + f.stockQuantity,
    );
    final currency = controller.billingService.currencySymbol;
    final fabrics = fabricSvc.searchAndFilter(
      query: _searchCtrl.text,
      category: _selectedCategory,
      lowStockOnly: _lowStockOnly,
    );

    final categories = ['All', ...AppConstants.fabricCategories];

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: AppBar(
        title: const Text('Fabric Inventory'),
        actions: [
          IconButton(
            tooltip: 'Scan Fabric QR',
            onPressed: _openQrScanner,
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
          IconButton(
            tooltip: 'Swatch Experience',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FabricSwatchScreen()),
            ),
            icon: const Icon(Icons.style_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddFabricScreen()),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.crimsonRed,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ResponsivePageBody(
        child: Column(
          children: [
            // In-House Stock Monitor Strip
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: [
                  _StockMonitorTile(
                    label: 'In-House Bolts',
                    value: '${allFabrics.length}',
                    onTap: () => setState(() => _lowStockOnly = false),
                  ),
                  const SizedBox(width: 8),
                  _StockMonitorTile(
                    label: 'Total Stock',
                    value: '${totalStockMeters.toStringAsFixed(1)} m',
                  ),
                  const SizedBox(width: 8),
                  _StockMonitorTile(
                    label: 'Low Stock',
                    value: '${fabricSvc.lowStockCount}',
                    highlight: fabricSvc.lowStockCount > 0,
                    onTap: () =>
                        setState(() => _lowStockOnly = !_lowStockOnly),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Column(
                children: [
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search by fabric name, FAB-code, or QR...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FabricCategoryDropdown(
                          categories: categories,
                          selected: _selectedCategory,
                          onSelected: (cat) =>
                              setState(() => _selectedCategory = cat),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text('Low Stock (${fabricSvc.lowStockCount})'),
                        selected: _lowStockOnly,
                        onSelected: (v) => setState(() => _lowStockOnly = v),
                        selectedColor: AppColors.crimsonSoft,
                        checkmarkColor: AppColors.crimsonRed,
                        labelStyle: TextStyle(
                          color: _lowStockOnly
                              ? AppColors.crimsonRed
                              : AppColors.charcoalBlack,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: fabrics.isEmpty
                  ? EmptyState(
                      icon: Icons.layers_outlined,
                      title: 'No matching fabrics',
                      message:
                          'Add in-house running fabrics or unstitched salwar materials to monitor stock and update meters.',
                      actionLabel: 'Add In-House Fabric',
                      onAction: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AddFabricScreen(),
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isTablet = constraints.maxWidth >=
                            AppConstants.tabletBreakpoint;
                        if (!isTablet) {
                          return ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                            itemCount: fabrics.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, idx) {
                              final fabric = fabrics[idx];
                              return FabricCard(
                                fabric: fabric,
                                currencySymbol: currency,
                                onTap: () => _openDetails(fabric),
                                trailingAction: _StockQuickActions(
                                  onRestock: () => _restockFabric(fabric),
                                  onSetStock: () => _setExactStock(fabric),
                                  onDetails: () => _openDetails(fabric),
                                ),
                              );
                            },
                          );
                        }
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 196,
                          ),
                          itemCount: fabrics.length,
                          itemBuilder: (_, idx) {
                            final fabric = fabrics[idx];
                            return FabricCard(
                              fabric: fabric,
                              currencySymbol: currency,
                              onTap: () => _openDetails(fabric),
                              trailingAction: _StockQuickActions(
                                onRestock: () => _restockFabric(fabric),
                                onSetStock: () => _setExactStock(fabric),
                                onDetails: () => _openDetails(fabric),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetails(FabricModel fabric) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FabricDetailsScreen(fabricId: fabric.id),
      ),
    );
  }
}

class _StockMonitorTile extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  final VoidCallback? onTap;

  const _StockMonitorTile({
    required this.label,
    required this.value,
    this.highlight = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: highlight ? AppColors.crimsonSoft : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: highlight
                    ? AppColors.crimsonRed.withValues(alpha: 0.4)
                    : AppColors.warmGreige,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: highlight
                        ? AppColors.crimsonRed
                        : AppColors.subtleText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: highlight
                        ? AppColors.crimsonRed
                        : AppColors.obsidianDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StockQuickActions extends StatelessWidget {
  final VoidCallback onRestock;
  final VoidCallback onSetStock;
  final VoidCallback onDetails;

  const _StockQuickActions({
    required this.onRestock,
    required this.onSetStock,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _MiniActionChip(
          icon: Icons.add_rounded,
          label: 'Add Stock',
          primary: true,
          onTap: onRestock,
        ),
        _MiniActionChip(
          icon: Icons.edit_outlined,
          label: 'Update Stock',
          onTap: onSetStock,
        ),
        _MiniActionChip(
          icon: Icons.qr_code_2_rounded,
          label: 'QR / Details',
          onTap: onDetails,
        ),
      ],
    );
  }
}

class _MiniActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;

  const _MiniActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: primary
              ? AppColors.royalPurple.withValues(alpha: 0.1)
              : AppColors.softIvory,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: primary
                ? AppColors.royalPurple.withValues(alpha: 0.45)
                : AppColors.warmGreige,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13.5,
              color: primary ? AppColors.royalPurple : AppColors.charcoalBlack,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color:
                    primary ? AppColors.royalPurple : AppColors.charcoalBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

