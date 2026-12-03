import 'package:flutter/material.dart';
import '../../data/garment_catalog.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/status_badge.dart';

/// Displays garment types organized into Single Garment (Midi, Maxi, Gown),
/// Top (Shirt, Short Top, Kurti), and Pant, opening manual style input.
class GarmentTypeSelectionPane extends StatelessWidget {
  final String? selectedCategory;
  final ValueChanged<String> onSelectCategory;

  const GarmentTypeSelectionPane({
    super.key,
    required this.selectedCategory,
    required this.onSelectCategory,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= AppConstants.tabletBreakpoint ? 3 : 2;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final group in GarmentCatalog.groups) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 8),
                child: Text(
                  group == 'Single Garment'
                      ? 'Single Garment (Midi, Maxi, Gown)'
                      : (group == 'Top'
                          ? 'Top (Shirt, Short Top, Kurti)'
                          : 'Bottom (Pant)'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoalBlack,
                  ),
                ),
              ),
              Builder(
                builder: (context) {
                  final items = GarmentCatalog.forGroup(group);
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.96,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, idx) {
                      final meta = items[idx];
                      final isSelected = selectedCategory == meta.category;
                      return AtelierCard(
                        onTap: () => onSelectCategory(meta.category),
                        borderColor: isSelected
                            ? AppColors.crimsonRed
                            : AppColors.warmGreige,
                        backgroundColor: isSelected
                            ? AppColors.crimsonSoft.withValues(alpha: 0.45)
                            : AppColors.cardWhite,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                GarmentIllustration(
                                  category: meta.category,
                                  size: 46,
                                  color: isSelected
                                      ? AppColors.crimsonRed
                                      : AppColors.charcoalBlack,
                                ),
                                const Spacer(),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.crimsonRed,
                                    size: 20,
                                  ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  meta.category,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? AppColors.crimsonRed
                                        : AppColors.charcoalBlack,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  meta.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.subtleText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                StatusBadge.neutral(
                                  '~${AppFormatters.meters(meta.defaultFabricMeters)}',
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

/// Standalone screen wrapper for Garment Type Selection.
class GarmentTypeSelectionScreen extends StatelessWidget {
  final String? selectedCategory;

  const GarmentTypeSelectionScreen({super.key, this.selectedCategory});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: const CustomAppBar(
        title: 'Garment Type Selection',
        subtitle: 'Select type to open physical hard-copy style input',
      ),
      body: ResponsivePageBody(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: GarmentTypeSelectionPane(
            selectedCategory: selectedCategory,
            onSelectCategory: (cat) => Navigator.of(context).pop(cat),
          ),
        ),
      ),
    );
  }
}
