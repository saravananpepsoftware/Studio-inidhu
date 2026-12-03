import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/fabric_model.dart';
import '../../models/order_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_quick_actions.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/overview_metric_card.dart';
import '../../widgets/status_badge.dart';
import '../customers/customer_profile_screen.dart';
import '../customers/customer_registration_screen.dart';
import '../fabrics/add_fabric_screen.dart';
import '../fabrics/fabric_details_screen.dart';
import '../orders/order_detail_screen.dart';
import '../orders/order_workflow_screen.dart';

enum _OverviewPeriod {
  thisWeek('This Week', Duration(days: 7)),
  thisMonth('This Month', Duration(days: 30)),
  allTime('All Time', null);

  final String label;
  final Duration? window;
  const _OverviewPeriod(this.label, this.window);
}

/// Atelier home dashboard matching the Studio Indhu purple-lavender UI design.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  _OverviewPeriod _selectedPeriod = _OverviewPeriod.thisWeek;

  bool _withinWindow(DateTime date, DateTime now) {
    final window = _selectedPeriod.window;
    if (window == null) return true;
    final cutoff = now.subtract(window);
    return !date.isBefore(cutoff);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final customerSvc = controller.customerService;
    final orderSvc = controller.orderService;
    final fabricSvc = controller.fabricService;
    final billingSvc = controller.billingService;
    final notifications = controller.notifications;

    final now = DateTime.now();
    final filteredOrders = orderSvc.orders
        .where((o) => _withinWindow(o.orderDate, now))
        .toList();

    final totalCustomersCount = customerSvc.totalCount;
    final newCustomersCount = _selectedPeriod == _OverviewPeriod.allTime
        ? customerSvc.totalCount
        : customerSvc.customers
            .where((c) => _withinWindow(c.createdAt, now))
            .length;
    final activeOrdersCount = filteredOrders
        .where(
          (o) =>
              o.orderStatus == OrderStatus.confirmed ||
              o.orderStatus == OrderStatus.inProgress ||
              o.orderStatus == OrderStatus.ready,
        )
        .length;
    final completedOrdersCount = filteredOrders
        .where((o) => o.orderStatus == OrderStatus.delivered)
        .length;
    final pendingOrdersCount = filteredOrders
        .where(
          (o) =>
              o.orderStatus == OrderStatus.draft ||
              o.orderStatus == OrderStatus.confirmed ||
              o.orderStatus == OrderStatus.inProgress,
        )
        .length;
    final todayOrdersCount = orderSvc.todayOrdersCount;

    final metricCards = _buildMetricCards(
      controller: controller,
      totalCustomersCount: totalCustomersCount,
      newCustomersCount: newCustomersCount,
      activeOrdersCount: activeOrdersCount,
      completedOrdersCount: completedOrdersCount,
      pendingOrdersCount: pendingOrdersCount,
      todayOrdersCount: todayOrdersCount,
    );

    final quickActions = AtelierQuickActionsSection(
      fitAvailableHeight: true,
      onCreateOrder: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const OrderWorkflowScreen(),
        ),
      ),
      onAddCustomer: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const CustomerRegistrationScreen(),
        ),
      ),
      onAddFabric: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const AddFabricScreen(),
        ),
      ),
      onViewOrders: () => controller.setNavIndex(2),
    );

    return Scaffold(
      backgroundColor: AppColors.softLavender,
      body: SafeArea(
        bottom: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= AppConstants.tabletBreakpoint;
            final availH = constraints.maxHeight;
            final metricCols = isTablet ? 3 : 2;
            final useFixedViewport = availH >= 500;

            final header = _DashboardHeader(
              onSearchTap: () => _showGlobalSearchSheet(
                context,
                customers: customerSvc.customers,
                orders: orderSvc.orders,
                fabrics: fabricSvc.fabrics,
                currencySymbol: billingSvc.currencySymbol,
              ),
              onNotificationTap: () =>
                  _showNotificationsSheet(context, notifications),
              onProfileTap: () => controller.setNavIndex(4),
            );

            if (!useFixedViewport) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: ResponsivePageBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      header,
                      const SizedBox(height: 12),
                      _AtelierHeroBanner(atelierName: billingSvc.atelierName),
                      const SizedBox(height: 12),
                      _buildOverviewHeader(),
                      const SizedBox(height: 8),
                      _buildOverviewRows(
                        metricCards,
                        cols: metricCols,
                        rowHeight: isTablet ? 74 : 62,
                        rowGap: 8,
                        colGap: 11,
                      ),
                      const SizedBox(height: 14),
                      AtelierQuickActionsSection(
                        fitAvailableHeight: false,
                        onCreateOrder: quickActions.onCreateOrder,
                        onAddCustomer: quickActions.onAddCustomer,
                        onAddFabric: quickActions.onAddFabric,
                        onViewOrders: quickActions.onViewOrders,
                      ),
                    ],
                  ),
                ),
              );
            }

            const topPad = 6.0;
            final bottomPad = isTablet ? 14.0 : 2.0;
            final innerH = availH - topPad - bottomPad;
            final gap1 = (innerH * 0.013).clamp(6.0, 12.0);
            final gap2 = (innerH * 0.015).clamp(6.0, 14.0);
            final gap3 = (innerH * 0.011).clamp(5.0, 9.0);
            final gap4 = (innerH * 0.015).clamp(6.0, 14.0);
            final heroHeight = (innerH * (isTablet ? 0.235 : 0.215))
                .clamp(isTablet ? 140.0 : 124.0, 200.0);
            final kpiGap = isTablet ? 10.0 : (innerH < 620 ? 6.0 : 8.0);
            final kpiRowHeight = isTablet
                ? (innerH * 0.105).clamp(66.0, 82.0)
                : (innerH * 0.088).clamp(52.0, 74.0);

            return Padding(
              padding: EdgeInsets.fromLTRB(16, topPad, 16, bottomPad),
              child: SizedBox(
                height: innerH,
                child: ResponsivePageBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      header,
                      SizedBox(height: gap1),
                      _AtelierHeroBanner(
                        atelierName: billingSvc.atelierName,
                        heightHint: heroHeight,
                      ),
                      SizedBox(height: gap2),
                      _buildOverviewHeader(),
                      SizedBox(height: gap3),
                      _buildOverviewRows(
                        metricCards,
                        cols: metricCols,
                        rowHeight: kpiRowHeight,
                        rowGap: kpiGap,
                        colGap: 11,
                      ),
                      SizedBox(height: gap4),
                      Expanded(child: quickActions),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOverviewHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 72,
                    bottom: -1,
                    width: 112,
                    height: 8,
                    child: CustomPaint(
                      painter: _HeaderGoldSwooshPainter(),
                    ),
                  ),
                  const Text(
                    'Atelier Overview',
                    style: TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.obsidianDark,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              const Text(
                'Live boutique pipeline & client activity.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.subtleText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        _PeriodDropdownChip(
          selected: _selectedPeriod,
          onSelected: (period) {
            setState(() => _selectedPeriod = period);
          },
        ),
      ],
    );
  }

  List<Widget> _buildMetricCards({
    required AtelierController controller,
    required int totalCustomersCount,
    required int newCustomersCount,
    required int activeOrdersCount,
    required int completedOrdersCount,
    required int pendingOrdersCount,
    required int todayOrdersCount,
  }) {
    return [
      OverviewMetricCard(
        style: OverviewMetricStyle.totalCustomers,
        label: 'Total Customers',
        value: '$totalCustomersCount',
        onTap: () => controller.setNavIndex(1),
      ),
      OverviewMetricCard(
        style: OverviewMetricStyle.newCustomers,
        label: 'New Customers',
        value: '$newCustomersCount',
        onTap: () => controller.setNavIndex(1),
      ),
      OverviewMetricCard(
        style: OverviewMetricStyle.activeOrders,
        label: 'Active Orders',
        value: '$activeOrdersCount',
        onTap: () => controller.setNavIndex(2),
      ),
      OverviewMetricCard(
        style: OverviewMetricStyle.completedOrders,
        label: 'Orders Completed',
        value: '$completedOrdersCount',
        onTap: () => controller.setNavIndex(2),
      ),
      OverviewMetricCard(
        style: OverviewMetricStyle.pendingOrders,
        label: 'Pending Orders',
        value: '$pendingOrdersCount',
        onTap: () => controller.setNavIndex(2),
      ),
      OverviewMetricCard(
        style: OverviewMetricStyle.todayOrders,
        label: "Today's Orders",
        value: '$todayOrdersCount',
        onTap: () => controller.setNavIndex(2),
      ),
    ];
  }

  Widget _buildOverviewRows(
    List<Widget> cards, {
    required int cols,
    required double rowHeight,
    required double rowGap,
    required double colGap,
  }) {
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += cols) {
      if (rows.isNotEmpty) {
        rows.add(SizedBox(height: rowGap));
      }
      final slice = cards.sublist(i, math.min(i + cols, cards.length));
      rows.add(
        SizedBox(
          height: rowHeight,
          child: Row(
            children: [
              for (var j = 0; j < cols; j++) ...[
                if (j > 0) SizedBox(width: colGap),
                Expanded(
                  child: j < slice.length ? slice[j] : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows,
    );
  }

  void _showNotificationsSheet(
    BuildContext context,
    List<AtelierNotification> items,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.lavenderBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Atelier Notifications',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.obsidianDark,
                        ),
                      ),
                    ),
                    StatusBadge.neutral('${items.length} Alerts'),
                  ],
                ),
                const SizedBox(height: 14),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'All fittings and fabric stock levels look great.',
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, idx) {
                        final item = items[idx];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: item.isUrgent
                                ? AppColors.errorRedBg
                                : AppColors.softSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: item.isUrgent
                                  ? AppColors.errorRed.withValues(alpha: 0.3)
                                  : AppColors.lavenderBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item.icon,
                                size: 20,
                                color: item.isUrgent
                                    ? AppColors.errorRed
                                    : AppColors.royalPurple,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        color: AppColors.obsidianDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.subtitle,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.mutedCharcoal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showGlobalSearchSheet(
    BuildContext context, {
    required List<CustomerModel> customers,
    required List<OrderModel> orders,
    required List<FabricModel> fabrics,
    required String currencySymbol,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        var query = '';
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final q = query.trim().toLowerCase();
            final matchedCustomers = q.isEmpty
                ? customers.take(4).toList()
                : customers
                    .where(
                      (c) =>
                          c.name.toLowerCase().contains(q) ||
                          c.customerId.toLowerCase().contains(q) ||
                          c.primaryContact.toLowerCase().contains(q),
                    )
                    .take(5)
                    .toList();
            final matchedOrders = q.isEmpty
                ? orders.take(4).toList()
                : orders
                    .where(
                      (o) =>
                          o.orderId.toLowerCase().contains(q) ||
                          o.customerName.toLowerCase().contains(q) ||
                          o.garmentSummary.toLowerCase().contains(q),
                    )
                    .take(5)
                    .toList();
            final matchedFabrics = q.isEmpty
                ? fabrics.take(4).toList()
                : fabrics
                    .where(
                      (f) =>
                          f.fabricName.toLowerCase().contains(q) ||
                          f.fabricCode.toLowerCase().contains(q) ||
                          f.qrCode.toLowerCase().contains(q),
                    )
                    .take(5)
                    .toList();

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.lavenderBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      autofocus: true,
                      onChanged: (v) => setModalState(() => query = v),
                      decoration: const InputDecoration(
                        hintText: 'Search customers, orders, or fabric codes...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (matchedCustomers.isEmpty &&
                                matchedOrders.isEmpty &&
                                matchedFabrics.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 28),
                                child: Center(
                                  child: Text(
                                    q.isEmpty
                                        ? 'No atelier records yet. Add a customer, fabric, or order to search here.'
                                        : 'No matching customers, orders, or fabrics found.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.subtleText,
                                    ),
                                  ),
                                ),
                              ),
                            if (matchedCustomers.isNotEmpty) ...[
                              const _SearchGroupHeader('Customers'),
                              for (final c in matchedCustomers)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.crimsonSoft,
                                    foregroundColor: AppColors.royalPurple,
                                    child: Text(
                                      _initialsFor(c.name),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    c.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${c.customerId} • ${c.primaryContact}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  onTap: () {
                                    Navigator.of(sheetContext).pop();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => CustomerProfileScreen(
                                          customerId: c.customerId,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                            if (matchedOrders.isNotEmpty) ...[
                              const _SearchGroupHeader('Orders'),
                              for (final o in matchedOrders)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const CircleAvatar(
                                    backgroundColor: AppColors.metricActiveBg,
                                    foregroundColor: AppColors.metricActiveIcon,
                                    child: Icon(
                                      Icons.receipt_long_outlined,
                                      size: 18,
                                    ),
                                  ),
                                  title: Text(
                                    '${o.orderId} • ${o.customerName}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${o.garmentSummary} • ${AppFormatters.currency(o.billing.totalAmount, symbol: currencySymbol)}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  onTap: () {
                                    Navigator.of(sheetContext).pop();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            OrderDetailScreen(orderId: o.id),
                                      ),
                                    );
                                  },
                                ),
                            ],
                            if (matchedFabrics.isNotEmpty) ...[
                              const _SearchGroupHeader('Fabrics'),
                              for (final f in matchedFabrics)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const CircleAvatar(
                                    backgroundColor: AppColors.metricTodayBg,
                                    foregroundColor: AppColors.royalPurple,
                                    child: Icon(
                                      Icons.layers_outlined,
                                      size: 18,
                                    ),
                                  ),
                                  title: Text(
                                    f.fabricName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${f.fabricCode} • ${AppFormatters.meters(f.stockQuantity)} available',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  onTap: () {
                                    Navigator.of(sheetContext).pop();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            FabricDetailsScreen(fabricId: f.id),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SearchGroupHeader extends StatelessWidget {
  final String title;
  const _SearchGroupHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: AppColors.subtleText,
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final VoidCallback onSearchTap;
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;

  const _DashboardHeader({
    required this.onSearchTap,
    required this.onNotificationTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const AtelierLogoMark(size: 44),
        const Spacer(),
        _HeaderCircleButton(
          tooltip: 'Search atelier',
          onTap: onSearchTap,
          child: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.obsidianDark,
          ),
        ),
        const SizedBox(width: 7),
        _HeaderCircleButton(
          tooltip: 'Atelier alerts',
          onTap: onNotificationTap,
          badgeDot: true,
          child: const Icon(
            Icons.notifications_none_rounded,
            size: 20,
            color: AppColors.obsidianDark,
          ),
        ),
        const SizedBox(width: 7),
        Tooltip(
          message: 'Atelier profile',
          child: InkWell(
            onTap: onProfileTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.cardWhite,
                border: Border.all(color: AppColors.cardWhite, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x16141322),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/atelier_avatar.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final String tooltip;
  final bool badgeDot;

  const _HeaderCircleButton({
    required this.child,
    required this.onTap,
    required this.tooltip,
    this.badgeDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.cardWhite,
          border: Border.all(color: AppColors.lavenderBorder, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F141322),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 38,
              height: 38,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  child,
                  if (badgeDot)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: AppColors.dotRed,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardWhite,
                            width: 1.2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AtelierHeroBanner extends StatelessWidget {
  final String atelierName;
  final double? heightHint;

  const _AtelierHeroBanner({
    required this.atelierName,
    this.heightHint,
  });

  @override
  Widget build(BuildContext context) {
    final displayTitle =
        atelierName.trim().isEmpty ? 'Studio Indhu' : atelierName.trim();

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final isCompact = w < 480;
        final baseBannerHeight =
            (w * (isCompact ? 0.44 : 0.35)).clamp(174.0, 228.0);
        final bannerHeight = heightHint != null
            ? heightHint!.clamp(118.0, baseBannerHeight)
            : baseBannerHeight;
        final scale = (bannerHeight / baseBannerHeight).clamp(0.72, 1.0);
        final artWidth = ((w * (isCompact ? 0.48 : 0.44)).clamp(166.0, 320.0) *
                (0.90 + 0.10 * scale))
            .clamp(142.0, 320.0);
        final leftPad = isCompact ? 15.0 : 26.0;
        final welcomeSize = (isCompact ? 26.0 : 35.0) * scale;
        final titleSize = (isCompact ? 29.0 : 41.0) * scale;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              constraints: BoxConstraints(
                minHeight: bannerHeight,
                maxHeight: bannerHeight,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.92),
                  width: 1.5,
                ),
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xFFFAF6FF),
                    Color(0xFFE9DBFE),
                    Color(0xFFCBB1F9),
                  ],
                  stops: [0.0, 0.52, 1.0],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1E7C2AE8),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22.5),
                child: Stack(
                  children: [
                    // Soft right lavender arch + subtle bottom ribbon wave
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _HeroBackdropWavesPainter(),
                      ),
                    ),
                    // Subtle ground contact shadow beneath right-aligned hero graphic
                    Positioned(
                      right: 12,
                      bottom: 2,
                      width: artWidth - 16,
                      height: 22,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              AppColors.deepPurple.withValues(alpha: 0.22),
                              AppColors.deepPurple.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Left Editorial Typography Lockup strictly clear of the spools & mannequin
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: bannerHeight,
                        maxHeight: bannerHeight,
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          leftPad,
                          (isCompact ? 14 : 18) * scale,
                          artWidth + 4,
                          (isCompact ? 12 : 16) * scale,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                          // Tilted Calligraphic "Welcome to" + Golden Swoosh & Sparkles
                          Transform.rotate(
                            angle: -0.07,
                            alignment: Alignment.bottomLeft,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 18, bottom: 5),
                                  child: Text(
                                    'Welcome to',
                                    maxLines: 1,
                                    overflow: TextOverflow.visible,
                                    style: TextStyle(
                                      fontFamily: 'AtelierScript',
                                      fontSize: welcomeSize,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF3E0F74),
                                      height: 0.95,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 6,
                                  right: 16,
                                  bottom: 0,
                                  height: 6,
                                  child: CustomPaint(
                                    painter: _WelcomeGoldSwooshPainter(),
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  top: -2,
                                  width: 16,
                                  height: 16,
                                  child: CustomPaint(
                                    painter: _WelcomeSparklesPainter(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: isCompact ? 1 : 2),

                          // Display Serif "Studio Indhu" with Golden Lotus Crown above "Indhu"
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  right: isCompact ? 8 : 14,
                                  top: isCompact ? -12 : -15,
                                  width: isCompact ? 26 : 34,
                                  height: isCompact ? 15 : 19,
                                  child: CustomPaint(
                                    painter: _LotusCrownPainter(),
                                  ),
                                ),
                                Text(
                                  displayTitle,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: 'AtelierDisplaySerif',
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w700,
                                    fontSize: titleSize,
                                    color: const Color(0xFF3B0B6E),
                                    height: 1.04,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: isCompact ? 5 : 7),

                          // Hairline-framed tracked subtitle
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: isCompact ? 16 : 26,
                                  height: 1,
                                  color: const Color(0xFFCBBBE4),
                                ),
                                const SizedBox(width: 7),
                                const Text(
                                  'BOUTIQUE MANAGEMENT SYSTEM',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.6,
                                    color: Color(0xFF564D6D),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Container(
                                  width: isCompact ? 16 : 26,
                                  height: 1,
                                  color: const Color(0xFFCBBBE4),
                                ),
                              ],
                            ),
                          ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // User-provided bespoke purple gown, spools & mannequin artwork
            Positioned(
              right: 4,
              bottom: 2,
              top: -10 * scale,
              width: artWidth,
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(22),
                  ),
                  child: Image.asset(
                    'assets/images/atelier_hero.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeroBackdropWavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle dome arch behind the right mannequin & spools
    final archRect = Rect.fromLTWH(w * 0.62, h * 0.08, w * 0.44, h * 1.15);
    final archPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.24),
          const Color(0xFFD4BCFA).withValues(alpha: 0.10),
        ],
      ).createShader(archRect);
    canvas.drawOval(archRect, archPaint);

    // Gentle bottom-left diagonal translucent satin ribbon
    final ribbon = Path()
      ..moveTo(0, h * 0.72)
      ..cubicTo(w * 0.14, h * 0.85, w * 0.28, h * 0.94, w * 0.44, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      ribbon,
      Paint()..color = Colors.white.withValues(alpha: 0.30),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WelcomeGoldSwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFF8B61E),
          Color(0xFFFFCF4A),
          Color(0x00FFCF4A),
        ],
        stops: [0.0, 0.72, 1.0],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height * 0.80)
      ..quadraticBezierTo(size.width * 0.45, 0, size.width, size.height * 0.25)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.45, 0, size.height * 0.98)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WelcomeSparklesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF8B61E)
      ..style = PaintingStyle.fill;

    // Two small accent teardrops beside "Welcome to"
    final drop1 = Path()
      ..moveTo(size.width * 0.15, size.height * 0.50)
      ..quadraticBezierTo(size.width * 0.42, size.height * 0.08, size.width * 0.65, size.height * 0.12)
      ..quadraticBezierTo(size.width * 0.56, size.height * 0.42, size.width * 0.15, size.height * 0.50)
      ..close();
    canvas.drawPath(drop1, paint);

    final drop2 = Path()
      ..moveTo(size.width * 0.30, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.72, size.height * 0.52, size.width * 0.92, size.height * 0.62)
      ..quadraticBezierTo(size.width * 0.74, size.height * 0.85, size.width * 0.30, size.height * 0.72)
      ..close();
    canvas.drawPath(drop2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LotusCrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = const Color(0xFFF6B51B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Center tall lotus petal
    final centerPetal = Path()
      ..moveTo(w * 0.50, h * 0.96)
      ..cubicTo(w * 0.32, h * 0.55, w * 0.36, h * 0.18, w * 0.50, h * 0.04)
      ..cubicTo(w * 0.64, h * 0.18, w * 0.68, h * 0.55, w * 0.50, h * 0.96);
    canvas.drawPath(centerPetal, stroke);

    // Left blooming petal
    final leftPetal = Path()
      ..moveTo(w * 0.48, h * 0.96)
      ..cubicTo(w * 0.22, h * 0.88, w * 0.05, h * 0.55, w * 0.08, h * 0.28)
      ..cubicTo(w * 0.28, h * 0.32, w * 0.40, h * 0.56, w * 0.48, h * 0.96);
    canvas.drawPath(leftPetal, stroke);

    // Right blooming petal
    final rightPetal = Path()
      ..moveTo(w * 0.52, h * 0.96)
      ..cubicTo(w * 0.78, h * 0.88, w * 0.95, h * 0.55, w * 0.92, h * 0.28)
      ..cubicTo(w * 0.72, h * 0.32, w * 0.60, h * 0.56, w * 0.52, h * 0.96);
    canvas.drawPath(rightPetal, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PeriodDropdownChip extends StatelessWidget {
  final _OverviewPeriod selected;
  final ValueChanged<_OverviewPeriod> onSelected;

  const _PeriodDropdownChip({
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_OverviewPeriod>(
      initialValue: selected,
      onSelected: onSelected,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      itemBuilder: (_) => _OverviewPeriod.values
          .map(
            (p) => PopupMenuItem<_OverviewPeriod>(
              value: p,
              child: Row(
                children: [
                  if (p == selected)
                    const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.royalPurple,
                    )
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: 8),
                  Text(
                    p.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: p == selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(AppConstants.pillRadius),
          border: Border.all(color: const Color(0xFFF7C938), width: 1.4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2AF7C938),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 13.5,
              color: AppColors.obsidianDark,
            ),
            const SizedBox(width: 6),
            Text(
              selected.label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.obsidianDark,
              ),
            ),
            const SizedBox(width: 3),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: AppColors.mutedCharcoal,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderGoldSwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x00FFD23F),
          Color(0xBBFFC82C),
          Color(0x44FFDE6B),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..quadraticBezierTo(
        size.width * 0.52,
        0,
        size.width,
        size.height * 0.35,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

String _initialsFor(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) {
    return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}
