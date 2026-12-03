import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/fabric_model.dart';
import '../../utils/constants.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fabric_card.dart';
import 'add_fabric_screen.dart';
import 'fabric_details_screen.dart';
import 'fabric_swatch_screen.dart';
import 'qr_scanner_screen.dart';

/// In-house Fabric Inventory screen with category filters, search, QR scanner, and swatch tracking.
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

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final fabricSvc = controller.fabricService;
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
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
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final cat in categories) ...[
                          ChoiceChip(
                            label: Text(cat),
                            selected: _selectedCategory == cat,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                            selectedColor: AppColors.crimsonRed,
                            labelStyle: TextStyle(
                              color: _selectedCategory == cat
                                  ? Colors.white
                                  : AppColors.charcoalBlack,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                            side: BorderSide(
                              color: _selectedCategory == cat
                                  ? AppColors.crimsonRed
                                  : AppColors.warmGreige,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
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
                          'Try clearing filters or add a new fabric bolt to inventory.',
                      actionLabel: 'Add Fabric',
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
                            mainAxisExtent: 150,
                          ),
                          itemCount: fabrics.length,
                          itemBuilder: (_, idx) {
                            final fabric = fabrics[idx];
                            return FabricCard(
                              fabric: fabric,
                              currencySymbol: currency,
                              onTap: () => _openDetails(fabric),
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

