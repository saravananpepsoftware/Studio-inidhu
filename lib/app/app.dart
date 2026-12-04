import 'package:flutter/material.dart';
import '../screens/customers/customers_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/fabrics/fabric_inventory_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../utils/constants.dart';
import '../widgets/bottom_navigation.dart';
import 'app_state.dart';
import 'routes.dart';
import 'theme.dart';

/// Root Material 3 application configured strictly in light atelier mode.
class StudioInidhuApp extends StatefulWidget {
  final AtelierController? controller;
  final bool persistLocally;

  const StudioInidhuApp({
    super.key,
    this.controller,
    this.persistLocally = false,
  });

  @override
  State<StudioInidhuApp> createState() => _StudioInidhuAppState();
}

class _StudioInidhuAppState extends State<StudioInidhuApp> {
  late final AtelierController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? AtelierController(persistLocally: widget.persistLocally);
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AtelierScope(
      controller: _controller,
      child: MaterialApp(
        title: AppConstants.brandName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        themeMode: ThemeMode.light,
        routes: AppRoutes.routes,
        home: const AtelierShellScreen(),
      ),
    );
  }
}

/// Primary responsive navigation shell switching cleanly between
/// bottom navigation (mobile) and side navigation rail (tablet/desktop).
class AtelierShellScreen extends StatelessWidget {
  const AtelierShellScreen({super.key});

  static const List<Widget> _pages = [
    DashboardScreen(),
    CustomersScreen(),
    OrdersScreen(),
    FabricInventoryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final currentIndex = controller.selectedNavIndex;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= AppConstants.tabletBreakpoint;

        if (isTablet) {
          return Scaffold(
            backgroundColor: AppColors.softIvory,
            body: Row(
              children: [
                AtelierNavigationRail(
                  currentIndex: currentIndex,
                  onChanged: controller.setNavIndex,
                ),
                Expanded(
                  child: IndexedStack(
                    index: currentIndex,
                    children: _pages,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.softLavender,
          extendBody: true,
          body: IndexedStack(
            index: currentIndex,
            children: _pages,
          ),
          bottomNavigationBar: AtelierBottomNavigation(
            currentIndex: currentIndex,
            onChanged: controller.setNavIndex,
          ),
        );
      },
    );
  }
}

