import 'package:flutter/material.dart';
import '../models/fabric_model.dart';

/// Stock check result for a requested fabric quantity.
class StockValidationResult {
  final bool isValid;
  final double available;
  final double requested;
  final double shortage;

  const StockValidationResult({
    required this.isValid,
    required this.available,
    required this.requested,
    required this.shortage,
  });
}

/// Manages in-house fabric inventory, QR lookup, stock validation, and trial swatches.
class FabricService extends ChangeNotifier {
  FabricService();

  final List<FabricModel> _fabrics = [];
  final List<FabricSwatchModel> _swatches = [];

  List<FabricModel> get fabrics => List.unmodifiable(_fabrics);
  List<FabricSwatchModel> get swatches => List.unmodifiable(_swatches);

  int get lowStockCount => _fabrics.where((f) => f.isLowStock).length;

  void clear() {
    _fabrics.clear();
    _swatches.clear();
    notifyListeners();
  }

  void replaceAll({
    required List<FabricModel> fabrics,
    required List<FabricSwatchModel> swatches,
    bool notify = true,
  }) {
    _fabrics
      ..clear()
      ..addAll(fabrics);
    _swatches
      ..clear()
      ..addAll(swatches);
    if (notify) notifyListeners();
  }

  List<FabricModel> searchAndFilter({
    String query = '',
    String? category,
    bool lowStockOnly = false,
  }) {
    final q = query.trim().toLowerCase();
    return _fabrics.where((f) {
      if (category != null && category != 'All' && f.category != category) {
        return false;
      }
      if (lowStockOnly && !f.isLowStock) {
        return false;
      }
      if (q.isEmpty) return true;
      return f.fabricName.toLowerCase().contains(q) ||
          f.fabricCode.toLowerCase().contains(q) ||
          f.qrCode.toLowerCase().contains(q) ||
          f.description.toLowerCase().contains(q);
    }).toList();
  }

  FabricModel? findByCodeOrQr(String input) {
    final normalized = input.trim().toUpperCase();
    try {
      return _fabrics.firstWhere(
        (f) =>
            f.fabricCode.toUpperCase() == normalized ||
            f.qrCode.toUpperCase() == normalized ||
            f.id.toUpperCase() == normalized,
      );
    } catch (_) {
      return null;
    }
  }

  String generateNextFabricCode() {
    var maxNum = 0;
    for (final f in _fabrics) {
      final match = RegExp(r'^FAB-(\d+)$').firstMatch(f.fabricCode.toUpperCase());
      if (match != null) {
        final numVal = int.tryParse(match.group(1) ?? '') ?? 0;
        if (numVal > maxNum) maxNum = numVal;
      }
    }
    return 'FAB-${(maxNum + 1).toString().padLeft(3, '0')}';
  }

  FabricModel addFabric({
    required String fabricName,
    required String fabricCode,
    required String category,
    required double length,
    required double width,
    required double pricePerMeter,
    required double stockQuantity,
    required bool liningAvailable,
    required String description,
    required Color primaryColor,
    required Color accentColor,
    FabricPatternType patternType = FabricPatternType.linenWeave,
  }) {
    final code = fabricCode.trim().toUpperCase();
    final created = FabricModel(
      id: 'f_${DateTime.now().microsecondsSinceEpoch}',
      fabricName: fabricName.trim(),
      fabricCode: code,
      category: category,
      image: code.toLowerCase(),
      length: length,
      width: width,
      pricePerMeter: pricePerMeter,
      stockQuantity: stockQuantity,
      qrCode: 'QR-$code',
      liningAvailable: liningAvailable,
      description: description.trim(),
      primaryColor: primaryColor,
      accentColor: accentColor,
      patternType: patternType,
    );
    _fabrics.insert(0, created);
    notifyListeners();
    return created;
  }

  void updateFabric(FabricModel updated) {
    final idx = _fabrics.indexWhere((f) => f.id == updated.id);
    if (idx != -1) {
      _fabrics[idx] = updated;
      notifyListeners();
    }
  }

  StockValidationResult validateStock(String fabricId, double requestedMeters) {
    final idx = _fabrics.indexWhere((f) => f.id == fabricId);
    if (idx == -1) {
      return StockValidationResult(
        isValid: false,
        available: 0,
        requested: requestedMeters,
        shortage: requestedMeters,
      );
    }
    final available = _fabrics[idx].stockQuantity;
    final shortage = requestedMeters - available;
    return StockValidationResult(
      isValid: shortage <= 0.001,
      available: available,
      requested: requestedMeters,
      shortage: shortage > 0 ? shortage : 0,
    );
  }

  void deductStock(String fabricId, double meters) {
    final idx = _fabrics.indexWhere((f) => f.id == fabricId);
    if (idx != -1) {
      final current = _fabrics[idx].stockQuantity;
      final updatedStock = (current - meters).clamp(0.0, 99999.0);
      _fabrics[idx] = _fabrics[idx].copyWith(stockQuantity: updatedStock);
      notifyListeners();
    }
  }

  void addStock(String fabricId, double meters) {
    final idx = _fabrics.indexWhere((f) => f.id == fabricId);
    if (idx != -1) {
      _fabrics[idx] = _fabrics[idx].copyWith(
        stockQuantity: _fabrics[idx].stockQuantity + meters,
      );
      notifyListeners();
    }
  }

  List<FabricSwatchModel> swatchesForCustomer(String customerId) {
    return _swatches
        .where((s) => s.customerId.toUpperCase() == customerId.toUpperCase())
        .toList();
  }

  FabricSwatchModel issueSwatch({
    required FabricModel fabric,
    required String customerId,
    required String customerName,
    double trialLengthMeters = 1.0,
    SwatchStatus status = SwatchStatus.givenToCustomer,
    String notes = '',
  }) {
    final swatch = FabricSwatchModel(
      id: 'sw_${DateTime.now().microsecondsSinceEpoch}',
      fabricId: fabric.id,
      fabricName: fabric.fabricName,
      fabricCode: fabric.fabricCode,
      customerId: customerId,
      customerName: customerName,
      trialLengthMeters: trialLengthMeters,
      status: status,
      issuedDate: DateTime.now(),
      notes: notes.trim(),
    );
    _swatches.insert(0, swatch);
    notifyListeners();
    return swatch;
  }

  void updateSwatchStatus(String swatchId, SwatchStatus status) {
    final idx = _swatches.indexWhere((s) => s.id == swatchId);
    if (idx != -1) {
      _swatches[idx] = _swatches[idx].copyWith(status: status);
      notifyListeners();
    }
  }
}
