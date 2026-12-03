/// Holding/delivery disposition of a shawl included in an order.
enum ShawlDeliveryStatus {
  inHouse,
  deliveredToCustomer,
}

extension ShawlDeliveryStatusX on ShawlDeliveryStatus {
  String get label {
    switch (this) {
      case ShawlDeliveryStatus.inHouse:
        return 'In-house';
      case ShawlDeliveryStatus.deliveredToCustomer:
        return 'Delivered to Customer';
    }
  }
}

/// Shawl / Dupatta configuration including separate shawl photo and holding status.
class ShawlModel {
  final bool shawlIncluded;
  final String shawlFabric;
  final String shawlFabricType;
  final int shawlQuantity;
  final double shawlPrice;
  final String shawlPhoto;
  final ShawlDeliveryStatus deliveryStatus;
  final String notes;

  const ShawlModel({
    this.shawlIncluded = false,
    this.shawlFabric = '',
    this.shawlFabricType = '',
    this.shawlQuantity = 1,
    this.shawlPrice = 0,
    this.shawlPhoto = '',
    this.deliveryStatus = ShawlDeliveryStatus.inHouse,
    this.notes = '',
  });

  double get totalShawlCost => shawlIncluded ? shawlPrice : 0;

  ShawlModel copyWith({
    bool? shawlIncluded,
    String? shawlFabric,
    String? shawlFabricType,
    int? shawlQuantity,
    double? shawlPrice,
    String? shawlPhoto,
    ShawlDeliveryStatus? deliveryStatus,
    String? notes,
  }) {
    return ShawlModel(
      shawlIncluded: shawlIncluded ?? this.shawlIncluded,
      shawlFabric: shawlFabric ?? this.shawlFabric,
      shawlFabricType: shawlFabricType ?? this.shawlFabricType,
      shawlQuantity: shawlQuantity ?? this.shawlQuantity,
      shawlPrice: shawlPrice ?? this.shawlPrice,
      shawlPhoto: shawlPhoto ?? this.shawlPhoto,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      notes: notes ?? this.notes,
    );
  }
}
