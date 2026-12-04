import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/customer_fabric_model.dart';
import '../models/customer_model.dart';
import '../models/fabric_model.dart';
import '../models/garment_model.dart';
import '../models/lining_model.dart';
import '../models/measurement_model.dart';
import '../models/order_model.dart';
import '../models/shawl_model.dart';
import '../services/billing_service.dart';
import '../services/customer_service.dart';
import '../services/fabric_service.dart';
import '../services/measurement_service.dart';
import '../services/order_service.dart';

/// Pure-Dart JSON serializer preserving all Studio Inidhu repositories across reloads.
class AtelierStateSerializer {
  static String encode({
    required CustomerService customerService,
    required MeasurementService measurementService,
    required FabricService fabricService,
    required OrderService orderService,
    required BillingService billingService,
    required List<MasterModel> masters,
  }) {
    final payload = <String, dynamic>{
      'version': 1,
      'customers': customerService.customers.map(_customerToMap).toList(),
      'measurements':
          measurementService.allRecords.map(_measurementToMap).toList(),
      'customerFabrics': measurementService.allCustomerFabrics
          .map(_customerFabricToMap)
          .toList(),
      'fabrics': fabricService.fabrics.map(_fabricToMap).toList(),
      'swatches': fabricService.swatches.map(_swatchToMap).toList(),
      'orders': orderService.orders.map(_orderToMap).toList(),
      'masters': masters
          .map(
            (m) => {
              'id': m.id,
              'name': m.name,
              'specialty': m.specialty,
              'phone': m.phone,
            },
          )
          .toList(),
      'settings': {
        'currencySymbol': billingService.currencySymbol,
        'defaultLiningPricePerMeter': billingService.defaultLiningPricePerMeter,
        'defaultContrastPricePerMeter':
            billingService.defaultContrastPricePerMeter,
        'defaultTrialSwatchMeters': billingService.defaultTrialSwatchMeters,
        'lowStockAlertsEnabled': billingService.lowStockAlertsEnabled,
        'readyOrderRemindersEnabled': billingService.readyOrderRemindersEnabled,
        'atelierName': billingService.atelierName,
        'ownerName': billingService.ownerName,
        'atelierPhone': billingService.atelierPhone,
        'atelierAddress': billingService.atelierAddress,
      },
    };
    return jsonEncode(payload);
  }

  static void decodeInto({
    required String rawJson,
    required CustomerService customerService,
    required MeasurementService measurementService,
    required FabricService fabricService,
    required OrderService orderService,
    required BillingService billingService,
    required List<MasterModel> mastersTarget,
  }) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) return;

    final customers = _mapList(decoded['customers'], _customerFromMap);
    final measurements =
        _mapList(decoded['measurements'], _measurementFromMap);
    final customerFabrics =
        _mapList(decoded['customerFabrics'], _customerFabricFromMap);
    final fabrics = _mapList(decoded['fabrics'], _fabricFromMap);
    final swatches = _mapList(decoded['swatches'], _swatchFromMap);
    final orders = _mapList(decoded['orders'], _orderFromMap);
    final masters = _mapList(
      decoded['masters'],
      (m) => MasterModel(
        id: _str(m['id']),
        name: _str(m['name']),
        specialty: _str(m['specialty'], fallback: 'All Custom Tailoring'),
        phone: _str(m['phone']),
      ),
    );

    customerService.replaceAll(customers, notify: false);
    measurementService.replaceAll(
      records: measurements,
      customerFabrics: customerFabrics,
      notify: false,
    );
    fabricService.replaceAll(
      fabrics: fabrics,
      swatches: swatches,
      notify: false,
    );
    orderService.replaceAll(orders, notify: false);
    mastersTarget
      ..clear()
      ..addAll(masters);

    final settings = decoded['settings'];
    if (settings is Map<String, dynamic>) {
      billingService.updateSettings(
        currencySymbol: settings['currencySymbol'] as String?,
        defaultLiningPricePerMeter:
            _optDouble(settings['defaultLiningPricePerMeter']),
        defaultContrastPricePerMeter:
            _optDouble(settings['defaultContrastPricePerMeter']),
        defaultTrialSwatchMeters:
            _optDouble(settings['defaultTrialSwatchMeters']),
        lowStockAlertsEnabled: settings['lowStockAlertsEnabled'] as bool?,
        readyOrderRemindersEnabled:
            settings['readyOrderRemindersEnabled'] as bool?,
        atelierName: settings['atelierName'] as String?,
        ownerName: settings['ownerName'] as String?,
        atelierPhone: settings['atelierPhone'] as String?,
        atelierAddress: settings['atelierAddress'] as String?,
      );
    }
  }

  static List<T> _mapList<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) builder,
  ) {
    if (raw is! List) return const [];
    final out = <T>[];
    for (final item in raw) {
      if (item is Map<String, dynamic>) {
        out.add(builder(item));
      } else if (item is Map) {
        out.add(builder(Map<String, dynamic>.from(item)));
      }
    }
    return out;
  }

  static String _str(dynamic v, {String fallback = ''}) =>
      v is String ? v : fallback;

  static double _dbl(dynamic v, {double fallback = 0}) =>
      v is num ? v.toDouble() : fallback;

  static double? _optDouble(dynamic v) => v is num ? v.toDouble() : null;

  static int _int(dynamic v, {int fallback = 0}) =>
      v is num ? v.toInt() : fallback;

  static bool _bool(dynamic v, {bool fallback = false}) =>
      v is bool ? v : fallback;

  static DateTime _date(dynamic v, {DateTime? fallback}) {
    if (v is String) {
      final parsed = DateTime.tryParse(v);
      if (parsed != null) return parsed;
    }
    return fallback ?? DateTime.now();
  }

  static DateTime? _optDate(dynamic v) {
    if (v is String && v.isNotEmpty) return DateTime.tryParse(v);
    return null;
  }

  static T _enumByName<T extends Enum>(
    List<T> values,
    dynamic raw,
    T fallback,
  ) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return fallback;
  }

  static Map<String, String> _strMap(dynamic raw) {
    if (raw is! Map) return const {};
    return {
      for (final e in raw.entries) e.key.toString(): e.value.toString(),
    };
  }

  static Map<String, dynamic> _customerToMap(CustomerModel c) => {
        'id': c.id,
        'customerId': c.customerId,
        'name': c.name,
        'primaryContact': c.primaryContact,
        'secondaryContact': c.secondaryContact,
        'whatsappNumber': c.whatsappNumber,
        'whatsappVerified': c.whatsappVerified,
        'whatsappStatus': c.whatsappStatus,
        'address': c.address,
        'notes': c.notes,
        'createdAt': c.createdAt.toIso8601String(),
        'latestOrderDate': c.latestOrderDate?.toIso8601String(),
        'isActive': c.isActive,
        'tailoringPreferences': c.tailoringPreferences,
        'liningPreferences': c.liningPreferences,
        'shawlPreferences': c.shawlPreferences,
        'preferredFabricSource': c.preferredFabricSource?.name,
      };

  static CustomerModel _customerFromMap(Map<String, dynamic> m) =>
      CustomerModel(
        id: _str(m['id']),
        customerId: _str(m['customerId']),
        name: _str(m['name']),
        primaryContact: _str(m['primaryContact']),
        secondaryContact: _str(m['secondaryContact']),
        whatsappNumber: _str(m['whatsappNumber']),
        whatsappVerified: _bool(m['whatsappVerified']),
        whatsappStatus: _str(m['whatsappStatus'], fallback: 'Unverified'),
        address: _str(m['address']),
        notes: _str(m['notes']),
        createdAt: _date(m['createdAt']),
        latestOrderDate: _optDate(m['latestOrderDate']),
        isActive: _bool(m['isActive'], fallback: true),
        tailoringPreferences: _str(m['tailoringPreferences']),
        liningPreferences: _str(m['liningPreferences']),
        shawlPreferences: _str(m['shawlPreferences']),
        preferredFabricSource: m['preferredFabricSource'] is String
            ? _enumByName(
                FabricSource.values,
                m['preferredFabricSource'],
                FabricSource.inHouse,
              )
            : null,
      );

  static Map<String, dynamic> _measurementToMap(MeasurementModel r) => {
        'id': r.id,
        'recordId': r.recordId,
        'customerId': r.customerId,
        'trialTopSize': r.trialTopSize,
        'trialBottomSize': r.trialBottomSize,
        'top': {
          ...r.topMeasurements.toMap(),
          'fieldNotes': r.topMeasurements.fieldNotes,
        },
        'bottom': {
          'pantLength': r.bottomMeasurements.pantLength,
          'elasticMeasurement': r.bottomMeasurements.elasticMeasurement,
          'customFields': [
            for (final cf in r.bottomMeasurements.customFields)
              {'label': cf.label, 'value': cf.value, 'note': cf.note},
          ],
          'fieldNotes': r.bottomMeasurements.fieldNotes,
        },
        'firstCreatedDate': r.firstCreatedDate.toIso8601String(),
        'measurementDate': r.measurementDate.toIso8601String(),
        'notes': r.notes,
        'isStandard': r.isStandard,
        'isEdited': r.isEdited,
        'editedFields': r.editedFields.toList(),
        'label': r.label,
      };

  static MeasurementModel _measurementFromMap(Map<String, dynamic> m) {
    final topRaw = m['top'] is Map
        ? Map<String, dynamic>.from(m['top'] as Map)
        : <String, dynamic>{};
    final topValues = <String, double>{};
    for (final spec in TopMeasurements.specs) {
      topValues[spec.key] = _dbl(topRaw[spec.key]);
    }
    final top = TopMeasurements.fromMap(
      topValues,
      fieldNotes: _strMap(topRaw['fieldNotes']),
    );

    final bottomRaw = m['bottom'] is Map
        ? Map<String, dynamic>.from(m['bottom'] as Map)
        : <String, dynamic>{};
    final customFields = _mapList(
      bottomRaw['customFields'],
      (cf) => CustomMeasurementField(
        label: _str(cf['label']),
        value: _dbl(cf['value']),
        note: _str(cf['note']),
      ),
    );
    final bottom = BottomMeasurements(
      pantLength: _dbl(bottomRaw['pantLength']),
      elasticMeasurement: _dbl(bottomRaw['elasticMeasurement']),
      customFields: customFields,
      fieldNotes: _strMap(bottomRaw['fieldNotes']),
    );

    final editedRaw = m['editedFields'];
    final editedSet = editedRaw is List
        ? editedRaw.map((e) => e.toString()).toSet()
        : <String>{};

    final measDate = _date(m['measurementDate']);
    return MeasurementModel(
      id: _str(m['id']),
      recordId: _str(m['recordId']),
      customerId: _str(m['customerId']),
      trialTopSize: _str(m['trialTopSize'], fallback: 'M'),
      trialBottomSize: _str(m['trialBottomSize'], fallback: 'M'),
      topMeasurements: top,
      bottomMeasurements: bottom,
      firstCreatedDate: _optDate(m['firstCreatedDate']) ?? measDate,
      measurementDate: measDate,
      notes: _str(m['notes']),
      isStandard: _bool(m['isStandard'], fallback: true),
      isEdited: _bool(m['isEdited']),
      editedFields: editedSet,
      label: _str(m['label'], fallback: 'Initial Measurement'),
    );
  }

  static Map<String, dynamic> _customerFabricToMap(CustomerFabricModel cf) => {
        'id': cf.id,
        'customerId': cf.customerId,
        'topFabricImage': cf.topFabricImage,
        'bottomFabricImage': cf.bottomFabricImage,
        'shawlFabricImage': cf.shawlFabricImage,
        'fabricDescription': cf.fabricDescription,
        'fabricType': cf.fabricType,
        'topLength': cf.topLength,
        'topWidth': cf.topWidth,
        'bottomLength': cf.bottomLength,
        'bottomWidth': cf.bottomWidth,
        'shawlLength': cf.shawlLength,
        'shawlWidth': cf.shawlWidth,
        'liningAvailable': cf.liningAvailable,
        'liningQuantity': cf.liningQuantity,
        'pantLiningAvailable': cf.pantLiningAvailable,
        'pantLiningQuantity': cf.pantLiningQuantity,
        'neckDesign': cf.neckDesign,
        'sleeveDesign': cf.sleeveDesign,
        'pantType': cf.pantType,
        'styleNote': cf.styleNote,
        'forTailorNotes': cf.forTailorNotes,
        'notes': cf.notes,
        'recordedAt': cf.recordedAt?.toIso8601String(),
      };

  static CustomerFabricModel _customerFabricFromMap(Map<String, dynamic> m) =>
      CustomerFabricModel(
        id: _str(m['id']),
        customerId: _str(m['customerId']),
        topFabricImage: _str(m['topFabricImage']),
        bottomFabricImage: _str(m['bottomFabricImage']),
        shawlFabricImage: _str(m['shawlFabricImage']),
        fabricDescription: _str(m['fabricDescription']),
        fabricType: _str(m['fabricType'], fallback: 'Cotton Silk'),
        topLength: _dbl(m['topLength']),
        topWidth: _dbl(m['topWidth'], fallback: 44),
        bottomLength: _dbl(m['bottomLength']),
        bottomWidth: _dbl(m['bottomWidth'], fallback: 44),
        shawlLength: _dbl(m['shawlLength']),
        shawlWidth: _dbl(m['shawlWidth'], fallback: 44),
        liningAvailable: _bool(m['liningAvailable']),
        liningQuantity: _dbl(m['liningQuantity']),
        pantLiningAvailable: _bool(m['pantLiningAvailable']),
        pantLiningQuantity: _dbl(m['pantLiningQuantity']),
        neckDesign: _str(m['neckDesign']),
        sleeveDesign: _str(m['sleeveDesign']),
        pantType: _str(m['pantType']),
        styleNote: _str(m['styleNote']),
        forTailorNotes: _str(m['forTailorNotes']),
        notes: _str(m['notes']),
        recordedAt: _optDate(m['recordedAt']),
      );

  static Map<String, dynamic> _fabricToMap(FabricModel f) => {
        'id': f.id,
        'fabricName': f.fabricName,
        'fabricCode': f.fabricCode,
        'category': f.category,
        'image': f.image,
        'length': f.length,
        'width': f.width,
        'pricePerMeter': f.pricePerMeter,
        'stockQuantity': f.stockQuantity,
        'qrCode': f.qrCode,
        'liningAvailable': f.liningAvailable,
        'description': f.description,
        'primaryColor': f.primaryColor.toARGB32(),
        'accentColor': f.accentColor.toARGB32(),
        'patternType': f.patternType.name,
      };

  static FabricModel _fabricFromMap(Map<String, dynamic> m) => FabricModel(
        id: _str(m['id']),
        fabricName: _str(m['fabricName']),
        fabricCode: _str(m['fabricCode']),
        category: _str(m['category'], fallback: 'Running Fabrics'),
        image: _str(m['image']),
        length: _dbl(m['length']),
        width: _dbl(m['width'], fallback: 44),
        pricePerMeter: _dbl(m['pricePerMeter']),
        stockQuantity: _dbl(m['stockQuantity']),
        qrCode: _str(m['qrCode']),
        liningAvailable: _bool(m['liningAvailable']),
        description: _str(m['description']),
        primaryColor: Color(_int(m['primaryColor'], fallback: 0xFF6A1B9A)),
        accentColor: Color(_int(m['accentColor'], fallback: 0xFFBA68C8)),
        patternType: _enumByName(
          FabricPatternType.values,
          m['patternType'],
          FabricPatternType.linenWeave,
        ),
      );

  static Map<String, dynamic> _swatchToMap(FabricSwatchModel s) => {
        'id': s.id,
        'fabricId': s.fabricId,
        'fabricName': s.fabricName,
        'fabricCode': s.fabricCode,
        'customerId': s.customerId,
        'customerName': s.customerName,
        'trialLengthMeters': s.trialLengthMeters,
        'status': s.status.name,
        'issuedDate': s.issuedDate.toIso8601String(),
        'notes': s.notes,
      };

  static FabricSwatchModel _swatchFromMap(Map<String, dynamic> m) =>
      FabricSwatchModel(
        id: _str(m['id']),
        fabricId: _str(m['fabricId']),
        fabricName: _str(m['fabricName']),
        fabricCode: _str(m['fabricCode']),
        customerId: _str(m['customerId']),
        customerName: _str(m['customerName']),
        trialLengthMeters: _dbl(m['trialLengthMeters'], fallback: 1.0),
        status: _enumByName(
          SwatchStatus.values,
          m['status'],
          SwatchStatus.givenToCustomer,
        ),
        issuedDate: _date(m['issuedDate']),
        notes: _str(m['notes']),
      );

  static Map<String, dynamic> _garmentToMap(GarmentModel g) => {
        'id': g.id,
        'category': g.category,
        'styleName': g.styleName,
        'styleNumber': g.styleNumber,
        'styleDescription': g.styleDescription,
        'quantity': g.quantity,
        'fabricRequired': g.fabricRequired,
        'garmentTypePrice': g.garmentTypePrice,
        'price': g.price,
        'neckNote': g.neckNote,
        'sleeveNote': g.sleeveNote,
        'pantType': g.pantType,
        'tailorNotes': g.tailorNotes,
        'notes': g.notes,
      };

  static GarmentModel _garmentFromMap(Map<String, dynamic> m) => GarmentModel(
        id: _str(m['id']),
        category: _str(m['category'], fallback: 'Kurti'),
        styleName: _str(m['styleName']),
        styleNumber: _str(m['styleNumber']),
        styleDescription: _str(m['styleDescription']),
        quantity: _int(m['quantity'], fallback: 1),
        fabricRequired: _dbl(m['fabricRequired']),
        garmentTypePrice: _dbl(m['garmentTypePrice']),
        price: _dbl(m['price']),
        neckNote: _str(m['neckNote']),
        sleeveNote: _str(m['sleeveNote']),
        pantType: _str(m['pantType']),
        tailorNotes: _str(m['tailorNotes']),
        notes: _str(m['notes']),
      );

  static Map<String, dynamic> _orderToMap(OrderModel o) => {
        'id': o.id,
        'orderId': o.orderId,
        'customerId': o.customerId,
        'customerName': o.customerName,
        'measurements':
            o.measurements == null ? null : _measurementToMap(o.measurements!),
        'fabricSource': o.fabricSource.name,
        'selectedFabrics': [
          for (final sf in o.selectedFabrics)
            {
              'fabric': _fabricToMap(sf.fabric),
              'quantityMeters': sf.quantityMeters,
              'topQuantityMeters': sf.topQuantityMeters,
              'bottomQuantityMeters': sf.bottomQuantityMeters,
              'additionalQuantityMeters': sf.additionalQuantityMeters,
              'notes': sf.notes,
            },
        ],
        'customerFabrics': o.customerFabrics.map(_customerFabricToMap).toList(),
        'garments': o.garments.map(_garmentToMap).toList(),
        'lining': {
          'liningRequired': o.lining.liningRequired,
          'liningSource': o.lining.liningSource.name,
          'liningFabricType': o.lining.liningFabricType,
          'liningQuantity': o.lining.liningQuantity,
          'requiredLiningQuantity': o.lining.requiredLiningQuantity,
          'pantLiningRequired': o.lining.pantLiningRequired,
          'pantLiningQuantity': o.lining.pantLiningQuantity,
          'requiredPantLiningQuantity': o.lining.requiredPantLiningQuantity,
          'pricePerMeter': o.lining.pricePerMeter,
          'allowPartBilling': o.lining.allowPartBilling,
          'partBilledLiningMeters': o.lining.partBilledLiningMeters,
          'contrastLining': o.lining.contrastLining,
          'contrastLiningType': o.lining.contrastLiningType,
          'contrastLiningQuantity': o.lining.contrastLiningQuantity,
          'contrastPricePerMeter': o.lining.contrastPricePerMeter,
          'contrastNotes': o.lining.contrastNotes,
          'price': o.lining.price,
          'notes': o.lining.notes,
        },
        'shawl': {
          'shawlIncluded': o.shawl.shawlIncluded,
          'shawlFabric': o.shawl.shawlFabric,
          'shawlFabricType': o.shawl.shawlFabricType,
          'shawlQuantity': o.shawl.shawlQuantity,
          'shawlPrice': o.shawl.shawlPrice,
          'shawlPhoto': o.shawl.shawlPhoto,
          'deliveryStatus': o.shawl.deliveryStatus.name,
          'notes': o.shawl.notes,
        },
        'consumption': {
          'initialAvailable': o.consumption.initialAvailable,
          'additionalFabricReceived': o.consumption.additionalFabricReceived,
          'fabricConsumed': o.consumption.fabricConsumed,
          'returnExcessToCustomer': o.consumption.returnExcessToCustomer,
        },
        'billing': {
          'fabricCost': o.billing.fabricCost,
          'garmentTypeCost': o.billing.garmentTypeCost,
          'styleCost': o.billing.styleCost,
          'garmentCost': o.billing.garmentCost,
          'liningCost': o.billing.liningCost,
          'contrastLiningCost': o.billing.contrastLiningCost,
          'shawlCost': o.billing.shawlCost,
          'additionalChargeItems': [
            for (final item in o.billing.additionalChargeItems)
              {'id': item.id, 'label': item.label, 'amount': item.amount},
          ],
          'discount': o.billing.discount,
          'amountPaid': o.billing.amountPaid,
          'billMode': o.billing.billMode.name,
          'notes': o.billing.notes,
        },
        'orderStatus': o.orderStatus.name,
        'paymentStatus': o.paymentStatus.name,
        'assignedMaster': o.assignedMaster,
        'orderDate': o.orderDate.toIso8601String(),
        'deliveryDate': o.deliveryDate?.toIso8601String(),
        'notes': o.notes,
      };

  static OrderModel _orderFromMap(Map<String, dynamic> m) {
    final measRaw = m['measurements'];
    final meas = measRaw is Map
        ? _measurementFromMap(Map<String, dynamic>.from(measRaw))
        : null;

    final selectedFabrics = _mapList(
      m['selectedFabrics'],
      (sf) => SelectedFabricItem(
        fabric: _fabricFromMap(
          sf['fabric'] is Map
              ? Map<String, dynamic>.from(sf['fabric'] as Map)
              : <String, dynamic>{},
        ),
        quantityMeters: _dbl(sf['quantityMeters']),
        topQuantityMeters: _dbl(sf['topQuantityMeters']),
        bottomQuantityMeters: _dbl(sf['bottomQuantityMeters']),
        additionalQuantityMeters: _dbl(sf['additionalQuantityMeters']),
        notes: _str(sf['notes']),
      ),
    );

    final liningRaw = m['lining'] is Map
        ? Map<String, dynamic>.from(m['lining'] as Map)
        : <String, dynamic>{};
    final lining = LiningModel(
      liningRequired: _bool(liningRaw['liningRequired']),
      liningSource: _enumByName(
        LiningSource.values,
        liningRaw['liningSource'],
        LiningSource.none,
      ),
      liningFabricType: _str(liningRaw['liningFabricType']),
      liningQuantity: _dbl(liningRaw['liningQuantity']),
      requiredLiningQuantity: _dbl(liningRaw['requiredLiningQuantity']),
      pantLiningRequired: _bool(liningRaw['pantLiningRequired']),
      pantLiningQuantity: _dbl(liningRaw['pantLiningQuantity']),
      requiredPantLiningQuantity: _dbl(liningRaw['requiredPantLiningQuantity']),
      pricePerMeter: _dbl(liningRaw['pricePerMeter'], fallback: 120),
      allowPartBilling: _bool(liningRaw['allowPartBilling']),
      partBilledLiningMeters: _dbl(liningRaw['partBilledLiningMeters']),
      contrastLining: _bool(liningRaw['contrastLining']),
      contrastLiningType: _str(liningRaw['contrastLiningType']),
      contrastLiningQuantity: _dbl(liningRaw['contrastLiningQuantity']),
      contrastPricePerMeter:
          _dbl(liningRaw['contrastPricePerMeter'], fallback: 160),
      contrastNotes: _str(liningRaw['contrastNotes']),
      price: _dbl(liningRaw['price']),
      notes: _str(liningRaw['notes']),
    );

    final shawlRaw = m['shawl'] is Map
        ? Map<String, dynamic>.from(m['shawl'] as Map)
        : <String, dynamic>{};
    final shawl = ShawlModel(
      shawlIncluded: _bool(shawlRaw['shawlIncluded']),
      shawlFabric: _str(shawlRaw['shawlFabric']),
      shawlFabricType: _str(shawlRaw['shawlFabricType']),
      shawlQuantity: _int(shawlRaw['shawlQuantity'], fallback: 1),
      shawlPrice: _dbl(shawlRaw['shawlPrice']),
      shawlPhoto: _str(shawlRaw['shawlPhoto']),
      deliveryStatus: _enumByName(
        ShawlDeliveryStatus.values,
        shawlRaw['deliveryStatus'],
        ShawlDeliveryStatus.inHouse,
      ),
      notes: _str(shawlRaw['notes']),
    );

    final consRaw = m['consumption'] is Map
        ? Map<String, dynamic>.from(m['consumption'] as Map)
        : <String, dynamic>{};
    final consumption = FabricConsumptionSummary(
      initialAvailable: _dbl(consRaw['initialAvailable']),
      additionalFabricReceived: _dbl(consRaw['additionalFabricReceived']),
      fabricConsumed: _dbl(consRaw['fabricConsumed']),
      returnExcessToCustomer: _bool(consRaw['returnExcessToCustomer']),
    );

    final billRaw = m['billing'] is Map
        ? Map<String, dynamic>.from(m['billing'] as Map)
        : <String, dynamic>{};
    final additionalCharges = _mapList(
      billRaw['additionalChargeItems'],
      (item) => AdditionalChargeItem(
        id: _str(item['id']),
        label: _str(item['label']),
        amount: _dbl(item['amount']),
      ),
    );
    final billing = BillingModel(
      fabricCost: _dbl(billRaw['fabricCost']),
      garmentTypeCost: _dbl(billRaw['garmentTypeCost']),
      styleCost: _dbl(billRaw['styleCost']),
      garmentCost: _dbl(billRaw['garmentCost']),
      liningCost: _dbl(billRaw['liningCost']),
      contrastLiningCost: _dbl(billRaw['contrastLiningCost']),
      shawlCost: _dbl(billRaw['shawlCost']),
      additionalChargeItems: additionalCharges,
      discount: _dbl(billRaw['discount']),
      amountPaid: _dbl(billRaw['amountPaid']),
      billMode: _enumByName(
        BillMode.values,
        billRaw['billMode'],
        BillMode.fullBill,
      ),
      notes: _str(billRaw['notes']),
    );

    return OrderModel(
      id: _str(m['id']),
      orderId: _str(m['orderId']),
      customerId: _str(m['customerId']),
      customerName: _str(m['customerName']),
      measurements: meas,
      fabricSource: _enumByName(
        FabricSource.values,
        m['fabricSource'],
        FabricSource.inHouse,
      ),
      selectedFabrics: selectedFabrics,
      customerFabrics: _mapList(m['customerFabrics'], _customerFabricFromMap),
      garments: _mapList(m['garments'], _garmentFromMap),
      lining: lining,
      shawl: shawl,
      consumption: consumption,
      billing: billing,
      orderStatus: _enumByName(
        OrderStatus.values,
        m['orderStatus'],
        OrderStatus.draft,
      ),
      paymentStatus: _enumByName(
        PaymentStatus.values,
        m['paymentStatus'],
        PaymentStatus.unpaid,
      ),
      assignedMaster: _str(m['assignedMaster']),
      orderDate: _date(m['orderDate']),
      deliveryDate: _optDate(m['deliveryDate']),
      notes: _str(m['notes']),
    );
  }
}

