/// Represents a custom-tailored garment item configured from the physical hard-copy catalogue.
class GarmentModel {
  final String id;
  final String category;
  final String styleName;
  final String styleNumber;
  final String styleDescription;
  final int quantity;
  final double fabricRequired;
  final double garmentTypePrice;
  final double price;
  final String neckNote;
  final String sleeveNote;
  final String pantType;
  final String tailorNotes;
  final String notes;

  const GarmentModel({
    required this.id,
    required this.category,
    required this.styleName,
    required this.styleNumber,
    this.styleDescription = '',
    required this.quantity,
    required this.fabricRequired,
    this.garmentTypePrice = 0,
    required this.price,
    this.neckNote = '',
    this.sleeveNote = '',
    this.pantType = '',
    this.tailorNotes = '',
    this.notes = '',
  });

  double get totalFabricRequired => fabricRequired * quantity;
  double get unitTotalPrice => garmentTypePrice + price;
  double get totalTypePrice => garmentTypePrice * quantity;
  double get totalStylePrice => price * quantity;
  double get totalPrice => unitTotalPrice * quantity;

  GarmentModel copyWith({
    String? id,
    String? category,
    String? styleName,
    String? styleNumber,
    String? styleDescription,
    int? quantity,
    double? fabricRequired,
    double? garmentTypePrice,
    double? price,
    String? neckNote,
    String? sleeveNote,
    String? pantType,
    String? tailorNotes,
    String? notes,
  }) {
    return GarmentModel(
      id: id ?? this.id,
      category: category ?? this.category,
      styleName: styleName ?? this.styleName,
      styleNumber: styleNumber ?? this.styleNumber,
      styleDescription: styleDescription ?? this.styleDescription,
      quantity: quantity ?? this.quantity,
      fabricRequired: fabricRequired ?? this.fabricRequired,
      garmentTypePrice: garmentTypePrice ?? this.garmentTypePrice,
      price: price ?? this.price,
      neckNote: neckNote ?? this.neckNote,
      sleeveNote: sleeveNote ?? this.sleeveNote,
      pantType: pantType ?? this.pantType,
      tailorNotes: tailorNotes ?? this.tailorNotes,
      notes: notes ?? this.notes,
    );
  }
}
