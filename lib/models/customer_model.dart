import 'order_model.dart';

/// Represents a tailoring atelier customer and their profile preferences.
class CustomerModel {
  final String id;
  final String customerId;
  final String name;
  final String primaryContact;
  final String secondaryContact;
  final String whatsappNumber;
  final bool whatsappVerified;
  final String whatsappStatus;
  final String address;
  final String notes;
  final DateTime createdAt;
  final DateTime? latestOrderDate;
  final bool isActive;
  final String tailoringPreferences;
  final String liningPreferences;
  final String shawlPreferences;
  final FabricSource? preferredFabricSource;

  const CustomerModel({
    required this.id,
    required this.customerId,
    required this.name,
    required this.primaryContact,
    this.secondaryContact = '',
    this.whatsappNumber = '',
    this.whatsappVerified = false,
    this.whatsappStatus = 'Unverified',
    this.address = '',
    this.notes = '',
    required this.createdAt,
    this.latestOrderDate,
    this.isActive = true,
    this.tailoringPreferences = '',
    this.liningPreferences = '',
    this.shawlPreferences = '',
    this.preferredFabricSource,
  });

  CustomerModel copyWith({
    String? id,
    String? customerId,
    String? name,
    String? primaryContact,
    String? secondaryContact,
    String? whatsappNumber,
    bool? whatsappVerified,
    String? whatsappStatus,
    String? address,
    String? notes,
    DateTime? createdAt,
    DateTime? latestOrderDate,
    bool? isActive,
    String? tailoringPreferences,
    String? liningPreferences,
    String? shawlPreferences,
    FabricSource? preferredFabricSource,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      name: name ?? this.name,
      primaryContact: primaryContact ?? this.primaryContact,
      secondaryContact: secondaryContact ?? this.secondaryContact,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      whatsappVerified: whatsappVerified ?? this.whatsappVerified,
      whatsappStatus: whatsappStatus ?? this.whatsappStatus,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      latestOrderDate: latestOrderDate ?? this.latestOrderDate,
      isActive: isActive ?? this.isActive,
      tailoringPreferences: tailoringPreferences ?? this.tailoringPreferences,
      liningPreferences: liningPreferences ?? this.liningPreferences,
      shawlPreferences: shawlPreferences ?? this.shawlPreferences,
      preferredFabricSource:
          preferredFabricSource ?? this.preferredFabricSource,
    );
  }
}

