import 'package:flutter/foundation.dart';
import '../data/size_templates.dart';
import '../models/customer_fabric_model.dart';
import '../models/measurement_model.dart';

/// Represents a single field comparison between two measurement records.
class MeasurementDiffItem {
  final String label;
  final String section;
  final double previousValue;
  final double currentValue;

  const MeasurementDiffItem({
    required this.label,
    required this.section,
    required this.previousValue,
    required this.currentValue,
  });

  double get delta => currentValue - previousValue;
  bool get hasChanged => delta.abs() > 0.001;
}

/// Manages versioned customer measurement records, trial size templates, and customer fabric inventory.
class MeasurementService extends ChangeNotifier {
  MeasurementService();

  final List<MeasurementModel> _records = [];
  final List<CustomerFabricModel> _customerFabrics = [];

  List<MeasurementModel> get allRecords => List.unmodifiable(_records);
  List<CustomerFabricModel> get allCustomerFabrics =>
      List.unmodifiable(_customerFabrics);

  void clear() {
    _records.clear();
    _customerFabrics.clear();
    notifyListeners();
  }

  void replaceAll({
    required List<MeasurementModel> records,
    required List<CustomerFabricModel> customerFabrics,
    bool notify = true,
  }) {
    _records
      ..clear()
      ..addAll(records);
    _customerFabrics
      ..clear()
      ..addAll(customerFabrics);
    if (notify) notifyListeners();
  }

  TopMeasurements topTemplateForSize(String trialSize) =>
      SizeTemplates.topForSize(trialSize);

  BottomMeasurements bottomTemplateForSize(String trialSize) =>
      SizeTemplates.bottomForSize(trialSize);

  /// Returns all historical measurement records for a customer, newest first.
  List<MeasurementModel> recordsForCustomer(String customerId) {
    final list = _records
        .where((r) => r.customerId.toUpperCase() == customerId.toUpperCase())
        .toList()
      ..sort((a, b) => b.measurementDate.compareTo(a.measurementDate));
    return list;
  }

  /// Returns the active standard (or latest) measurement record for a customer.
  MeasurementModel? latestForCustomer(String customerId) {
    final list = recordsForCustomer(customerId);
    if (list.isEmpty) return null;
    try {
      return list.firstWhere((r) => r.isStandard);
    } catch (_) {
      return list.first;
    }
  }

  String generateNextRecordId() {
    var maxNum = 0;
    for (final r in _records) {
      final match = RegExp(r'^MSR-(\d+)$').firstMatch(r.recordId.toUpperCase());
      if (match != null) {
        final numVal = int.tryParse(match.group(1) ?? '') ?? 0;
        if (numVal > maxNum) maxNum = numVal;
      }
    }
    return 'MSR-${(maxNum + 1).toString().padLeft(3, '0')}';
  }

  /// Appends a new versioned measurement record without overwriting previous history,
  /// tracking first created date and edited fields for `(edited)` spec annotations.
  MeasurementModel saveMeasurementRecord({
    required String customerId,
    required String trialTopSize,
    required String trialBottomSize,
    required TopMeasurements topMeasurements,
    required BottomMeasurements bottomMeasurements,
    String notes = '',
    bool isStandard = true,
    String? customLabel,
  }) {
    final existingForCustomer = recordsForCustomer(customerId);
    final firstCreatedDate = existingForCustomer.isNotEmpty
        ? existingForCustomer.last.firstCreatedDate
        : DateTime.now();

    final edited = <String>{};
    if (existingForCustomer.isNotEmpty) {
      final prev = existingForCustomer.first;
      final prevTop = prev.topMeasurements.toMap();
      final currTop = topMeasurements.toMap();
      for (final spec in TopMeasurements.specs) {
        if (((currTop[spec.key] ?? 0) - (prevTop[spec.key] ?? 0)).abs() >
            0.001) {
          edited.add(spec.key);
        }
      }
      if ((bottomMeasurements.pantLength - prev.bottomMeasurements.pantLength)
              .abs() >
          0.001) {
        edited.add('pantLength');
      }
      if ((bottomMeasurements.elasticMeasurement -
                  prev.bottomMeasurements.elasticMeasurement)
              .abs() >
          0.001) {
        edited.add('elasticMeasurement');
      }
    }

    if (isStandard) {
      for (var i = 0; i < _records.length; i++) {
        if (_records[i].customerId == customerId && _records[i].isStandard) {
          _records[i] = _records[i].copyWith(isStandard: false);
        }
      }
    }

    final isEditedRecord = existingForCustomer.isNotEmpty;
    final cleanNote = notes.trim();
    final record = MeasurementModel(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      recordId: generateNextRecordId(),
      customerId: customerId,
      trialTopSize: trialTopSize,
      trialBottomSize: trialBottomSize,
      topMeasurements: topMeasurements,
      bottomMeasurements: bottomMeasurements,
      firstCreatedDate: firstCreatedDate,
      measurementDate: DateTime.now(),
      notes: cleanNote,
      isStandard: isStandard,
      isEdited: isEditedRecord,
      editedFields: edited,
      label: customLabel ??
          (existingForCustomer.isEmpty
              ? 'Initial Measurement'
              : 'Updated Measurements (edited)'),
    );

    _records.insert(0, record);
    notifyListeners();
    return record;
  }

  /// Computes a full Top & Bottom comparison between an earlier and later record.
  List<MeasurementDiffItem> compareRecords(
    MeasurementModel previous,
    MeasurementModel current,
  ) {
    final diffs = <MeasurementDiffItem>[];
    final prevTop = previous.topMeasurements.toMap();
    final currTop = current.topMeasurements.toMap();

    for (final spec in TopMeasurements.specs) {
      diffs.add(
        MeasurementDiffItem(
          label: spec.label,
          section: spec.section,
          previousValue: prevTop[spec.key] ?? 0,
          currentValue: currTop[spec.key] ?? 0,
        ),
      );
    }

    diffs.add(
      MeasurementDiffItem(
        label: 'Pant Length',
        section: 'Bottom Measurements',
        previousValue: previous.bottomMeasurements.pantLength,
        currentValue: current.bottomMeasurements.pantLength,
      ),
    );
    diffs.add(
      MeasurementDiffItem(
        label: 'Elastic Measurement',
        section: 'Bottom Measurements',
        previousValue: previous.bottomMeasurements.elasticMeasurement,
        currentValue: current.bottomMeasurements.elasticMeasurement,
      ),
    );

    return diffs;
  }

  List<CustomerFabricModel> fabricsForCustomer(String customerId) {
    return _customerFabrics
        .where((f) => f.customerId.toUpperCase() == customerId.toUpperCase())
        .toList()
      ..sort((a, b) =>
          (b.recordedAt ?? DateTime(2020)).compareTo(a.recordedAt ?? DateTime(2020)));
  }

  CustomerFabricModel addCustomerFabric(CustomerFabricModel fabric) {
    final entry = fabric.copyWith(
      id: fabric.id.isEmpty
          ? 'cf_${DateTime.now().microsecondsSinceEpoch}'
          : fabric.id,
      recordedAt: fabric.recordedAt ?? DateTime.now(),
    );
    _customerFabrics.insert(0, entry);
    notifyListeners();
    return entry;
  }

  CustomerFabricModel updateCustomerFabric(CustomerFabricModel fabric) {
    final idx = _customerFabrics.indexWhere((f) => f.id == fabric.id);
    final updated = fabric.copyWith(
      recordedAt: fabric.recordedAt ?? DateTime.now(),
    );
    if (idx != -1) {
      _customerFabrics[idx] = updated;
    } else {
      _customerFabrics.insert(0, updated);
    }
    notifyListeners();
    return updated;
  }

  void removeCustomerFabric(String id) {
    _customerFabrics.removeWhere((f) => f.id == id);
    notifyListeners();
  }
}

