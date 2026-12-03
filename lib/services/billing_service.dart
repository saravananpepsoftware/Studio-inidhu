import 'package:flutter/foundation.dart';
import '../models/fabric_model.dart';
import '../models/garment_model.dart';
import '../models/lining_model.dart';
import '../models/order_model.dart';
import '../models/shawl_model.dart';
import '../utils/constants.dart';

/// Handles order billing math, settings preferences, and payment status derivation.
class BillingService extends ChangeNotifier {
  String _currencySymbol = '₹';
  double _defaultLiningPricePerMeter = AppConstants.defaultInHouseLiningPricePerMeter;
  double _defaultContrastPricePerMeter =
      AppConstants.defaultContrastLiningPricePerMeter;
  double _defaultTrialSwatchMeters = AppConstants.defaultTrialSwatchMeters;
  bool _lowStockAlertsEnabled = true;
  bool _readyOrderRemindersEnabled = true;
  String _atelierName = AppConstants.brandName;
  String _ownerName = AppConstants.defaultOwnerName;
  String _atelierPhone = '+91 44 2815 4900';
  String _atelierAddress = '42 Cathedral Road, Gopalapuram, Chennai 600086';

  String get currencySymbol => _currencySymbol;
  double get defaultLiningPricePerMeter => _defaultLiningPricePerMeter;
  double get defaultContrastPricePerMeter => _defaultContrastPricePerMeter;
  double get defaultTrialSwatchMeters => _defaultTrialSwatchMeters;
  bool get lowStockAlertsEnabled => _lowStockAlertsEnabled;
  bool get readyOrderRemindersEnabled => _readyOrderRemindersEnabled;
  String get atelierName => _atelierName;
  String get ownerName => _ownerName;
  String get atelierPhone => _atelierPhone;
  String get atelierAddress => _atelierAddress;

  void updateSettings({
    String? currencySymbol,
    double? defaultLiningPricePerMeter,
    double? defaultContrastPricePerMeter,
    double? defaultTrialSwatchMeters,
    bool? lowStockAlertsEnabled,
    bool? readyOrderRemindersEnabled,
    String? atelierName,
    String? ownerName,
    String? atelierPhone,
    String? atelierAddress,
  }) {
    _currencySymbol = currencySymbol ?? _currencySymbol;
    _defaultLiningPricePerMeter =
        defaultLiningPricePerMeter ?? _defaultLiningPricePerMeter;
    _defaultContrastPricePerMeter =
        defaultContrastPricePerMeter ?? _defaultContrastPricePerMeter;
    _defaultTrialSwatchMeters =
        defaultTrialSwatchMeters ?? _defaultTrialSwatchMeters;
    _lowStockAlertsEnabled =
        lowStockAlertsEnabled ?? _lowStockAlertsEnabled;
    _readyOrderRemindersEnabled =
        readyOrderRemindersEnabled ?? _readyOrderRemindersEnabled;
    _atelierName = atelierName ?? _atelierName;
    if (ownerName != null && ownerName.isNotEmpty) {
      _ownerName = ownerName;
    }
    _atelierPhone = atelierPhone ?? _atelierPhone;
    _atelierAddress = atelierAddress ?? _atelierAddress;
    notifyListeners();
  }

  /// Calculates full billing totals separated into Fabric, Garment Type, Style, Lining, Contrast, and Shawl.
  BillingModel calculateBilling({
    required FabricSource fabricSource,
    required List<SelectedFabricItem> selectedFabrics,
    required List<GarmentModel> garments,
    required LiningModel lining,
    required ShawlModel shawl,
    List<AdditionalChargeItem> additionalChargeItems = const [],
    double discount = 0,
    double amountPaid = 0,
    BillMode billMode = BillMode.fullBill,
    String notes = '',
  }) {
    final fabricCost = fabricSource == FabricSource.inHouse
        ? selectedFabrics.fold(0.0, (sum, item) => sum + item.totalCost)
        : 0.0;
    final garmentTypeCost =
        garments.fold(0.0, (sum, garment) => sum + garment.totalTypePrice);
    final styleCost =
        garments.fold(0.0, (sum, garment) => sum + garment.totalStylePrice);
    final garmentCost = garmentTypeCost + styleCost;
    final liningCost = lining.mainLiningCost;
    final contrastCost = lining.contrastLiningCost;
    final shawlCost = shawl.totalShawlCost;

    return BillingModel(
      fabricCost: fabricCost,
      garmentTypeCost: garmentTypeCost,
      styleCost: styleCost,
      garmentCost: garmentCost,
      liningCost: liningCost,
      contrastLiningCost: contrastCost,
      shawlCost: shawlCost,
      additionalChargeItems: additionalChargeItems,
      discount: discount < 0 ? 0 : discount,
      amountPaid: amountPaid < 0 ? 0 : amountPaid,
      billMode: billMode,
      notes: notes,
    );
  }

  PaymentStatus derivePaymentStatus(double totalAmount, double amountPaid) {
    if (totalAmount <= 0 && amountPaid <= 0) {
      return PaymentStatus.paid;
    }
    if (amountPaid <= 0.01) {
      return PaymentStatus.unpaid;
    }
    if (amountPaid + 0.01 >= totalAmount) {
      return PaymentStatus.paid;
    }
    return PaymentStatus.partiallyPaid;
  }
}

