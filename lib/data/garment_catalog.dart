import 'package:flutter/material.dart';

/// Metadata for each garment category grouped per Indhu Customisation Unit SOP:
/// Single Garment (Midi, Maxi, Gown), Top (Shirt, Short Top, Kurti), Pant.
class GarmentCategoryMeta {
  final String group;
  final String category;
  final String subtitle;
  final double defaultFabricMeters;
  final double defaultLiningMeters;
  final double defaultTypePrice;
  final double defaultStylePrice;
  final String styleCodePrefix;
  final IconData icon;

  const GarmentCategoryMeta({
    required this.group,
    required this.category,
    required this.subtitle,
    required this.defaultFabricMeters,
    required this.defaultLiningMeters,
    required this.defaultTypePrice,
    required this.defaultStylePrice,
    required this.styleCodePrefix,
    required this.icon,
  });

  double get defaultStitchingPrice => defaultTypePrice + defaultStylePrice;
}

/// Garment category definitions organized into Single Garment, Top, and Pant groups.
class GarmentCatalog {
  GarmentCatalog._();

  static const List<String> groups = [
    'Single Garment',
    'Top',
    'Pant',
  ];

  static const List<GarmentCategoryMeta> categories = [
    // Single Garment Group
    GarmentCategoryMeta(
      group: 'Single Garment',
      category: 'Single Garment',
      subtitle: 'Standalone custom silhouette',
      defaultFabricMeters: 2.25,
      defaultLiningMeters: 1.75,
      defaultTypePrice: 1200,
      defaultStylePrice: 650,
      styleCodePrefix: 'CAT-SNG',
      icon: Icons.checkroom_outlined,
    ),
    GarmentCategoryMeta(
      group: 'Single Garment',
      category: 'Midi',
      subtitle: 'Mid-calf tailored dress',
      defaultFabricMeters: 3.00,
      defaultLiningMeters: 2.25,
      defaultTypePrice: 1500,
      defaultStylePrice: 900,
      styleCodePrefix: 'CAT-MID',
      icon: Icons.woman_outlined,
    ),
    GarmentCategoryMeta(
      group: 'Single Garment',
      category: 'Maxi',
      subtitle: 'Full-length flowing silhouette',
      defaultFabricMeters: 3.75,
      defaultLiningMeters: 2.75,
      defaultTypePrice: 1850,
      defaultStylePrice: 1000,
      styleCodePrefix: 'CAT-MAX',
      icon: Icons.accessibility_new_outlined,
    ),
    GarmentCategoryMeta(
      group: 'Single Garment',
      category: 'Gown',
      subtitle: 'Ceremonial & evening gown',
      defaultFabricMeters: 4.50,
      defaultLiningMeters: 3.50,
      defaultTypePrice: 2800,
      defaultStylePrice: 1700,
      styleCodePrefix: 'CAT-GWN',
      icon: Icons.auto_awesome_outlined,
    ),
    // Top Group
    GarmentCategoryMeta(
      group: 'Top',
      category: 'Top',
      subtitle: 'Classic tailored bodice top',
      defaultFabricMeters: 1.75,
      defaultLiningMeters: 1.25,
      defaultTypePrice: 950,
      defaultStylePrice: 500,
      styleCodePrefix: 'CAT-TOP',
      icon: Icons.dry_cleaning_outlined,
    ),
    GarmentCategoryMeta(
      group: 'Top',
      category: 'Shirt',
      subtitle: 'Collared button-down shirt',
      defaultFabricMeters: 2.00,
      defaultLiningMeters: 0.0,
      defaultTypePrice: 1100,
      defaultStylePrice: 550,
      styleCodePrefix: 'CAT-SHT',
      icon: Icons.business_center_outlined,
    ),
    GarmentCategoryMeta(
      group: 'Top',
      category: 'Short Top',
      subtitle: 'Hip-length or cropped top',
      defaultFabricMeters: 1.50,
      defaultLiningMeters: 1.10,
      defaultTypePrice: 850,
      defaultStylePrice: 400,
      styleCodePrefix: 'CAT-STP',
      icon: Icons.style_outlined,
    ),
    GarmentCategoryMeta(
      group: 'Top',
      category: 'Kurti',
      subtitle: 'Straight, A-line, or slit kurti',
      defaultFabricMeters: 2.50,
      defaultLiningMeters: 2.00,
      defaultTypePrice: 1150,
      defaultStylePrice: 600,
      styleCodePrefix: 'CAT-KUR',
      icon: Icons.straighten_outlined,
    ),
    // Pant Group
    GarmentCategoryMeta(
      group: 'Pant',
      category: 'Pant',
      subtitle: 'Cigarette, straight, or palazzo pant',
      defaultFabricMeters: 2.00,
      defaultLiningMeters: 1.50,
      defaultTypePrice: 750,
      defaultStylePrice: 400,
      styleCodePrefix: 'CAT-PNT',
      icon: Icons.line_weight_outlined,
    ),
  ];

  static List<GarmentCategoryMeta> forGroup(String group) =>
      categories.where((c) => c.group == group).toList();

  static GarmentCategoryMeta metaFor(String category) {
    return categories.firstWhere(
      (c) => c.category == category,
      orElse: () => categories.first,
    );
  }
}
