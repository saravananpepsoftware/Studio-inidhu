import 'package:flutter/foundation.dart';
import '../models/order_model.dart';

/// Manages tailoring orders, lifecycle updates, fabric consumption tracking, and metrics.
class OrderService extends ChangeNotifier {
  OrderService();

  final List<OrderModel> _orders = [];

  List<OrderModel> get orders => List.unmodifiable(_orders);

  int get activeOrdersCount => _orders
      .where(
        (o) =>
            o.orderStatus == OrderStatus.confirmed ||
            o.orderStatus == OrderStatus.inProgress ||
            o.orderStatus == OrderStatus.ready,
      )
      .length;

  int get completedOrdersCount =>
      _orders.where((o) => o.orderStatus == OrderStatus.delivered).length;

  int get pendingOrdersCount => _orders
      .where(
        (o) =>
            o.orderStatus == OrderStatus.draft ||
            o.orderStatus == OrderStatus.confirmed ||
            o.orderStatus == OrderStatus.inProgress,
      )
      .length;

  int get todayOrdersCount {
    final now = DateTime.now();
    return _orders
        .where(
          (o) =>
              o.orderDate.year == now.year &&
              o.orderDate.month == now.month &&
              o.orderDate.day == now.day,
        )
        .length;
  }

  List<OrderModel> get recentOrders {
    final copy = List<OrderModel>.from(_orders)
      ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return copy;
  }

  void clear() {
    _orders.clear();
    notifyListeners();
  }

  void replaceAll(List<OrderModel> items, {bool notify = true}) {
    _orders
      ..clear()
      ..addAll(items);
    if (notify) notifyListeners();
  }

  String generateNextOrderId() {
    var maxNum = 0;
    for (final o in _orders) {
      final match = RegExp(r'^ORD-(\d+)$').firstMatch(o.orderId.toUpperCase());
      if (match != null) {
        final numVal = int.tryParse(match.group(1) ?? '') ?? 0;
        if (numVal > maxNum) maxNum = numVal;
      }
    }
    return 'ORD-${(maxNum + 1).toString().padLeft(3, '0')}';
  }

  List<OrderModel> ordersForCustomer(String customerId) {
    return _orders
        .where((o) => o.customerId.toUpperCase() == customerId.toUpperCase())
        .toList()
      ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
  }

  List<OrderModel> searchAndFilter({
    String query = '',
    OrderStatus? status,
  }) {
    final q = query.trim().toLowerCase();
    return _orders.where((o) {
      if (status != null && o.orderStatus != status) return false;
      if (q.isEmpty) return true;
      return o.orderId.toLowerCase().contains(q) ||
          o.customerId.toLowerCase().contains(q) ||
          o.customerName.toLowerCase().contains(q) ||
          o.garmentSummary.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
  }

  OrderModel createOrder(OrderModel order) {
    final saved = order.copyWith(
      id: order.id.isEmpty ? 'o_${DateTime.now().microsecondsSinceEpoch}' : order.id,
      orderId: order.orderId.isEmpty ? generateNextOrderId() : order.orderId,
    );
    _orders.insert(0, saved);
    notifyListeners();
    return saved;
  }

  void updateOrder(OrderModel updated) {
    final idx = _orders.indexWhere((o) => o.id == updated.id);
    if (idx != -1) {
      _orders[idx] = updated;
      notifyListeners();
    }
  }

  void updateOrderStatus(String id, OrderStatus status) {
    final idx = _orders.indexWhere((o) => o.id == id);
    if (idx != -1) {
      _orders[idx] = _orders[idx].copyWith(orderStatus: status);
      notifyListeners();
    }
  }

  void updateOrderBilling(
    String id,
    BillingModel billing,
    PaymentStatus paymentStatus,
  ) {
    final idx = _orders.indexWhere((o) => o.id == id);
    if (idx != -1) {
      _orders[idx] = _orders[idx].copyWith(
        billing: billing,
        paymentStatus: paymentStatus,
      );
      notifyListeners();
    }
  }

  void recordAdditionalFabric(String id, double additionalMeters) {
    final idx = _orders.indexWhere((o) => o.id == id);
    if (idx != -1) {
      final current = _orders[idx].consumption;
      _orders[idx] = _orders[idx].copyWith(
        consumption: current.copyWith(
          additionalFabricReceived:
              current.additionalFabricReceived + additionalMeters,
        ),
      );
      notifyListeners();
    }
  }

  void deleteOrder(String id) {
    _orders.removeWhere((o) => o.id == id);
    notifyListeners();
  }
}

