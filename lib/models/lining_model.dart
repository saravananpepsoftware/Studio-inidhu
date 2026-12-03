/// Source of lining fabric used for an order.
enum LiningSource {
  none,
  customer,
  inHouse,
}

extension LiningSourceX on LiningSource {
  String get label {
    switch (this) {
      case LiningSource.none:
        return 'No Lining';
      case LiningSource.customer:
        return 'Customer';
      case LiningSource.inHouse:
        return 'In-house';
    }
  }
}

/// Lining configuration including top & pant lining, contrast neck/sleeve lining,
/// and part-billing allowance when customer supplies less than required lining.
class LiningModel {
  final bool liningRequired;
  final LiningSource liningSource;
  final String liningFabricType;
  final double liningQuantity;
  final double requiredLiningQuantity;
  final bool pantLiningRequired;
  final double pantLiningQuantity;
  final double requiredPantLiningQuantity;
  final double pricePerMeter;
  final bool allowPartBilling;
  final double partBilledLiningMeters;
  final bool contrastLining;
  final String contrastLiningType;
  final double contrastLiningQuantity;
  final double contrastPricePerMeter;
  final String contrastNotes;
  final double price;
  final String notes;

  const LiningModel({
    this.liningRequired = false,
    this.liningSource = LiningSource.none,
    this.liningFabricType = '',
    this.liningQuantity = 0,
    this.requiredLiningQuantity = 0,
    this.pantLiningRequired = false,
    this.pantLiningQuantity = 0,
    this.requiredPantLiningQuantity = 0,
    this.pricePerMeter = 120,
    this.allowPartBilling = false,
    this.partBilledLiningMeters = 0,
    this.contrastLining = false,
    this.contrastLiningType = '',
    this.contrastLiningQuantity = 0,
    this.contrastPricePerMeter = 160,
    this.contrastNotes = '',
    this.price = 0,
    this.notes = '',
  });

  double get totalProvidedMeters =>
      liningQuantity + (pantLiningRequired ? pantLiningQuantity : 0);

  double get totalRequiredMeters =>
      requiredLiningQuantity +
      (pantLiningRequired ? requiredPantLiningQuantity : 0);

  double get liningShortage {
    if (!liningRequired || liningSource != LiningSource.customer) return 0;
    final diff = totalRequiredMeters - totalProvidedMeters;
    return diff > 0 ? diff : 0;
  }

  double get mainLiningCost {
    if (!liningRequired) return 0;
    if (liningSource == LiningSource.inHouse) {
      return totalProvidedMeters * pricePerMeter;
    }
    if (liningSource == LiningSource.customer && allowPartBilling) {
      final meters =
          partBilledLiningMeters > 0 ? partBilledLiningMeters : liningShortage;
      return meters * pricePerMeter;
    }
    return 0;
  }

  double get contrastLiningCost {
    if (!liningRequired || !contrastLining) return 0;
    return contrastLiningQuantity * contrastPricePerMeter;
  }

  double get totalLiningCost => price > 0 ? price : (mainLiningCost + contrastLiningCost);

  LiningModel copyWith({
    bool? liningRequired,
    LiningSource? liningSource,
    String? liningFabricType,
    double? liningQuantity,
    double? requiredLiningQuantity,
    bool? pantLiningRequired,
    double? pantLiningQuantity,
    double? requiredPantLiningQuantity,
    double? pricePerMeter,
    bool? allowPartBilling,
    double? partBilledLiningMeters,
    bool? contrastLining,
    String? contrastLiningType,
    double? contrastLiningQuantity,
    double? contrastPricePerMeter,
    String? contrastNotes,
    double? price,
    String? notes,
  }) {
    return LiningModel(
      liningRequired: liningRequired ?? this.liningRequired,
      liningSource: liningSource ?? this.liningSource,
      liningFabricType: liningFabricType ?? this.liningFabricType,
      liningQuantity: liningQuantity ?? this.liningQuantity,
      requiredLiningQuantity: requiredLiningQuantity ?? this.requiredLiningQuantity,
      pantLiningRequired: pantLiningRequired ?? this.pantLiningRequired,
      pantLiningQuantity: pantLiningQuantity ?? this.pantLiningQuantity,
      requiredPantLiningQuantity:
          requiredPantLiningQuantity ?? this.requiredPantLiningQuantity,
      pricePerMeter: pricePerMeter ?? this.pricePerMeter,
      allowPartBilling: allowPartBilling ?? this.allowPartBilling,
      partBilledLiningMeters:
          partBilledLiningMeters ?? this.partBilledLiningMeters,
      contrastLining: contrastLining ?? this.contrastLining,
      contrastLiningType: contrastLiningType ?? this.contrastLiningType,
      contrastLiningQuantity: contrastLiningQuantity ?? this.contrastLiningQuantity,
      contrastPricePerMeter: contrastPricePerMeter ?? this.contrastPricePerMeter,
      contrastNotes: contrastNotes ?? this.contrastNotes,
      price: price ?? this.price,
      notes: notes ?? this.notes,
    );
  }
}
