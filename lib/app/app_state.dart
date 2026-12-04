import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/billing_service.dart';
import '../services/customer_service.dart';
import '../services/fabric_service.dart';
import '../services/measurement_service.dart';
import '../services/order_service.dart';
import '../utils/atelier_state_serializer.dart';
import '../utils/local_storage.dart';

/// Notification item shown inside the atelier dashboard notification sheet.
class AtelierNotification {
  final String id;
  final String title;
  final String subtitle;
  final DateTime time;
  final IconData icon;
  final bool isUrgent;

  const AtelierNotification({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    this.isUrgent = false,
  });
}

/// Coordinates all local repositories, settings, and automatic local persistence.
class AtelierController extends ChangeNotifier {
  AtelierController({
    this.persistLocally = false,
    String? Function()? readStorage,
    void Function(String json)? writeStorage,
    VoidCallback? clearStorage,
  })  : _readStorage = readStorage ?? (() => readPersistedState()),
        _writeStorage =
            writeStorage ?? ((json) => writePersistedState(json)),
        _clearStorage = clearStorage ?? (() => clearPersistedState()),
        customerService = CustomerService(),
        measurementService = MeasurementService(),
        fabricService = FabricService(),
        billingService = BillingService(),
        orderService = OrderService() {
    if (persistLocally) {
      _restoreFromStorage();
    }
    customerService.addListener(_onRepositoryChanged);
    measurementService.addListener(_onRepositoryChanged);
    fabricService.addListener(_onRepositoryChanged);
    billingService.addListener(_onRepositoryChanged);
    orderService.addListener(_onRepositoryChanged);
  }

  final bool persistLocally;
  final String? Function() _readStorage;
  final void Function(String json) _writeStorage;
  final VoidCallback _clearStorage;
  bool _restoring = false;

  final CustomerService customerService;
  final MeasurementService measurementService;
  final FabricService fabricService;
  final BillingService billingService;
  final OrderService orderService;
  final List<MasterModel> _masters = [];

  List<MasterModel> get masters => List.unmodifiable(_masters);

  void _onRepositoryChanged() {
    if (!_restoring && persistLocally) {
      _saveToStorage();
    }
    notifyListeners();
  }

  void _restoreFromStorage() {
    _restoring = true;
    try {
      final raw = _readStorage();
      if (raw != null && raw.trim().isNotEmpty) {
        AtelierStateSerializer.decodeInto(
          rawJson: raw,
          customerService: customerService,
          measurementService: measurementService,
          fabricService: fabricService,
          orderService: orderService,
          billingService: billingService,
          mastersTarget: _masters,
        );
      }
    } catch (_) {
      // Ignore corrupt storage payload cleanly without crashing startup.
    } finally {
      _restoring = false;
    }
  }

  void _saveToStorage() {
    try {
      final encoded = AtelierStateSerializer.encode(
        customerService: customerService,
        measurementService: measurementService,
        fabricService: fabricService,
        orderService: orderService,
        billingService: billingService,
        masters: _masters,
      );
      _writeStorage(encoded);
    } catch (_) {}
  }

  void addMaster({
    required String name,
    String specialty = 'All Custom Tailoring',
    String phone = '',
  }) {
    _masters.add(
      MasterModel(
        id: 'ms_${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        specialty: specialty.trim(),
        phone: phone.trim(),
      ),
    );
    _onRepositoryChanged();
  }

  void removeMaster(String id) {
    _masters.removeWhere((m) => m.id == id);
    _onRepositoryChanged();
  }

  int _selectedNavIndex = 0;
  int get selectedNavIndex => _selectedNavIndex;

  void setNavIndex(int index) {
    if (_selectedNavIndex != index) {
      _selectedNavIndex = index;
      notifyListeners();
    }
  }

  List<AtelierNotification> get notifications {
    final items = <AtelierNotification>[];
    final now = DateTime.now();

    for (final order in orderService.orders) {
      if (order.orderStatus.name == 'ready') {
        items.add(
          AtelierNotification(
            id: 'notif_${order.id}',
            title: '${order.orderId} Ready for Fitting',
            subtitle: '${order.customerName} — ${order.garmentSummary}',
            time: order.orderDate,
            icon: Icons.checkroom_outlined,
          ),
        );
      }
    }

    for (final fabric in fabricService.fabrics.where((f) => f.isLowStock)) {
      items.add(
        AtelierNotification(
          id: 'notif_${fabric.id}',
          title: 'Low Fabric Stock: ${fabric.fabricCode}',
          subtitle:
              '${fabric.fabricName} (${fabric.stockQuantity.toStringAsFixed(2)} m remaining)',
          time: now,
          icon: Icons.inventory_2_outlined,
          isUrgent: true,
        ),
      );
    }

    return items;
  }

  void clearAllData() {
    _restoring = true;
    try {
      customerService.clear();
      measurementService.clear();
      fabricService.clear();
      orderService.clear();
      _masters.clear();
    } finally {
      _restoring = false;
    }
    if (persistLocally) {
      try {
        _clearStorage();
      } catch (_) {}
    }
    notifyListeners();
  }

  @override
  void dispose() {
    customerService.removeListener(_onRepositoryChanged);
    measurementService.removeListener(_onRepositoryChanged);
    fabricService.removeListener(_onRepositoryChanged);
    billingService.removeListener(_onRepositoryChanged);
    orderService.removeListener(_onRepositoryChanged);
    customerService.dispose();
    measurementService.dispose();
    fabricService.dispose();
    billingService.dispose();
    orderService.dispose();
    super.dispose();
  }
}

/// InheritedNotifier scope exposing [AtelierController] cleanly across the widget tree.
class AtelierScope extends InheritedNotifier<AtelierController> {
  const AtelierScope({
    super.key,
    required AtelierController controller,
    required super.child,
  }) : super(notifier: controller);

  static AtelierController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AtelierScope>();
    assert(scope != null, 'AtelierScope not found in widget tree.');
    return scope!.notifier!;
  }

  static AtelierController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AtelierScope>();
    assert(scope != null, 'AtelierScope not found in widget tree.');
    return scope!.notifier!;
  }
}

