import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_fabric_model.dart';
import '../../models/customer_model.dart';
import '../../models/fabric_model.dart';
import '../../models/garment_model.dart';
import '../../models/lining_model.dart';
import '../../models/measurement_model.dart';
import '../../models/order_model.dart';
import '../../models/shawl_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fabric_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/punched_spec_cards.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';
import '../fabrics/add_fabric_screen.dart';
import '../fabrics/customer_fabric_screen.dart';
import '../fabrics/fabric_inventory_flow_pane.dart';
import '../fabrics/qr_scanner_screen.dart';
import '../measurements/measurement_comparison_sheet.dart';
import '../measurements/measurement_history_screen.dart';
import '../measurements/top_measurements_screen.dart';
import '../measurements/trial_size_selection_screen.dart';
import '../orders/order_detail_screen.dart';
import '../orders/order_workflow_screen.dart';

/// Complete 6-section Customer Profile with Left Slide-Out Sidebar Menu:
/// Overview, Measurements, Fabric Details, Final & PDF, Fabric Inventory, History.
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

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int _selectedIndex;
  FabricFlowFinalSnapshot? _fabricFinalSnapshot;

  static const List<_ProfileSectionMeta> _sections = [
    _ProfileSectionMeta(
      label: 'Overview',
      subtitle: 'Client ID, stats & actions',
      icon: Icons.person_outline_rounded,
    ),
    _ProfileSectionMeta(
      label: 'Measurements',
      subtitle: 'Top & bottom punched spec',
      icon: Icons.straighten_rounded,
    ),
    _ProfileSectionMeta(
      label: 'Fabric Details',
      subtitle: 'In-house & customer fabrics',
      icon: Icons.design_services_outlined,
    ),
    _ProfileSectionMeta(
      label: 'Final & PDF',
      subtitle: 'Summary, photos & PDF export',
      icon: Icons.picture_as_pdf_outlined,
    ),
    _ProfileSectionMeta(
      label: 'Fabric Inventory',
      subtitle: 'Customer fabrics & swatches',
      icon: Icons.inventory_2_outlined,
    ),
    _ProfileSectionMeta(
      label: 'History',
      subtitle: 'Orders, fabrics & timeline',
      icon: Icons.history_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex.clamp(0, _sections.length - 1);
  }

  void _selectSection(int index) {
    setState(() => _selectedIndex = index);
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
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
    final activeSection = _sections[_selectedIndex];
    final badges = <String?>[
      orders.isEmpty ? null : '${orders.length} orders',
      records.isEmpty ? null : '${records.length}',
      null,
      null,
      (customerFabrics.length + swatches.length) == 0
          ? null
          : '${customerFabrics.length + swatches.length}',
      orders.isEmpty && records.isEmpty
          ? null
          : '${orders.length + records.length}',
    ];
    final latestOrder = orders.isNotEmpty ? orders.first : null;
    final finalSnapshot = _fabricFinalSnapshot ??
        (latestOrder != null
            ? FabricFlowFinalSnapshot(
                source: latestOrder.fabricSource,
                customer: customer,
                measurement: latestOrder.measurements ?? latestMeasurement,
                selectedFabrics: latestOrder.selectedFabrics,
                customerFabric: latestOrder.customerFabrics.isNotEmpty
                    ? latestOrder.customerFabrics.first
                    : (customerFabrics.isNotEmpty
                        ? customerFabrics.first
                        : null),
                garments: latestOrder.garments,
                lining: latestOrder.lining,
                shawl: latestOrder.shawl,
                consumption: latestOrder.consumption,
                billing: latestOrder.billing,
              )
            : FabricFlowFinalSnapshot(
                source: customer.preferredFabricSource ?? FabricSource.inHouse,
                customer: customer,
                measurement: latestMeasurement,
                selectedFabrics: const <SelectedFabricItem>[],
                customerFabric:
                    customerFabrics.isNotEmpty ? customerFabrics.first : null,
                garments: const <GarmentModel>[],
                lining: const LiningModel(),
                shawl: const ShawlModel(),
                consumption: const FabricConsumptionSummary(
                  initialAvailable: 0,
                  additionalFabricReceived: 0,
                  fabricConsumed: 0,
                  returnExcessToCustomer: false,
                ),
                billing: const BillingModel(),
              ));

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.softIvory,
      drawer: _CustomerProfileSidebar(
        customer: customer,
        sections: _sections,
        badges: badges,
        selectedIndex: _selectedIndex,
        onSelectSection: _selectSection,
      ),
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: InkWell(
          key: const Key('profile_slide_menu_btn'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => _scaffoldKey.currentState?.openDrawer(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.royalPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.menu_rounded,
                    size: 19,
                    color: AppColors.royalPurple,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        customer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            activeSection.icon,
                            size: 12.5,
                            color: AppColors.royalPurple,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              activeSection.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.royalPurple,
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 15,
                            color: AppColors.royalPurple,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ResponsivePageBody(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _OverviewTab(
              customer: customer,
              records: records,
              latestMeasurement: latestMeasurement,
              orders: orders,
              customerFabrics: customerFabrics,
              swatches: swatches,
              currencySymbol: controller.billingService.currencySymbol,
              onCreateOrder: () => _startOrder(context, customer),
              onOpenSection: _selectSection,
            ),
            _MeasurementsTab(
              customer: customer,
              latest: latestMeasurement,
              allRecords: records,
              onEditMeasurementRecord: (record) => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopMeasurementsScreen(
                    customer: customer,
                    trialTopSize: record.trialTopSize,
                    trialBottomSize: record.trialBottomSize,
                    initialTop: record.topMeasurements,
                    initialBottom: record.bottomMeasurements,
                  ),
                ),
              ),
              onNewTrialMeasurements: () =>
                  _openMeasurementsFlow(context, customer),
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
            FabricInventoryFlowPane(
              fixedCustomer: customer,
              latestMeasurement: latestMeasurement,
              fabricSource:
                  customer.preferredFabricSource ?? FabricSource.inHouse,
              askSourceFirst: true,
              showFinalStepInline: false,
              initialSavedOrder: latestOrder,
              onSourceChanged: (src) {
                if (customer.preferredFabricSource != src) {
                  controller.customerService.updateCustomer(
                    customer.copyWith(preferredFabricSource: src),
                  );
                }
              },
              onSnapshotChanged: (snap) =>
                  setState(() => _fabricFinalSnapshot = snap),
              onOpenFinalPdf: () => _selectSection(3),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: FabricFinalPdfView(
                snapshot: finalSnapshot,
                onEditFabricDetails: () => _selectSection(2),
              ),
            ),
            _FabricInventoryTab(
              customer: customer,
              customerFabrics: customerFabrics,
              swatches: swatches,
              onAddOwnFabric: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CustomerFabricScreen(customer: customer),
                ),
              ),
              onAddInHouseFabric: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => _InHouseFabricForCustomerSheet(
                  customer: customer,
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

class _OverviewTab extends StatefulWidget {
  final CustomerModel customer;
  final List<MeasurementModel> records;
  final MeasurementModel? latestMeasurement;
  final List<OrderModel> orders;
  final List<CustomerFabricModel> customerFabrics;
  final List<FabricSwatchModel> swatches;
  final String currencySymbol;
  final VoidCallback onCreateOrder;
  final ValueChanged<int> onOpenSection;

  const _OverviewTab({
    required this.customer,
    required this.records,
    required this.latestMeasurement,
    required this.orders,
    required this.customerFabrics,
    required this.swatches,
    required this.currencySymbol,
    required this.onCreateOrder,
    required this.onOpenSection,
  });

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab> {
  final _contactFormKey = GlobalKey<FormState>();
  final _prefsFormKey = GlobalKey<FormState>();
  final _measFormKey = GlobalKey<FormState>();
  bool _editingContact = false;
  bool _editingPrefs = false;
  bool _editingMeasurements = false;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _primaryCtrl;
  late final TextEditingController _secondaryCtrl;
  late final TextEditingController _whatsappCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _tailoringPrefCtrl;
  late final TextEditingController _liningPrefCtrl;
  late final TextEditingController _shawlPrefCtrl;
  final Map<String, TextEditingController> _topMeasCtrls = {};
  late final TextEditingController _pantLengthCtrl;
  late final TextEditingController _elasticCtrl;
  late final TextEditingController _measNotesCtrl;
  final List<TextEditingController> _customMeasCtrls = [];
  String _trialTopSize = 'M';
  String _trialBottomSize = 'M';
  late bool _whatsappVerified;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _primaryCtrl = TextEditingController();
    _secondaryCtrl = TextEditingController();
    _whatsappCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
    _notesCtrl = TextEditingController();
    _tailoringPrefCtrl = TextEditingController();
    _liningPrefCtrl = TextEditingController();
    _shawlPrefCtrl = TextEditingController();
    for (final spec in TopMeasurements.specs) {
      _topMeasCtrls[spec.key] = TextEditingController();
    }
    _pantLengthCtrl = TextEditingController();
    _elasticCtrl = TextEditingController();
    _measNotesCtrl = TextEditingController();
    _syncControllers();
    _syncMeasurementControllers();
  }

  void _syncControllers() {
    final c = widget.customer;
    _nameCtrl.text = c.name;
    _primaryCtrl.text = c.primaryContact;
    _secondaryCtrl.text = c.secondaryContact;
    _whatsappCtrl.text = c.whatsappNumber;
    _addressCtrl.text = c.address;
    _notesCtrl.text = c.notes;
    _tailoringPrefCtrl.text = c.tailoringPreferences;
    _liningPrefCtrl.text = c.liningPreferences;
    _shawlPrefCtrl.text = c.shawlPreferences;
    _whatsappVerified = c.whatsappVerified;
    _isActive = c.isActive;
  }

  void _syncMeasurementControllers() {
    final m = widget.latestMeasurement;
    for (final ctrl in _customMeasCtrls) {
      ctrl.dispose();
    }
    _customMeasCtrls.clear();
    if (m == null) return;
    _trialTopSize = m.trialTopSize;
    _trialBottomSize = m.trialBottomSize;
    final topMap = m.topMeasurements.toMap();
    for (final spec in TopMeasurements.specs) {
      _topMeasCtrls[spec.key]?.text =
          AppFormatters.cleanNumber(topMap[spec.key] ?? 0);
    }
    _pantLengthCtrl.text =
        AppFormatters.cleanNumber(m.bottomMeasurements.pantLength);
    _elasticCtrl.text =
        AppFormatters.cleanNumber(m.bottomMeasurements.elasticMeasurement);
    for (final cf in m.bottomMeasurements.customFields) {
      _customMeasCtrls.add(
        TextEditingController(text: AppFormatters.cleanNumber(cf.value)),
      );
    }
    _measNotesCtrl.clear();
  }

  @override
  void didUpdateWidget(covariant _OverviewTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.customer != widget.customer &&
        !_editingContact &&
        !_editingPrefs) {
      _syncControllers();
    }
    if (oldWidget.latestMeasurement != widget.latestMeasurement &&
        !_editingMeasurements) {
      _syncMeasurementControllers();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _primaryCtrl.dispose();
    _secondaryCtrl.dispose();
    _whatsappCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    _tailoringPrefCtrl.dispose();
    _liningPrefCtrl.dispose();
    _shawlPrefCtrl.dispose();
    for (final ctrl in _topMeasCtrls.values) {
      ctrl.dispose();
    }
    _pantLengthCtrl.dispose();
    _elasticCtrl.dispose();
    _measNotesCtrl.dispose();
    for (final ctrl in _customMeasCtrls) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _saveMeasurements() {
    final latest = widget.latestMeasurement;
    if (latest == null) return;
    if (!(_measFormKey.currentState?.validate() ?? false)) return;

    final topValues = <String, double>{};
    for (final spec in TopMeasurements.specs) {
      topValues[spec.key] =
          double.tryParse(_topMeasCtrls[spec.key]?.text.trim() ?? '') ?? 0;
    }
    final updatedTop = TopMeasurements.fromMap(
      topValues,
      fieldNotes: Map.from(latest.topMeasurements.fieldNotes),
    );
    final existingCustom = latest.bottomMeasurements.customFields;
    final updatedBottom = BottomMeasurements(
      pantLength: double.tryParse(_pantLengthCtrl.text.trim()) ?? 0,
      elasticMeasurement: double.tryParse(_elasticCtrl.text.trim()) ?? 0,
      customFields: [
        for (var i = 0; i < existingCustom.length; i++)
          existingCustom[i].copyWith(
            value: i < _customMeasCtrls.length
                ? (double.tryParse(_customMeasCtrls[i].text.trim()) ??
                    existingCustom[i].value)
                : existingCustom[i].value,
          ),
      ],
      fieldNotes: Map.from(latest.bottomMeasurements.fieldNotes),
    );

    final record = AtelierScope.read(context)
        .measurementService
        .saveMeasurementRecord(
          customerId: widget.customer.customerId,
          trialTopSize: _trialTopSize,
          trialBottomSize: _trialBottomSize,
          topMeasurements: updatedTop,
          bottomMeasurements: updatedBottom,
          notes: _measNotesCtrl.text.trim(),
          isStandard: latest.isStandard,
        );
    setState(() => _editingMeasurements = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved updated measurements (${record.recordId}) for ${widget.customer.name}.',
        ),
      ),
    );
  }

  void _saveContact() {
    if (!(_contactFormKey.currentState?.validate() ?? false)) return;
    final updated = widget.customer.copyWith(
      name: _nameCtrl.text.trim(),
      primaryContact: _primaryCtrl.text.trim(),
      secondaryContact: _secondaryCtrl.text.trim(),
      whatsappNumber: _whatsappCtrl.text.trim().isEmpty
          ? _primaryCtrl.text.trim()
          : _whatsappCtrl.text.trim(),
      whatsappVerified: _whatsappVerified,
      whatsappStatus:
          _whatsappVerified ? 'Accessible on WhatsApp' : 'Unverified',
      address: _addressCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      isActive: _isActive,
    );
    AtelierScope.read(context).customerService.updateCustomer(updated);
    setState(() => _editingContact = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Updated contact details for ${updated.name}.')),
    );
  }

  void _savePreferences() {
    if (!(_prefsFormKey.currentState?.validate() ?? false)) return;
    final updated = widget.customer.copyWith(
      tailoringPreferences: _tailoringPrefCtrl.text.trim(),
      liningPreferences: _liningPrefCtrl.text.trim(),
      shawlPreferences: _shawlPrefCtrl.text.trim(),
    );
    AtelierScope.read(context).customerService.updateCustomer(updated);
    setState(() => _editingPrefs = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Updated preferences for ${updated.name}.')),
    );
  }

  Future<void> _deleteCustomer() async {
    final confirm = await ConfirmationDialog.show(
      context,
      title: 'Delete Customer?',
      message:
          'Remove ${widget.customer.name} (${widget.customer.customerId}) from the active customer directory?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirm || !mounted) return;
    AtelierScope.read(context)
        .customerService
        .deleteCustomer(widget.customer.id);
    Navigator.of(context).pop();
  }

  Widget _sectionCardHeader({
    required IconData icon,
    required String title,
    Widget? trailing,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.royalPurple.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: AppColors.royalPurple),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.obsidianDark,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing,
            ],
          ],
        ),
        const SizedBox(height: 12),
        const Divider(height: 1),
        const SizedBox(height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final customer = widget.customer;
    final latest = widget.latestMeasurement;
    final totalBilled = widget.orders.fold<double>(
      0,
      (sum, o) => sum + o.billing.totalAmount,
    );
    final totalOwnMeters = widget.customerFabrics.fold<double>(
      0,
      (sum, f) => sum + f.totalFabricMeters,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CustomerIdCardVisual(customer: customer),
        const SizedBox(height: 12),

        // Quick 2x2 Summary Grid (aligned equal-width KPI tiles)
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth < 540;
            final tiles = [
              _OverviewStatTile(
                icon: Icons.straighten_rounded,
                label: 'Measurements',
                value: '${widget.records.length}',
                caption: latest == null
                    ? 'Not taken'
                    : 'Top ${latest.trialTopSize} • Bot ${latest.trialBottomSize}',
                onTap: () => widget.onOpenSection(1),
              ),
              _OverviewStatTile(
                icon: Icons.inventory_2_outlined,
                label: 'Own Fabrics',
                value: '${widget.customerFabrics.length}',
                caption: '${totalOwnMeters.toStringAsFixed(1)} m recorded',
                onTap: () => widget.onOpenSection(4),
              ),
              _OverviewStatTile(
                icon: Icons.style_outlined,
                label: 'Trial Swatches',
                value: '${widget.swatches.length}',
                caption: widget.swatches.isEmpty
                    ? 'None issued'
                    : '${widget.swatches.where((s) => s.status == SwatchStatus.selected).length} selected',
                onTap: () => widget.onOpenSection(4),
              ),
              _OverviewStatTile(
                icon: Icons.receipt_long_outlined,
                label: 'Orders',
                value: '${widget.orders.length}',
                caption: totalBilled > 0
                    ? AppFormatters.currency(
                        totalBilled,
                        symbol: widget.currencySymbol,
                      )
                    : 'No orders yet',
                onTap: () => widget.onOpenSection(5),
              ),
            ];
            if (twoCol) {
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: tiles[0]),
                      const SizedBox(width: 10),
                      Expanded(child: tiles[1]),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: tiles[2]),
                      const SizedBox(width: 10),
                      Expanded(child: tiles[3]),
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                for (var i = 0; i < tiles.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: tiles[i]),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 14),

        // 1. Contact & Profile Details (complete aligned table + separate inline Edit)
        AtelierCard(
          child: Form(
            key: _contactFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionCardHeader(
                  icon: Icons.person_outline_rounded,
                  title: 'Contact & Profile Details',
                  trailing: _editingContact
                      ? null
                      : SecondaryButton(
                          key: const Key('overview_edit_contact_btn'),
                          label: 'Edit Contact',
                          icon: Icons.edit_outlined,
                          height: 34,
                          onPressed: () {
                            _syncControllers();
                            setState(() => _editingContact = true);
                          },
                        ),
                ),
                if (_editingContact) ...[
                  TextFormField(
                    controller: _nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Customer Name *'),
                    validator: (v) => AppValidators.requiredText(
                      v,
                      fieldName: 'Customer name',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _primaryCtrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: AppValidators.phoneInputFormatters,
                    decoration:
                        const InputDecoration(labelText: 'Primary Contact *'),
                    validator: (v) => AppValidators.requiredPhone(
                      v,
                      label: 'primary contact',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _secondaryCtrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: AppValidators.phoneInputFormatters,
                    decoration:
                        const InputDecoration(labelText: 'Secondary Contact'),
                    validator: (v) => AppValidators.optionalPhone(
                      v,
                      label: 'secondary contact',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _whatsappCtrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: AppValidators.phoneInputFormatters,
                    decoration:
                        const InputDecoration(labelText: 'WhatsApp Number'),
                    validator: (v) => AppValidators.optionalPhone(
                      v,
                      label: 'WhatsApp number',
                    ),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('WhatsApp Verified'),
                    value: _whatsappVerified,
                    activeTrackColor: AppColors.royalPurple,
                    onChanged: (v) => setState(() => _whatsappVerified = v),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active Customer'),
                    value: _isActive,
                    activeTrackColor: AppColors.royalPurple,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _addressCtrl,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(labelText: 'Shipping Address'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Delete customer',
                        onPressed: _deleteCustomer,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.errorRed,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: SecondaryButton(
                          label: 'Cancel',
                          expand: true,
                          onPressed: () {
                            _syncControllers();
                            setState(() => _editingContact = false);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Save Contact',
                          icon: Icons.check_rounded,
                          onPressed: _saveContact,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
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
                  const SizedBox(height: 10),
                  _DetailRow(label: 'Customer Name', value: customer.name),
                  _DetailRow(
                    label: 'Registered On',
                    value: AppFormatters.date(customer.createdAt),
                  ),
                  _DetailRow(
                    label: 'Primary Contact',
                    value: customer.primaryContact,
                  ),
                  _DetailRow(
                    label: 'Secondary Contact',
                    value: customer.secondaryContact.isEmpty
                        ? 'Not provided'
                        : customer.secondaryContact,
                  ),
                  _DetailRow(
                    label: 'WhatsApp Number',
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
                  _DetailRow(
                    label: 'Notes',
                    value: customer.notes.isEmpty ? 'No notes' : customer.notes,
                    showDivider: false,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 2. Atelier Preferences (complete aligned table + separate inline Edit)
        AtelierCard(
          child: Form(
            key: _prefsFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionCardHeader(
                  icon: Icons.tune_rounded,
                  title: 'Atelier Preferences',
                  trailing: _editingPrefs
                      ? null
                      : SecondaryButton(
                          key: const Key('overview_edit_prefs_btn'),
                          label: 'Edit Preferences',
                          icon: Icons.edit_outlined,
                          height: 34,
                          onPressed: () {
                            _syncControllers();
                            setState(() => _editingPrefs = true);
                          },
                        ),
                ),
                if (_editingPrefs) ...[
                  TextFormField(
                    controller: _tailoringPrefCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Tailoring Style'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _liningPrefCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Lining Preference'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _shawlPrefCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Shawl Preference'),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: 'Cancel',
                          expand: true,
                          onPressed: () {
                            _syncControllers();
                            setState(() => _editingPrefs = false);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Save Preferences',
                          icon: Icons.check_rounded,
                          onPressed: _savePreferences,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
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
                  _DetailRow(
                    label: 'Fabric Service Mode',
                    value: customer.preferredFabricSource?.label ??
                        'Not selected yet',
                    showDivider: false,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 3. Full Measurements Summary (All Top & Bottom Specs in aligned grid + inline Edit)
        AtelierCard(
          child: Form(
            key: _measFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionCardHeader(
                  icon: Icons.straighten_rounded,
                  title: 'Full Measurements View',
                  trailing: _editingMeasurements
                      ? null
                      : SecondaryButton(
                          key: const Key('overview_edit_measurements_btn'),
                          label: latest == null ? 'Add' : 'Edit',
                          icon: Icons.edit_outlined,
                          height: 34,
                          onPressed: () {
                            if (latest == null) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => TrialSizeSelectionScreen(
                                    customer: customer,
                                  ),
                                ),
                              );
                            } else {
                              _syncMeasurementControllers();
                              setState(() => _editingMeasurements = true);
                            }
                          },
                        ),
                ),
                if (latest == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'No Top or Bottom measurements recorded yet.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.subtleText,
                      ),
                    ),
                  )
                else if (_editingMeasurements) ...[
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _trialTopSize,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Top Trial Size',
                            isDense: true,
                          ),
                          items: [
                            if (!AppConstants.trialSizes.contains(_trialTopSize))
                              DropdownMenuItem(
                                value: _trialTopSize,
                                child: Text(
                                  'Size $_trialTopSize',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            for (final size in AppConstants.trialSizes)
                              DropdownMenuItem(
                                value: size,
                                child: Text(
                                  'Size $size',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _trialTopSize = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _trialBottomSize,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Bottom Trial Size',
                            isDense: true,
                          ),
                          items: [
                            if (!AppConstants.trialSizes
                                .contains(_trialBottomSize))
                              DropdownMenuItem(
                                value: _trialBottomSize,
                                child: Text(
                                  'Size $_trialBottomSize',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            for (final size in AppConstants.trialSizes)
                              DropdownMenuItem(
                                value: size,
                                child: Text(
                                  'Size $size',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _trialBottomSize = v);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final section in TopMeasurements.sections) ...[
                    Text(
                      section.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: AppColors.royalPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _OverviewMeasurementEditGrid(
                      items: [
                        for (final spec in TopMeasurements.specs
                            .where((s) => s.section == section))
                          (
                            label: spec.label,
                            controller: _topMeasCtrls[spec.key]!,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Text(
                    'BOTTOM MEASUREMENTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                      color: AppColors.royalPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _OverviewMeasurementEditGrid(
                    items: [
                      (label: 'Pant Length', controller: _pantLengthCtrl),
                      (
                        label: 'Elastic Measurement',
                        controller: _elasticCtrl,
                      ),
                      for (var i = 0;
                          i < latest.bottomMeasurements.customFields.length &&
                              i < _customMeasCtrls.length;
                          i++)
                        (
                          label: latest.bottomMeasurements.customFields[i].label,
                          controller: _customMeasCtrls[i],
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _measNotesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Measurement Update Notes (Optional)',
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: 'Cancel',
                          expand: true,
                          onPressed: () {
                            _syncMeasurementControllers();
                            setState(() => _editingMeasurements = false);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Save Measurements',
                          icon: Icons.check_rounded,
                          onPressed: _saveMeasurements,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  _DetailRow(label: 'Record ID', value: latest.recordId),
                  _DetailRow(
                    label: 'Measured Date',
                    value: AppFormatters.date(latest.measurementDate),
                  ),
                  _DetailRow(
                    label: 'Standard Trial Sizes',
                    value:
                        'Top ${latest.trialTopSize} • Bottom ${latest.trialBottomSize}',
                    showDivider: false,
                  ),
                  const SizedBox(height: 10),
                  for (final section in TopMeasurements.sections) ...[
                    Text(
                      section.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: AppColors.royalPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _OverviewMeasurementGrid(
                      items: [
                        for (final spec in TopMeasurements.specs
                            .where((s) => s.section == section))
                          (
                            label: spec.label,
                            value: AppFormatters.inches(
                              latest.topMeasurements.toMap()[spec.key] ?? 0,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Text(
                    'BOTTOM MEASUREMENTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                      color: AppColors.royalPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _OverviewMeasurementGrid(
                    items: [
                      (
                        label: 'Pant Length',
                        value: AppFormatters.inches(
                          latest.bottomMeasurements.pantLength,
                        ),
                      ),
                      (
                        label: 'Elastic Measurement',
                        value: AppFormatters.inches(
                          latest.bottomMeasurements.elasticMeasurement,
                        ),
                      ),
                      for (final cf in latest.bottomMeasurements.customFields)
                        (
                          label: cf.label,
                          value: AppFormatters.inches(cf.value),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 4. Fabric Details & Inventory Summary
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionCardHeader(
                icon: Icons.layers_outlined,
                title: 'Fabrics & Swatches',
                trailing: SecondaryButton(
                  label: 'Open Fabrics',
                  icon: Icons.design_services_outlined,
                  height: 34,
                  onPressed: () => widget.onOpenSection(2),
                ),
              ),
              if (widget.customerFabrics.isEmpty && widget.swatches.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    'No customer fabrics or 1m skin-feel swatches recorded yet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.subtleText,
                    ),
                  ),
                )
              else ...[
                for (var i = 0; i < widget.customerFabrics.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.softIvory,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.warmGreige),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.customerFabrics[i].fabricDescription
                                        .isEmpty
                                    ? widget.customerFabrics[i].fabricType
                                    : widget.customerFabrics[i]
                                        .fabricDescription,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            StatusBadge.highlight(
                              AppFormatters.meters(
                                widget.customerFabrics[i].totalFabricMeters,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _DetailRow(
                          label: 'Top Fabric',
                          value:
                              '${AppFormatters.meters(widget.customerFabrics[i].topLength)} × ${AppFormatters.cleanNumber(widget.customerFabrics[i].topWidth)}"',
                        ),
                        _DetailRow(
                          label: 'Bottom Fabric',
                          value:
                              '${AppFormatters.meters(widget.customerFabrics[i].bottomLength)} × ${AppFormatters.cleanNumber(widget.customerFabrics[i].bottomWidth)}"',
                        ),
                        if (widget.customerFabrics[i].shawlLength > 0)
                          _DetailRow(
                            label: 'Shawl Fabric',
                            value:
                                '${AppFormatters.meters(widget.customerFabrics[i].shawlLength)} × ${AppFormatters.cleanNumber(widget.customerFabrics[i].shawlWidth)}"',
                          ),
                        _DetailRow(
                          label: 'Top / Pant Lining',
                          value:
                              '${widget.customerFabrics[i].liningAvailable ? 'Top ${AppFormatters.meters(widget.customerFabrics[i].liningQuantity)}' : 'Top No'} • ${widget.customerFabrics[i].pantLiningAvailable ? 'Pant ${AppFormatters.meters(widget.customerFabrics[i].pantLiningQuantity)}' : 'Pant No'}',
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),
                ],
                if (widget.swatches.isNotEmpty) ...[
                  if (widget.customerFabrics.isNotEmpty)
                    const SizedBox(height: 12),
                  const Text(
                    'ISSUED TRIAL SWATCHES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                      color: AppColors.royalPurple,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (var i = 0; i < widget.swatches.length; i++)
                    _DetailRow(
                      label:
                          '${widget.swatches[i].fabricCode} (${AppFormatters.meters(widget.swatches[i].trialLengthMeters)})',
                      value:
                          '${widget.swatches[i].fabricName} • ${widget.swatches[i].status.label}',
                      showDivider: i < widget.swatches.length - 1,
                    ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 5. Orders & Billing Summary
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionCardHeader(
                icon: Icons.receipt_long_outlined,
                title: 'Orders & Billing Summary',
                trailing: SecondaryButton(
                  label: 'History',
                  icon: Icons.history_rounded,
                  height: 34,
                  onPressed: () => widget.onOpenSection(5),
                ),
              ),
              if (widget.orders.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    'No orders placed for this customer yet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.subtleText,
                    ),
                  ),
                )
              else
                for (var i = 0; i < widget.orders.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            OrderDetailScreen(orderId: widget.orders[i].orderId),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.softIvory,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.warmGreige),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                widget.orders[i].orderId,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusBadge.orderStatus(
                                widget.orders[i].orderStatus,
                              ),
                              const Spacer(),
                              Text(
                                AppFormatters.currency(
                                  widget.orders[i].billing.totalAmount,
                                  symbol: widget.currencySymbol,
                                ),
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.royalPurple,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _DetailRow(
                            label: 'Garment Summary',
                            value: widget.orders[i].garmentSummary,
                          ),
                          _DetailRow(
                            label: 'Order Date / Balance',
                            value:
                                '${AppFormatters.date(widget.orders[i].orderDate)} • Due ${AppFormatters.currency(widget.orders[i].billing.balanceDue, symbol: widget.currencySymbol)}',
                            showDivider: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Create New Order',
          icon: Icons.add_shopping_cart_outlined,
          onPressed: widget.onCreateOrder,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: 'Measurements',
                icon: Icons.straighten_rounded,
                expand: true,
                onPressed: () => widget.onOpenSection(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SecondaryButton(
                label: 'Fabric Details',
                icon: Icons.design_services_outlined,
                expand: true,
                onPressed: () => widget.onOpenSection(2),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OverviewStatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final VoidCallback onTap;

  const _OverviewStatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.warmGreige),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: AppColors.royalPurple),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.subtleText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.obsidianDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.mutedCharcoal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewMeasurementGrid extends StatelessWidget {
  final List<({String label, String value})> items;

  const _OverviewMeasurementGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 520 ? 3 : 2;
        const spacing = 8.0;
        final tileWidth =
            (constraints.maxWidth - (spacing * (cols - 1))) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              Container(
                width: tileWidth,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.softIvory,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.warmGreige),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.2,
                        color: AppColors.subtleText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.value,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.obsidianDark,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OverviewMeasurementEditGrid extends StatelessWidget {
  final List<({String label, TextEditingController controller})> items;

  const _OverviewMeasurementEditGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 520 ? 3 : 2;
        const spacing = 8.0;
        final tileWidth =
            (constraints.maxWidth - (spacing * (cols - 1))) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: tileWidth,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                  decoration: BoxDecoration(
                    color: AppColors.softIvory,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.royalPurple.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.2,
                          color: AppColors.royalPurple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextFormField(
                        controller: item.controller,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: AppValidators.optionalMeasurement,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.obsidianDark,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          suffixText: '"',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.symmetric(vertical: 4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MeasurementsTab extends StatefulWidget {
  final CustomerModel customer;
  final MeasurementModel? latest;
  final List<MeasurementModel> allRecords;
  final ValueChanged<MeasurementModel> onEditMeasurementRecord;
  final VoidCallback onNewTrialMeasurements;
  final VoidCallback onViewHistory;
  final VoidCallback onCompare;

  const _MeasurementsTab({
    required this.customer,
    required this.latest,
    required this.allRecords,
    required this.onEditMeasurementRecord,
    required this.onNewTrialMeasurements,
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
        onAction: widget.onNewTrialMeasurements,
      );
    }

    final displayed = allRecords.firstWhere(
      (r) => r.id == _selectedRecordId,
      orElse: () => latest,
    );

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
                    onPressed: () => widget.onEditMeasurementRecord(displayed),
                  ),
                  SecondaryButton(
                    label: 'New Trial Size',
                    icon: Icons.straighten_rounded,
                    height: 40,
                    onPressed: widget.onNewTrialMeasurements,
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
        PunchedMeasurementCard(customer: widget.customer, record: displayed),
      ],
    );
  }
}

class _FabricInventoryTab extends StatelessWidget {
  final CustomerModel customer;
  final List<CustomerFabricModel> customerFabrics;
  final List<FabricSwatchModel> swatches;
  final VoidCallback onAddOwnFabric;
  final VoidCallback onAddInHouseFabric;

  const _FabricInventoryTab({
    required this.customer,
    required this.customerFabrics,
    required this.swatches,
    required this.onAddOwnFabric,
    required this.onAddInHouseFabric,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                key: const Key('inventory_add_own_fabric_btn'),
                label: 'Add Own Fabric',
                icon: Icons.add_photo_alternate_outlined,
                expand: true,
                height: 44,
                onPressed: onAddOwnFabric,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(
                key: const Key('inventory_add_inhouse_fabric_btn'),
                label: 'Add In-house Fabric',
                icon: Icons.layers_outlined,
                height: 44,
                onPressed: onAddInHouseFabric,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Customer-Owned Fabrics',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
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
                    label: 'Add Own Fabric',
                    icon: Icons.add_photo_alternate_outlined,
                    onPressed: onAddOwnFabric,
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
                      SecondaryButton(
                        label: 'Edit',
                        icon: Icons.edit_outlined,
                        height: 34,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CustomerFabricScreen(
                              customer: customer,
                              existingFabric: cf,
                            ),
                          ),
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
          'In-House Fabrics & Trial Swatches',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (swatches.isEmpty)
          AtelierCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  const Text(
                    'No in-house fabrics or swatches assigned to this customer yet.',
                    style: TextStyle(color: AppColors.mutedCharcoal),
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    label: 'Add In-house Fabric',
                    icon: Icons.layers_outlined,
                    onPressed: onAddInHouseFabric,
                  ),
                ],
              ),
            ),
          )
        else
          for (final sw in swatches) ...[
            AtelierCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final status in SwatchStatus.values)
                        ChoiceChip(
                          label: Text(
                            status.label,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          selected: sw.status == status,
                          onSelected: (_) => AtelierScope.read(context)
                              .fabricService
                              .updateSwatchStatus(sw.id, status),
                        ),
                    ],
                  ),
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
  final List<OrderModel> orders;
  final List<CustomerFabricModel> customerFabrics;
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
    final events = <({
      DateTime date,
      String title,
      String subtitle,
      IconData icon,
      VoidCallback? onEdit,
    })>[
      (
        date: customer.createdAt,
        title: 'Customer Registered (${customer.customerId})',
        subtitle: 'Profile created at Studio Inidhu',
        icon: Icons.person_add_alt_1_outlined,
        onEdit: null,
      ),
      for (final r in records)
        (
          date: r.measurementDate,
          title: '${r.label} (${r.recordId})',
          subtitle:
              'Top ${r.trialTopSize} / Bottom ${r.trialBottomSize} • Chest ${AppFormatters.inches(r.topMeasurements.chest)}',
          icon: Icons.straighten_rounded,
          onEdit: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TopMeasurementsScreen(
                customer: customer,
                trialTopSize: r.trialTopSize,
                trialBottomSize: r.trialBottomSize,
                initialTop: r.topMeasurements,
                initialBottom: r.bottomMeasurements,
              ),
            ),
          ),
        ),
      for (final o in orders)
        (
          date: o.orderDate,
          title: 'Order ${o.orderId} (${o.orderStatus.label})',
          subtitle:
              '${o.garmentSummary} • ${AppFormatters.currency(o.billing.totalAmount, symbol: currencySymbol)}',
          icon: Icons.receipt_long_outlined,
          onEdit: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => OrderDetailScreen(orderId: o.orderId),
            ),
          ),
        ),
      for (final f in customerFabrics)
        (
          date: f.recordedAt ?? customer.createdAt,
          title: 'Customer Fabric Recorded',
          subtitle:
              '${f.fabricDescription} (${AppFormatters.meters(f.totalFabricMeters)})',
          icon: Icons.layers_outlined,
          onEdit: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CustomerFabricScreen(
                customer: customer,
                existingFabric: f,
              ),
            ),
          ),
        ),
      for (final sw in swatches)
        (
          date: sw.issuedDate,
          title: '${sw.status.label}: ${sw.fabricCode}',
          subtitle: '${sw.fabricName} (${AppFormatters.meters(sw.trialLengthMeters)})',
          icon: Icons.style_outlined,
          onEdit: null,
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
              if (ev.onEdit != null)
                IconButton(
                  tooltip: 'Edit record',
                  onPressed: ev.onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppColors.royalPurple,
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
  final bool showDivider;

  const _DetailRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(color: Color(0xFFF1ECE6)),
              )
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.subtleText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.obsidianDark,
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

class _ProfileSectionMeta {
  final String label;
  final String subtitle;
  final IconData icon;

  const _ProfileSectionMeta({
    required this.label,
    required this.subtitle,
    required this.icon,
  });
}

/// Left slide-out sidebar menu for tap-to-switch navigation across Customer Profile sections.
class _CustomerProfileSidebar extends StatelessWidget {
  final CustomerModel customer;
  final List<_ProfileSectionMeta> sections;
  final List<String?> badges;
  final int selectedIndex;
  final ValueChanged<int> onSelectSection;

  const _CustomerProfileSidebar({
    required this.customer,
    required this.sections,
    required this.badges,
    required this.selectedIndex,
    required this.onSelectSection,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 292,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.softIvory,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.warmGreige),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor:
                        AppColors.royalPurple.withValues(alpha: 0.14),
                    child: Text(
                      customer.name.isNotEmpty
                          ? customer.name[0].toUpperCase()
                          : 'C',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.royalPurple,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                AppColors.royalPurple.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            customer.customerId,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.royalPurple,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          customer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.obsidianDark,
                          ),
                        ),
                        Text(
                          customer.primaryContact,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.subtleText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close menu',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.mutedCharcoal,
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Text(
                'PROFILE SECTIONS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: AppColors.subtleText,
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: sections.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final section = sections[index];
                  final selected = index == selectedIndex;
                  final badge = index < badges.length ? badges[index] : null;
                  return Material(
                    color: selected
                        ? AppColors.royalPurple.withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      key: Key('sidebar_section_${section.label}'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => onSelectSection(index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? AppColors.royalPurple
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.royalPurple
                                    : AppColors.softIvory,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                section.icon,
                                size: 19,
                                color: selected
                                    ? Colors.white
                                    : AppColors.mutedCharcoal,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    section.label,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: selected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: selected
                                          ? AppColors.royalPurple
                                          : AppColors.obsidianDark,
                                    ),
                                  ),
                                  Text(
                                    section.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.subtleText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (badge != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.royalPurple
                                      : AppColors.royalPurple
                                          .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  badge,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.royalPurple,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Modal sheet to pick or QR-scan an in-house studio fabric and allocate meters/swatch to the customer.
class _InHouseFabricForCustomerSheet extends StatefulWidget {
  final CustomerModel customer;

  const _InHouseFabricForCustomerSheet({required this.customer});

  @override
  State<_InHouseFabricForCustomerSheet> createState() =>
      _InHouseFabricForCustomerSheetState();
}

class _InHouseFabricForCustomerSheetState
    extends State<_InHouseFabricForCustomerSheet> {
  FabricModel? _selectedFabric;
  final TextEditingController _metersCtrl = TextEditingController(text: '1.0');
  bool _deductStock = true;
  SwatchStatus _status = SwatchStatus.selected;

  @override
  void dispose() {
    _metersCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanQr() async {
    final scanned = await Navigator.of(context).push<FabricModel>(
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (scanned != null && mounted) {
      setState(() => _selectedFabric = scanned);
    }
  }

  void _assign() {
    final fabric = _selectedFabric;
    if (fabric == null) return;
    final meters = double.tryParse(_metersCtrl.text.trim()) ?? 1.0;
    if (meters <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter meters greater than 0.')),
      );
      return;
    }

    final fabricSvc = AtelierScope.read(context).fabricService;
    if (_deductStock) {
      final check = fabricSvc.validateStock(fabric.id, meters);
      if (!check.isValid) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Insufficient stock: ${AppFormatters.meters(check.available)} available.',
            ),
          ),
        );
        return;
      }
      fabricSvc.deductStock(fabric.id, meters);
    }

    fabricSvc.issueSwatch(
      fabric: fabric,
      customerId: widget.customer.customerId,
      customerName: widget.customer.name,
      trialLengthMeters: meters,
      status: _status,
      notes: _deductStock ? 'Stock deducted for customer' : 'Trial swatch',
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Assigned ${AppFormatters.meters(meters)} of ${fabric.fabricName} to ${widget.customer.name}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final fabrics = controller.fabricService.fabrics;
    final currency = controller.billingService.currencySymbol;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        expand: false,
        builder: (_, scrollCtrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.softIvory,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Add In-house Fabric',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Scan Fabric QR',
                      onPressed: _scanQr,
                      icon: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: AppColors.royalPurple,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AddFabricScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: const Text('New Stock'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: fabrics.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'No in-house studio fabrics in stock yet.',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 10),
                              PrimaryButton(
                                label: 'Add Studio Fabric Bolt',
                                icon: Icons.add_rounded,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const AddFabricScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView(
                        controller: scrollCtrl,
                        padding: const EdgeInsets.all(16),
                        children: [
                          for (final f in fabrics) ...[
                            FabricCard(
                              fabric: f,
                              currencySymbol: currency,
                              selected: _selectedFabric?.id == f.id,
                              onTap: () => setState(() => _selectedFabric = f),
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (_selectedFabric != null) ...[
                            const SizedBox(height: 6),
                            AtelierCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Selected: ${_selectedFabric!.fabricName} (${_selectedFabric!.fabricCode})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.royalPurple,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    controller: _metersCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Meters to Assign (m)',
                                      suffixText: 'm',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SwitchListTile.adaptive(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text('Deduct from Studio Stock'),
                                    value: _deductStock,
                                    activeTrackColor: AppColors.royalPurple,
                                    onChanged: (v) =>
                                        setState(() => _deductStock = v),
                                  ),
                                  Wrap(
                                    spacing: 6,
                                    children: [
                                      ChoiceChip(
                                        label: const Text('1m Trial Swatch'),
                                        selected: _status ==
                                            SwatchStatus.givenToCustomer,
                                        onSelected: (_) => setState(
                                          () => _status =
                                              SwatchStatus.givenToCustomer,
                                        ),
                                      ),
                                      ChoiceChip(
                                        label: const Text('Selected for Stitch'),
                                        selected:
                                            _status == SwatchStatus.selected,
                                        onSelected: (_) => setState(
                                          () => _status = SwatchStatus.selected,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
              if (_selectedFabric != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SafeArea(
                    top: false,
                    child: PrimaryButton(
                      label: 'Assign to ${widget.customer.name}',
                      icon: Icons.check_rounded,
                      onPressed: _assign,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
