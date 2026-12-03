import 'package:flutter/material.dart';
import '../screens/customers/customer_registration_screen.dart';
import '../screens/fabrics/add_fabric_screen.dart';
import '../screens/fabrics/fabric_swatch_screen.dart';
import '../screens/fabrics/qr_scanner_screen.dart';
import '../screens/orders/order_workflow_screen.dart';
import '../screens/settings/settings_screen.dart';

/// Named route registry for key entry points across the tailoring application.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String registerCustomer = '/customers/register';
  static const String createOrder = '/orders/create';
  static const String addFabric = '/fabrics/add';
  static const String qrScanner = '/fabrics/scan';
  static const String swatches = '/fabrics/swatches';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
        registerCustomer: (_) => const CustomerRegistrationScreen(),
        createOrder: (_) => const OrderWorkflowScreen(),
        addFabric: (_) => const AddFabricScreen(),
        qrScanner: (_) => const QrScannerScreen(),
        swatches: (_) => const FabricSwatchScreen(),
        settings: (_) => const SettingsScreen(),
      };
}

