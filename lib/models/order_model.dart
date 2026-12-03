import 'customer_fabric_model.dart';
import 'fabric_model.dart';
import 'garment_model.dart';
import 'lining_model.dart';
import 'measurement_model.dart';
import 'shawl_model.dart';

/// Master tailor assigned to execute an order.
class MasterModel {
  final String id;
  final String name;
  final String specialty;
  final String phone;

  const MasterModel({
    required this.id,
    required this.name,
    this.specialty = 'All Custom Tailoring',
    this.phone = '',
  });
}

/// Whether fabrics are sourced from atelier inventory or brought by the customer.
enum FabricSource {
  inHouse,
  customerOwned,
}

extension FabricSourceX on FabricSource {
  String get label {
    switch (this) {
      case FabricSource.inHouse:
        return 'In-house Fabric';
      case FabricSource.customerOwned:
        return 'Customer-Owned Fabric';
    }
  }
}

/// Whether billing is processed as Part Bill (advance/partial) or Full Bill.
enum BillMode {
  partBill,
  fullBill,
}

extension BillModeX on BillMode {
  String get label {
    switch (this) {
      case BillMode.partBill:
        return 'Part Bill';
      case BillMode.fullBill:
        return 'Full Bill';
    }
  }
}

/// Lifecycle status of a tailoring order.
enum OrderStatus {
  draft,
  confirmed,
  inProgress,
  ready,
  delivered,
  cancelled,
}

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.draft:
        return 'Draft';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.inProgress:
        return 'In Progress';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Payment status for order billing.
enum PaymentStatus {
  unpaid,
  partiallyPaid,
  paid,
}

extension PaymentStatusX on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.unpaid:
        return 'Unpaid';
      case PaymentStatus.partiallyPaid:
        return 'Partially Paid';
      case PaymentStatus.paid:
        return 'Paid';
    }
  }
}

/// Tracks initial, consumed, remaining, shortage, additional fabric, and excess return to customer.
class FabricConsumptionSummary {
  final double initialAvailable;
  final double additionalFabricReceived;
  final double fabricConsumed;
  final bool returnExcessToCustomer;

  const FabricConsumptionSummary({
    required this.initialAvailable,
    this.additionalFabricReceived = 0,
    required this.fabricConsumed,
    this.returnExcessToCustomer = false,
  });

  double get totalAvailable => initialAvailable + additionalFabricReceived;
  double get remainingFabric {
    final rem = totalAvailable - fabricConsumed;
    return rem > 0 ? rem : 0;
  }

  double get shortage {
    final diff = fabricConsumed - totalAvailable;
    return diff > 0 ? diff : 0;
  }

  bool get isSufficient => shortage <= 0.001;

  FabricConsumptionSummary copyWith({
    double? initialAvailable,
    double? additionalFabricReceived,
    double? fabricConsumed,
    bool? returnExcessToCustomer,
  }) {
    return FabricConsumptionSummary(
      initialAvailable: initialAvailable ?? this.initialAvailable,
      additionalFabricReceived: additionalFabricReceived ?? this.additionalFabricReceived,
      fabricConsumed: fabricConsumed ?? this.fabricConsumed,
      returnExcessToCustomer:
          returnExcessToCustomer ?? this.returnExcessToCustomer,
    );
  }
}

/// Custom line-item charge such as embroidery, handwork, or express stitching.
class AdditionalChargeItem {
  final String id;
  final String label;
  final double amount;

  const AdditionalChargeItem({
    required this.id,
    required this.label,
    required this.amount,
  });
}

/// Billing breakdown separated into Fabric, Garment Type, Style, Lining, Contrast, Shawl, and Part/Full Bill mode.
class BillingModel {
  final double fabricCost;
  final double garmentTypeCost;
  final double styleCost;
  final double garmentCost;
  final double liningCost;
  final double contrastLiningCost;
  final double shawlCost;
  final List<AdditionalChargeItem> additionalChargeItems;
  final double discount;
  final double amountPaid;
  final BillMode billMode;
  final String notes;

  const BillingModel({
    this.fabricCost = 0,
    this.garmentTypeCost = 0,
    this.styleCost = 0,
    this.garmentCost = 0,
    this.liningCost = 0,
    this.contrastLiningCost = 0,
    this.shawlCost = 0,
    this.additionalChargeItems = const [],
    this.discount = 0,
    this.amountPaid = 0,
    this.billMode = BillMode.fullBill,
    this.notes = '',
  });

  double get effectiveGarmentCost =>
      (garmentTypeCost + styleCost) > 0 ? (garmentTypeCost + styleCost) : garmentCost;

  double get additionalCharges =>
      additionalChargeItems.fold(0.0, (sum, item) => sum + item.amount);

  double get subtotal =>
      fabricCost +
      effectiveGarmentCost +
      liningCost +
      contrastLiningCost +
      shawlCost +
      additionalCharges;

  double get totalAmount {
    final total = subtotal - discount;
    return total > 0 ? total : 0;
  }

  double get balanceDue {
    final due = totalAmount - amountPaid;
    return due > 0 ? due : 0;
  }

  BillingModel copyWith({
    double? fabricCost,
    double? garmentTypeCost,
    double? styleCost,
    double? garmentCost,
    double? liningCost,
    double? contrastLiningCost,
    double? shawlCost,
    List<AdditionalChargeItem>? additionalChargeItems,
    double? discount,
    double? amountPaid,
    BillMode? billMode,
    String? notes,
  }) {
    return BillingModel(
      fabricCost: fabricCost ?? this.fabricCost,
      garmentTypeCost: garmentTypeCost ?? this.garmentTypeCost,
      styleCost: styleCost ?? this.styleCost,
      garmentCost: garmentCost ?? this.garmentCost,
      liningCost: liningCost ?? this.liningCost,
      contrastLiningCost: contrastLiningCost ?? this.contrastLiningCost,
      shawlCost: shawlCost ?? this.shawlCost,
      additionalChargeItems: additionalChargeItems ?? this.additionalChargeItems,
      discount: discount ?? this.discount,
      amountPaid: amountPaid ?? this.amountPaid,
      billMode: billMode ?? this.billMode,
      notes: notes ?? this.notes,
    );
  }
}

/// Complete tailoring order linking customer, measurements, fabrics, garments, lining, shawl, master, and billing.
class OrderModel {
  final String id;
  final String orderId;
  final String customerId;
  final String customerName;
  final MeasurementModel? measurements;
  final FabricSource fabricSource;
  final List<SelectedFabricItem> selectedFabrics;
  final List<CustomerFabricModel> customerFabrics;
  final List<GarmentModel> garments;
  final LiningModel lining;
  final ShawlModel shawl;
  final FabricConsumptionSummary consumption;
  final BillingModel billing;
  final OrderStatus orderStatus;
  final PaymentStatus paymentStatus;
  final String assignedMaster;
  final DateTime orderDate;
  final DateTime? deliveryDate;
  final String notes;

  const OrderModel({
    required this.id,
    required this.orderId,
    required this.customerId,
    required this.customerName,
    this.measurements,
    required this.fabricSource,
    this.selectedFabrics = const [],
    this.customerFabrics = const [],
    this.garments = const [],
    this.lining = const LiningModel(),
    this.shawl = const ShawlModel(),
    required this.consumption,
    required this.billing,
    required this.orderStatus,
    required this.paymentStatus,
    this.assignedMaster = '',
    required this.orderDate,
    this.deliveryDate,
    this.notes = '',
  });

  String get garmentSummary {
    if (garments.isEmpty) return 'Custom Order';
    return garments.map((g) => '${g.quantity}× ${g.category}').join(', ');
  }

  OrderModel copyWith({
    String? id,
    String? orderId,
    String? customerId,
    String? customerName,
    MeasurementModel? measurements,
    FabricSource? fabricSource,
    List<SelectedFabricItem>? selectedFabrics,
    List<CustomerFabricModel>? customerFabrics,
    List<GarmentModel>? garments,
    LiningModel? lining,
    ShawlModel? shawl,
    FabricConsumptionSummary? consumption,
    BillingModel? billing,
    OrderStatus? orderStatus,
    PaymentStatus? paymentStatus,
    String? assignedMaster,
    DateTime? orderDate,
    DateTime? deliveryDate,
    String? notes,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      measurements: measurements ?? this.measurements,
      fabricSource: fabricSource ?? this.fabricSource,
      selectedFabrics: selectedFabrics ?? this.selectedFabrics,
      customerFabrics: customerFabrics ?? this.customerFabrics,
      garments: garments ?? this.garments,
      lining: lining ?? this.lining,
      shawl: shawl ?? this.shawl,
      consumption: consumption ?? this.consumption,
      billing: billing ?? this.billing,
      orderStatus: orderStatus ?? this.orderStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      assignedMaster: assignedMaster ?? this.assignedMaster,
      orderDate: orderDate ?? this.orderDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      notes: notes ?? this.notes,
    );
  }
}
