/// Represents customer-owned fabric including separate Top, Bottom (Pant), and Shawl photos,
/// separate meter measurements, lining details (top & pant), and tailor/design annotations.
class CustomerFabricModel {
  final String id;
  final String customerId;
  final String topFabricImage;
  final String bottomFabricImage;
  final String shawlFabricImage;
  final String fabricDescription;
  final String fabricType;
  final double topLength;
  final double topWidth;
  final double bottomLength;
  final double bottomWidth;
  final double shawlLength;
  final double shawlWidth;
  final bool liningAvailable;
  final double liningQuantity;
  final bool pantLiningAvailable;
  final double pantLiningQuantity;
  final String neckDesign;
  final String sleeveDesign;
  final String pantType;
  final String styleNote;
  final String forTailorNotes;
  final String notes;
  final DateTime? recordedAt;

  const CustomerFabricModel({
    required this.id,
    required this.customerId,
    this.topFabricImage = '',
    this.bottomFabricImage = '',
    this.shawlFabricImage = '',
    required this.fabricDescription,
    this.fabricType = 'Cotton Silk',
    required this.topLength,
    required this.topWidth,
    required this.bottomLength,
    required this.bottomWidth,
    this.shawlLength = 0,
    this.shawlWidth = 44,
    this.liningAvailable = false,
    this.liningQuantity = 0,
    this.pantLiningAvailable = false,
    this.pantLiningQuantity = 0,
    this.neckDesign = '',
    this.sleeveDesign = '',
    this.pantType = '',
    this.styleNote = '',
    this.forTailorNotes = '',
    this.notes = '',
    this.recordedAt,
  });

  double get totalFabricMeters => topLength + bottomLength + shawlLength;
  double get totalCustomerLiningMeters =>
      (liningAvailable ? liningQuantity : 0) +
      (pantLiningAvailable ? pantLiningQuantity : 0);

  CustomerFabricModel copyWith({
    String? id,
    String? customerId,
    String? topFabricImage,
    String? bottomFabricImage,
    String? shawlFabricImage,
    String? fabricDescription,
    String? fabricType,
    double? topLength,
    double? topWidth,
    double? bottomLength,
    double? bottomWidth,
    double? shawlLength,
    double? shawlWidth,
    bool? liningAvailable,
    double? liningQuantity,
    bool? pantLiningAvailable,
    double? pantLiningQuantity,
    String? neckDesign,
    String? sleeveDesign,
    String? pantType,
    String? styleNote,
    String? forTailorNotes,
    String? notes,
    DateTime? recordedAt,
  }) {
    return CustomerFabricModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      topFabricImage: topFabricImage ?? this.topFabricImage,
      bottomFabricImage: bottomFabricImage ?? this.bottomFabricImage,
      shawlFabricImage: shawlFabricImage ?? this.shawlFabricImage,
      fabricDescription: fabricDescription ?? this.fabricDescription,
      fabricType: fabricType ?? this.fabricType,
      topLength: topLength ?? this.topLength,
      topWidth: topWidth ?? this.topWidth,
      bottomLength: bottomLength ?? this.bottomLength,
      bottomWidth: bottomWidth ?? this.bottomWidth,
      shawlLength: shawlLength ?? this.shawlLength,
      shawlWidth: shawlWidth ?? this.shawlWidth,
      liningAvailable: liningAvailable ?? this.liningAvailable,
      liningQuantity: liningQuantity ?? this.liningQuantity,
      pantLiningAvailable: pantLiningAvailable ?? this.pantLiningAvailable,
      pantLiningQuantity: pantLiningQuantity ?? this.pantLiningQuantity,
      neckDesign: neckDesign ?? this.neckDesign,
      sleeveDesign: sleeveDesign ?? this.sleeveDesign,
      pantType: pantType ?? this.pantType,
      styleNote: styleNote ?? this.styleNote,
      forTailorNotes: forTailorNotes ?? this.forTailorNotes,
      notes: notes ?? this.notes,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }
}
