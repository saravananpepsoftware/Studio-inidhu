import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/order_model.dart';
import '../../utils/constants.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/order_card.dart';
import 'order_detail_screen.dart';
import 'order_workflow_screen.dart';

/// Orders Management screen with search and status filters.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  OrderStatus? _selectedStatus;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final currency = controller.billingService.currencySymbol;
    final orders = controller.orderService.searchAndFilter(
      query: _searchCtrl.text,
      status: _selectedStatus,
    );

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OrderWorkflowScreen()),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New Order'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.crimsonRed,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ResponsivePageBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Column(
                children: [
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText:
                          'Search by Order ID, CUS-ID, or customer name...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _OrderStatusFilterGrid(
                    selectedStatus: _selectedStatus,
                    onSelected: (status) =>
                        setState(() => _selectedStatus = status),
                  ),
                ],
              ),
            ),
            Expanded(
              child: orders.isEmpty
                  ? EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No orders found',
                      message:
                          'Adjust your filter or start a new bespoke tailoring order.',
                      actionLabel: 'Create New Order',
                      onAction: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const OrderWorkflowScreen(),
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isTablet = constraints.maxWidth >=
                            AppConstants.tabletBreakpoint;
                        if (!isTablet) {
                          return ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                            itemCount: orders.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, idx) => OrderCard(
                              order: orders[idx],
                              currencySymbol: currency,
                              onTap: () => _openOrder(orders[idx]),
                            ),
                          );
                        }
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 190,
                          ),
                          itemCount: orders.length,
                          itemBuilder: (_, idx) => OrderCard(
                            order: orders[idx],
                            currencySymbol: currency,
                            onTap: () => _openOrder(orders[idx]),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openOrder(OrderModel order) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderDetailScreen(orderId: order.id),
      ),
    );
  }
}

class _OrderStatusFilterGrid extends StatelessWidget {
  final OrderStatus? selectedStatus;
  final ValueChanged<OrderStatus?> onSelected;

  const _OrderStatusFilterGrid({
    required this.selectedStatus,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final items = <OrderStatus?>[null, ...OrderStatus.values];
    const cols = 3;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i += cols) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (var j = 0; j < cols; j++) ...[
                if (j > 0) const SizedBox(width: 8),
                Expanded(
                  child: i + j < items.length
                      ? _buildButton(items[i + j])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildButton(OrderStatus? status) {
    final isSelected = selectedStatus == status;
    final label = status?.label ?? 'All';

    return Material(
      color: isSelected ? AppColors.royalPurple : Colors.white,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: () => onSelected(status),
        borderRadius: BorderRadius.circular(11),
        child: Container(
          height: 38,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: isSelected
                  ? AppColors.royalPurple
                  : AppColors.lavenderBorder,
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.obsidianDark,
            ),
          ),
        ),
      ),
    );
  }
}

