import 'package:flutter/foundation.dart';
import '../models/customer_model.dart';

enum CustomerFilter {
  all,
  recent,
  active,
}

extension CustomerFilterX on CustomerFilter {
  String get label {
    switch (this) {
      case CustomerFilter.all:
        return 'All Customers';
      case CustomerFilter.recent:
        return 'Recent Customers';
      case CustomerFilter.active:
        return 'Active Customers';
    }
  }
}

enum CustomerSort {
  newest,
  nameAsc,
  latestOrder,
}

/// Manages customer records, ID generation, search/filtering, and WhatsApp verification.
class CustomerService extends ChangeNotifier {
  CustomerService();

  final List<CustomerModel> _customers = [];

  List<CustomerModel> get customers => List.unmodifiable(_customers);

  int get totalCount => _customers.length;

  int get newCustomersCount {
    final cutoff = DateTime.now().subtract(const Duration(days: 14));
    return _customers.where((c) => c.createdAt.isAfter(cutoff)).length;
  }

  int get activeCustomersCount => _customers.where((c) => c.isActive).length;

  List<CustomerModel> get recentCustomers {
    final sorted = List<CustomerModel>.from(_customers)
      ..sort((a, b) {
        final aDate = a.latestOrderDate ?? a.createdAt;
        final bDate = b.latestOrderDate ?? b.createdAt;
        return bDate.compareTo(aDate);
      });
    return sorted;
  }

  void clear() {
    _customers.clear();
    notifyListeners();
  }

  void replaceAll(List<CustomerModel> items, {bool notify = true}) {
    _customers
      ..clear()
      ..addAll(items);
    if (notify) notifyListeners();
  }

  /// Generates the next sequential CUS-XXX identifier based on existing customers.
  String generateNextCustomerId() {
    var maxNum = 0;
    for (final c in _customers) {
      final match = RegExp(r'^CUS-(\d+)$').firstMatch(c.customerId.toUpperCase());
      if (match != null) {
        final numVal = int.tryParse(match.group(1) ?? '') ?? 0;
        if (numVal > maxNum) maxNum = numVal;
      }
    }
    final next = maxNum + 1;
    return 'CUS-${next.toString().padLeft(3, '0')}';
  }

  bool isDuplicateCustomerId(String candidate, {String? excludeInternalId}) {
    final normalized = candidate.trim().toUpperCase();
    return _customers.any(
      (c) => c.customerId.toUpperCase() == normalized && c.id != excludeInternalId,
    );
  }

  CustomerModel? getByCustomerId(String customerId) {
    try {
      return _customers.firstWhere(
        (c) => c.customerId.toUpperCase() == customerId.trim().toUpperCase(),
      );
    } catch (_) {
      return null;
    }
  }

  List<CustomerModel> searchAndFilter({
    String query = '',
    CustomerFilter filter = CustomerFilter.all,
    CustomerSort sort = CustomerSort.newest,
  }) {
    final q = query.trim().toLowerCase();
    final recentCutoff = DateTime.now().subtract(const Duration(days: 14));

    final filtered = _customers.where((c) {
      if (filter == CustomerFilter.recent && !c.createdAt.isAfter(recentCutoff)) {
        return false;
      }
      if (filter == CustomerFilter.active && !c.isActive) {
        return false;
      }
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.customerId.toLowerCase().contains(q) ||
          c.primaryContact.toLowerCase().contains(q) ||
          c.secondaryContact.toLowerCase().contains(q) ||
          c.whatsappNumber.toLowerCase().contains(q);
    }).toList();

    filtered.sort((a, b) {
      switch (sort) {
        case CustomerSort.newest:
          return b.createdAt.compareTo(a.createdAt);
        case CustomerSort.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case CustomerSort.latestOrder:
          final ad = a.latestOrderDate ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bd = b.latestOrderDate ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bd.compareTo(ad);
      }
    });

    return filtered;
  }

  CustomerModel addCustomer({
    required String customerId,
    required String name,
    required String primaryContact,
    String secondaryContact = '',
    String whatsappNumber = '',
    bool whatsappVerified = false,
    String whatsappStatus = 'Unverified',
    String address = '',
    String notes = '',
    String tailoringPreferences = '',
    String liningPreferences = '',
    String shawlPreferences = '',
  }) {
    final cleanId = customerId.trim().toUpperCase();
    final created = CustomerModel(
      id: 'c_${DateTime.now().microsecondsSinceEpoch}',
      customerId: cleanId,
      name: name.trim(),
      primaryContact: primaryContact.trim(),
      secondaryContact: secondaryContact.trim(),
      whatsappNumber: whatsappNumber.trim().isEmpty
          ? primaryContact.trim()
          : whatsappNumber.trim(),
      whatsappVerified: whatsappVerified,
      whatsappStatus: whatsappStatus,
      address: address.trim(),
      notes: notes.trim(),
      createdAt: DateTime.now(),
      isActive: true,
      tailoringPreferences: tailoringPreferences.trim(),
      liningPreferences: liningPreferences.trim(),
      shawlPreferences: shawlPreferences.trim(),
    );
    _customers.insert(0, created);
    notifyListeners();
    return created;
  }

  void updateCustomer(CustomerModel updated) {
    final index = _customers.indexWhere((c) => c.id == updated.id);
    if (index != -1) {
      _customers[index] = updated;
      notifyListeners();
    }
  }

  void markLatestOrder(String customerId, DateTime orderDate) {
    final index = _customers.indexWhere((c) => c.customerId == customerId);
    if (index != -1) {
      _customers[index] = _customers[index].copyWith(
        latestOrderDate: orderDate,
        isActive: true,
      );
      notifyListeners();
    }
  }

  void deleteCustomer(String id) {
    _customers.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}

