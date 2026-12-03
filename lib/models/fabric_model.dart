import 'package:flutter/material.dart';

/// Visual weave/print styles rendered cleanly via custom swatch painters.
enum FabricPatternType {
  solid,
  linenWeave,
  silkBrocade,
  floralBlock,
  ikat,
  stripe,
  jamdani,
  embroidered,
}

/// Represents an in-house fabric product in the atelier inventory.
class FabricModel {
  final String id;
  final String fabricName;
  final String fabricCode;
  final String category;
  final String image;
  final double length;
  final double width;
  final double pricePerMeter;
  final double stockQuantity;
  final String qrCode;
  final bool liningAvailable;
  final String description;
  final Color primaryColor;
  final Color accentColor;
  final FabricPatternType patternType;

  const FabricModel({
    required this.id,
    required this.fabricName,
    required this.fabricCode,
    required this.category,
    required this.image,
    required this.length,
    required this.width,
    required this.pricePerMeter,
    required this.stockQuantity,
    required this.qrCode,
    required this.liningAvailable,
    required this.description,
    required this.primaryColor,
    required this.accentColor,
    this.patternType = FabricPatternType.linenWeave,
  });

  bool get isUnstitchedSalwar => category == 'Unstitched Salwar Materials';
  bool get isLowStock => stockQuantity <= 6.0;

  FabricModel copyWith({
    String? id,
    String? fabricName,
    String? fabricCode,
    String? category,
    String? image,
    double? length,
    double? width,
    double? pricePerMeter,
    double? stockQuantity,
    String? qrCode,
    bool? liningAvailable,
    String? description,
    Color? primaryColor,
    Color? accentColor,
    FabricPatternType? patternType,
  }) {
    return FabricModel(
      id: id ?? this.id,
      fabricName: fabricName ?? this.fabricName,
      fabricCode: fabricCode ?? this.fabricCode,
      category: category ?? this.category,
      image: image ?? this.image,
      length: length ?? this.length,
      width: width ?? this.width,
      pricePerMeter: pricePerMeter ?? this.pricePerMeter,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      qrCode: qrCode ?? this.qrCode,
      liningAvailable: liningAvailable ?? this.liningAvailable,
      description: description ?? this.description,
      primaryColor: primaryColor ?? this.primaryColor,
      accentColor: accentColor ?? this.accentColor,
      patternType: patternType ?? this.patternType,
    );
  }
}

/// Trial swatch tracking status (~1m swatch given to customer for approval).
enum SwatchStatus {
  givenToCustomer,
  returned,
  selected,
}

extension SwatchStatusX on SwatchStatus {
  String get label {
    switch (this) {
      case SwatchStatus.givenToCustomer:
        return 'Swatch Given to Customer';
      case SwatchStatus.returned:
        return 'Swatch Returned';
      case SwatchStatus.selected:
        return 'Swatch Selected';
    }
  }
}

/// Tracks ~1m fabric trial swatches shared with customers.
class FabricSwatchModel {
  final String id;
  final String fabricId;
  final String fabricName;
  final String fabricCode;
  final String customerId;
  final String customerName;
  final double trialLengthMeters;
  final SwatchStatus status;
  final DateTime issuedDate;
  final String notes;

  const FabricSwatchModel({
    required this.id,
    required this.fabricId,
    required this.fabricName,
    required this.fabricCode,
    required this.customerId,
    required this.customerName,
    this.trialLengthMeters = 1.0,
    required this.status,
    required this.issuedDate,
    this.notes = '',
  });

  FabricSwatchModel copyWith({
    String? id,
    String? fabricId,
    String? fabricName,
    String? fabricCode,
    String? customerId,
    String? customerName,
    double? trialLengthMeters,
    SwatchStatus? status,
    DateTime? issuedDate,
    String? notes,
  }) {
    return FabricSwatchModel(
      id: id ?? this.id,
      fabricId: fabricId ?? this.fabricId,
      fabricName: fabricName ?? this.fabricName,
      fabricCode: fabricCode ?? this.fabricCode,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      trialLengthMeters: trialLengthMeters ?? this.trialLengthMeters,
      status: status ?? this.status,
      issuedDate: issuedDate ?? this.issuedDate,
      notes: notes ?? this.notes,
    );
  }
}

/// Represents a fabric allocation inside an order, including unstitched set splits.
class SelectedFabricItem {
  final FabricModel fabric;
  final double quantityMeters;
  final double topQuantityMeters;
  final double bottomQuantityMeters;
  final double additionalQuantityMeters;
  final String notes;

  const SelectedFabricItem({
    required this.fabric,
    required this.quantityMeters,
    this.topQuantityMeters = 0,
    this.bottomQuantityMeters = 0,
    this.additionalQuantityMeters = 0,
    this.notes = '',
  });

  double get totalMeters => fabric.isUnstitchedSalwar &&
          (topQuantityMeters > 0 || bottomQuantityMeters > 0 || additionalQuantityMeters > 0)
      ? topQuantityMeters + bottomQuantityMeters + additionalQuantityMeters
      : quantityMeters;

  double get totalCost => totalMeters * fabric.pricePerMeter;

  SelectedFabricItem copyWith({
    FabricModel? fabric,
    double? quantityMeters,
    double? topQuantityMeters,
    double? bottomQuantityMeters,
    double? additionalQuantityMeters,
    String? notes,
  }) {
    return SelectedFabricItem(
      fabric: fabric ?? this.fabric,
      quantityMeters: quantityMeters ?? this.quantityMeters,
      topQuantityMeters: topQuantityMeters ?? this.topQuantityMeters,
      bottomQuantityMeters: bottomQuantityMeters ?? this.bottomQuantityMeters,
      additionalQuantityMeters: additionalQuantityMeters ?? this.additionalQuantityMeters,
      notes: notes ?? this.notes,
    );
  }
}

