import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/fabric_model.dart';
import '../../models/measurement_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/order_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/punched_spec_cards.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';
import '../fabrics/customer_fabric_screen.dart';
import '../measurements/measurement_comparison_sheet.dart';
import '../measurements/measurement_history_screen.dart';
import '../measurements/trial_size_selection_screen.dart';
import '../orders/order_detail_screen.dart';
import '../orders/order_workflow_screen.dart';
import 'customer_edit_sheet.dart';

/// Complete 5-tab Customer Profile: Overview, Measurements, Orders, Fabric Inventory, History.
class CustomerProfileScreen extends StatefulWidget {
  final String customerId;
  final int initialTabIndex;

  const CustomerProfileScreen({
    super.key,
    required this.customerId,
    this.initialTabIndex = 0,
  });

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 4),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final customer =
        controller.customerService.getByCustomerId(widget.customerId);

    if (customer == null) {
      return Scaffold(
        backgroundColor: AppColors.softIvory,
        appBar: AppBar(title: const Text('Customer Profile')),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Customer not found',
          message: 'This customer record may have been removed.',
        ),
      );
    }

    final records =
        controller.measurementService.recordsForCustomer(customer.customerId);
    final latestMeasurement =
        controller.measurementService.latestForCustomer(customer.customerId);
    final orders =
        controller.orderService.ordersForCustomer(customer.customerId);
    final customerFabrics =
        controller.measurementService.fabricsForCustomer(customer.customerId);
    final swatches =
        controller.fabricService.swatchesForCustomer(customer.customerId);

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: AppBar(
        title: Text(customer.name),
        actions: [
          IconButton(
            tooltip: 'Edit customer',
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => CustomerEditSheet(customer: customer),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: AppColors.crimsonRed,
          unselectedLabelColor: AppColors.mutedCharcoal,
          indicatorColor: AppColors.crimsonRed,
          indicatorWeight: 2.5,
          labelStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Measurements'),
            Tab(text: 'Orders'),
            Tab(text: 'Fabric Inventory'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: ResponsivePageBody(
        child: TabBarView(
          controller: _tabController,
          children: [
            _OverviewTab(
              customer: customer,
              latestMeasurement: latestMeasurement,
              orderCount: orders.length,
              onCreateOrder: () => _startOrder(context, customer),
              onUpdateMeasurements: () => _openMeasurementsFlow(context, customer),
              onEditCustomer: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => CustomerEditSheet(customer: customer),
              ),
            ),
            _MeasurementsTab(
              customer: customer,
              latest: latestMeasurement,
              allRecords: records,
              onEditMeasurements: () => _openMeasurementsFlow(context, customer),
              onViewHistory: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      MeasurementHistoryScreen(customer: customer),
                ),
              ),
              onCompare: () {
                if (records.length < 2) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'At least 2 measurement records are needed to compare.',
                      ),
                    ),
                  );
                  return;
                }
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => MeasurementComparisonSheet(
                    customer: customer,
                    records: records,
                  ),
                );
              },
            ),
            _OrdersTab(
              customer: customer,
              orders: orders,
              currencySymbol: controller.billingService.currencySymbol,
              onCreateOrder: () => _startOrder(context, customer),
            ),
            _FabricInventoryTab(
              customer: customer,
              customerFabrics: customerFabrics,
              swatches: swatches,
              onAddFabric: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CustomerFabricScreen(customer: customer),
                ),
              ),
            ),
            _HistoryTab(
              customer: customer,
              records: records,
              orders: orders,
              customerFabrics: customerFabrics,
              swatches: swatches,
              currencySymbol: controller.billingService.currencySymbol,
            ),
          ],
        ),
      ),
    );
  }

  void _startOrder(BuildContext context, CustomerModel customer) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderWorkflowScreen(initialCustomer: customer),
      ),
    );
  }

  void _openMeasurementsFlow(BuildContext context, CustomerModel customer) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TrialSizeSelectionScreen(customer: customer),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final CustomerModel customer;
  final MeasurementModel? latestMeasurement;
  final int orderCount;
  final VoidCallback onCreateOrder;
  final VoidCallback onUpdateMeasurements;
  final VoidCallback onEditCustomer;

  const _OverviewTab({
    required this.customer,
    required this.latestMeasurement,
    required this.orderCount,
    required this.onCreateOrder,
    required this.onUpdateMeasurements,
    required this.onEditCustomer,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CustomerIdCardVisual(customer: customer),
        const SizedBox(height: 14),
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge.neutral(customer.customerId),
                  StatusBadge(
                    label: customer.whatsappVerified
                        ? 'WhatsApp Verified'
                        : customer.whatsappStatus,
                    foregroundColor: customer.whatsappVerified
                        ? AppColors.statusConfirmed
                        : AppColors.mutedCharcoal,
                    backgroundColor: customer.whatsappVerified
                        ? AppColors.statusConfirmedBg
                        : AppColors.statusNeutralBg,
                  ),
                  StatusBadge(
                    label: customer.isActive ? 'Active' : 'Inactive',
                    foregroundColor: customer.isActive
                        ? AppColors.statusConfirmed
                        : AppColors.mutedCharcoal,
                    backgroundColor: customer.isActive
                        ? AppColors.statusConfirmedBg
                        : AppColors.statusNeutralBg,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                customer.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Registered ${AppFormatters.date(customer.createdAt)} • $orderCount Orders',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.subtleText,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 14),
              _DetailRow(label: 'Primary Contact', value: customer.primaryContact),
              if (customer.secondaryContact.isNotEmpty)
                _DetailRow(
                  label: 'Secondary Contact',
                  value: customer.secondaryContact,
                ),
              _DetailRow(
                label: 'WhatsApp',
                value: customer.whatsappNumber.isEmpty
                    ? 'Not provided'
                    : customer.whatsappNumber,
              ),
              _DetailRow(
                label: 'Shipping Address',
                value: customer.address.isEmpty
                    ? 'Not provided'
                    : customer.address,
              ),
              if (latestMeasurement != null)
                _DetailRow(
                  label: 'Standard Sizes',
                  value:
                      'Top ${latestMeasurement!.trialTopSize} • Bottom ${latestMeasurement!.trialBottomSize}',
                ),
              if (customer.notes.isNotEmpty)
                _DetailRow(label: 'Notes', value: customer.notes),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tailoring & Atelier Preferences',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _DetailRow(
                label: 'Tailoring Style',
                value: customer.tailoringPreferences.isEmpty
                    ? 'Standard boutique finish'
                    : customer.tailoringPreferences,
              ),
              _DetailRow(
                label: 'Lining Preference',
                value: customer.liningPreferences.isEmpty
                    ? 'Not specified'
                    : customer.liningPreferences,
              ),
              _DetailRow(
                label: 'Shawl Preference',
                value: customer.shawlPreferences.isEmpty
                    ? 'Not specified'
                    : customer.shawlPreferences,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Create New Order',
          icon: Icons.add_shopping_cart_outlined,
          onPressed: onCreateOrder,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: 'Update Measurements',
                icon: Icons.straighten_rounded,
                expand: true,
                onPressed: onUpdateMeasurements,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SecondaryButton(
                label: 'Edit Profile',
                icon: Icons.edit_outlined,
                expand: true,
                onPressed: onEditCustomer,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MeasurementsTab extends StatefulWidget {
  final CustomerModel customer;
  final MeasurementModel? latest;
  final List<MeasurementModel> allRecords;
  final VoidCallback onEditMeasurements;
  final VoidCallback onViewHistory;
  final VoidCallback onCompare;

  const _MeasurementsTab({
    required this.customer,
    required this.latest,
    required this.allRecords,
    required this.onEditMeasurements,
    required this.onViewHistory,
    required this.onCompare,
  });

  @override
  State<_MeasurementsTab> createState() => _MeasurementsTabState();
}

class _MeasurementsTabState extends State<_MeasurementsTab> {
  String? _selectedRecordId;

  @override
  Widget build(BuildContext context) {
    final latest = widget.latest;
    final allRecords = widget.allRecords;

    if (latest == null) {
      return EmptyState(
        icon: Icons.straighten_rounded,
        title: 'No measurements recorded',
        message:
            'Select trial sample sizes and enter Top & Bottom measurements for ${widget.customer.name}.',
        actionLabel: 'Take Measurements',
        onAction: widget.onEditMeasurements,
      );
    }

    final displayed = allRecords.firstWhere(
      (r) => r.id == _selectedRecordId,
      orElse: () => latest,
    );
    final topMap = displayed.topMeasurements.toMap();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge.neutral(displayed.recordId),
                  if (displayed.isStandard)
                    StatusBadge.highlight('Standard Profile'),
                  if (displayed.isEdited) StatusBadge.highlight('(edited)'),
                  Text(
                    'First: ${AppFormatters.date(displayed.firstCreatedDate)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.subtleText,
                    ),
                  ),
                ],
              ),
              if (allRecords.isNotEmpty) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: displayed.id,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Quick View Measurement Date',
                    isDense: true,
                  ),
                  items: [
                    for (final r in allRecords)
                      DropdownMenuItem(
                        value: r.id,
                        child: Text(
                          '${AppFormatters.date(r.measurementDate)} — ${r.label} (${r.recordId})',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                  ],
                  onChanged: (val) => setState(() => _selectedRecordId = val),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  _SizeChip(label: 'Top Trial', value: displayed.trialTopSize),
                  const SizedBox(width: 10),
                  _SizeChip(
                    label: 'Bottom Trial',
                    value: displayed.trialBottomSize,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SecondaryButton(
                    label: 'Edit Measurements',
                    icon: Icons.edit_outlined,
                    height: 40,
                    onPressed: widget.onEditMeasurements,
                  ),
                  SecondaryButton(
                    label: 'History (${allRecords.length})',
                    icon: Icons.history_rounded,
                    height: 40,
                    onPressed: widget.onViewHistory,
                  ),
                  SecondaryButton(
                    label: 'Compare',
                    icon: Icons.compare_arrows_rounded,
                    height: 40,
                    onPressed: widget.onCompare,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Punched Spec Sheet Image in Customer Inventory ("final pic")
        PunchedMeasurementCard(customer: widget.customer, record: displayed),
        const SizedBox(height: 14),
        for (final section in TopMeasurements.sections) ...[
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                for (final spec in TopMeasurements.specs
                    .where((s) => s.section == section))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayed.editedFields.contains(spec.key)
                                ? '${spec.label} (edited)'
                                : spec.label,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: displayed.editedFields.contains(spec.key)
                                  ? AppColors.crimsonRed
                                  : AppColors.mutedCharcoal,
                              fontWeight:
                                  displayed.editedFields.contains(spec.key)
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                            ),
                          ),
                        ),
                        Text(
                          AppFormatters.inches(topMap[spec.key] ?? 0),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.charcoalBlack,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bottom Measurements',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              _DetailRow(
                label: displayed.editedFields.contains('pantLength')
                    ? 'Pant Length (edited)'
                    : 'Pant Length',
                value: AppFormatters.inches(
                  displayed.bottomMeasurements.pantLength,
                ),
              ),
              _DetailRow(
                label: displayed.editedFields.contains('elasticMeasurement')
                    ? 'Elastic Measurement (edited)'
                    : 'Elastic Measurement',
                value: AppFormatters.inches(
                  displayed.bottomMeasurements.elasticMeasurement,
                ),
              ),
              for (final custom in displayed.bottomMeasurements.customFields)
                _DetailRow(
                  label: custom.label,
                  value: AppFormatters.inches(custom.value),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OrdersTab extends StatelessWidget {
  final CustomerModel customer;
  final List<dynamic> orders;
  final String currencySymbol;
  final VoidCallback onCreateOrder;

  const _OrdersTab({
    required this.customer,
    required this.orders,
    required this.currencySymbol,
    required this.onCreateOrder,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders yet',
        message: 'Start a bespoke order for ${customer.name}.',
        actionLabel: 'Create Order',
        onAction: onCreateOrder,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, idx) {
        final order = orders[idx];
        return OrderCard(
          order: order,
          currencySymbol: currencySymbol,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => OrderDetailScreen(orderId: order.id),
            ),
          ),
        );
      },
    );
  }
}

class _FabricInventoryTab extends StatelessWidget {
  final CustomerModel customer;
  final List<dynamic> customerFabrics;
  final List<FabricSwatchModel> swatches;
  final VoidCallback onAddFabric;

  const _FabricInventoryTab({
    required this.customer,
    required this.customerFabrics,
    required this.swatches,
    required this.onAddFabric,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Customer-Owned Fabrics',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            SecondaryButton(
              label: 'Add Fabric',
              icon: Icons.add_photo_alternate_outlined,
              height: 40,
              onPressed: onAddFabric,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (customerFabrics.isEmpty)
          AtelierCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  const Text(
                    'No customer-owned fabric recorded yet.',
                    style: TextStyle(color: AppColors.mutedCharcoal),
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    label: 'Record Customer Fabric',
                    onPressed: onAddFabric,
                  ),
                ],
              ),
            ),
          )
        else
          for (final cf in customerFabrics) ...[
            AtelierCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (cf.topFabricImage.isNotEmpty)
                        CustomerFabricPhotoVisual(
                          imageKey: cf.topFabricImage,
                          width: 60,
                          height: 60,
                        ),
                      if (cf.bottomFabricImage.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        CustomerFabricPhotoVisual(
                          imageKey: cf.bottomFabricImage,
                          width: 60,
                          height: 60,
                        ),
                      ],
                      if (cf.shawlFabricImage.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        CustomerFabricPhotoVisual(
                          imageKey: cf.shawlFabricImage,
                          width: 60,
                          height: 60,
                        ),
                      ],
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cf.fabricDescription,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${cf.fabricType} • Total ${AppFormatters.meters(cf.totalFabricMeters)}',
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
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Top Fabric',
                    value:
                        '${AppFormatters.meters(cf.topLength)} × ${AppFormatters.cleanNumber(cf.topWidth)}" width',
                  ),
                  _DetailRow(
                    label: 'Bottom Fabric',
                    value:
                        '${AppFormatters.meters(cf.bottomLength)} × ${AppFormatters.cleanNumber(cf.bottomWidth)}" width',
                  ),
                  if (cf.shawlLength > 0)
                    _DetailRow(
                      label: 'Shawl Fabric',
                      value:
                          '${AppFormatters.meters(cf.shawlLength)} × ${AppFormatters.cleanNumber(cf.shawlWidth)}" width',
                    ),
                  _DetailRow(
                    label: 'Top Lining',
                    value: cf.liningAvailable
                        ? 'Yes (${AppFormatters.meters(cf.liningQuantity)})'
                        : 'No',
                  ),
                  _DetailRow(
                    label: 'Pant Lining',
                    value: cf.pantLiningAvailable
                        ? 'Yes (${AppFormatters.meters(cf.pantLiningQuantity)})'
                        : 'No',
                  ),
                  if (cf.neckDesign.isNotEmpty || cf.sleeveDesign.isNotEmpty)
                    _DetailRow(
                      label: 'Neck / Sleeve',
                      value: '${cf.neckDesign} • ${cf.sleeveDesign}',
                    ),
                  if (cf.pantType.isNotEmpty)
                    _DetailRow(label: 'Pant Type', value: cf.pantType),
                  if (cf.forTailorNotes.isNotEmpty)
                    _DetailRow(label: 'For Tailor', value: cf.forTailorNotes),
                  if (cf.notes.isNotEmpty)
                    _DetailRow(label: 'Notes', value: cf.notes),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 12),
        const Text(
          'Trial Swatches Issued (~1m)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (swatches.isEmpty)
          const AtelierCard(
            child: Text(
              'No trial swatches issued to this customer.',
              style: TextStyle(color: AppColors.mutedCharcoal),
            ),
          )
        else
          for (final sw in swatches) ...[
            AtelierCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${sw.fabricName} (${sw.fabricCode})',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${AppFormatters.meters(sw.trialLengthMeters)} • ${AppFormatters.date(sw.issuedDate)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.mutedCharcoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge.swatchStatus(sw.status),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _HistoryTab extends StatelessWidget {
  final CustomerModel customer;
  final List<MeasurementModel> records;
  final List<dynamic> orders;
  final List<dynamic> customerFabrics;
  final List<FabricSwatchModel> swatches;
  final String currencySymbol;

  const _HistoryTab({
    required this.customer,
    required this.records,
    required this.orders,
    required this.customerFabrics,
    required this.swatches,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final events = <({DateTime date, String title, String subtitle, IconData icon})>[
      (
        date: customer.createdAt,
        title: 'Customer Registered (${customer.customerId})',
        subtitle: 'Profile created at Studio Inidhu',
        icon: Icons.person_add_alt_1_outlined,
      ),
      for (final r in records)
        (
          date: r.measurementDate,
          title: '${r.label} (${r.recordId})',
          subtitle:
              'Top ${r.trialTopSize} / Bottom ${r.trialBottomSize} • Chest ${AppFormatters.inches(r.topMeasurements.chest)}',
          icon: Icons.straighten_rounded,
        ),
      for (final o in orders)
        (
          date: o.orderDate,
          title: 'Order ${o.orderId} (${o.orderStatus.label})',
          subtitle:
              '${o.garmentSummary} • ${AppFormatters.currency(o.billing.totalAmount, symbol: currencySymbol)}',
          icon: Icons.receipt_long_outlined,
        ),
      for (final f in customerFabrics)
        (
          date: f.recordedAt ?? customer.createdAt,
          title: 'Customer Fabric Recorded',
          subtitle:
              '${f.fabricDescription} (${AppFormatters.meters(f.totalFabricMeters)})',
          icon: Icons.layers_outlined,
        ),
      for (final sw in swatches)
        (
          date: sw.issuedDate,
          title: '${sw.status.label}: ${sw.fabricCode}',
          subtitle: '${sw.fabricName} (${AppFormatters.meters(sw.trialLengthMeters)})',
          icon: Icons.style_outlined,
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final ev = events[idx];
        return AtelierCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.softIvory,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(ev.icon, size: 18, color: AppColors.charcoalBlack),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppFormatters.date(ev.date),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.crimsonRed,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ev.title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ev.subtitle,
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
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.subtleText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoalBlack,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SizeChip extends StatelessWidget {
  final String label;
  final String value;

  const _SizeChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.softIvory,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.warmGreige),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: AppColors.subtleText),
            ),
            const SizedBox(height: 2),
            Text(
              'Size $value',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.charcoalBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
