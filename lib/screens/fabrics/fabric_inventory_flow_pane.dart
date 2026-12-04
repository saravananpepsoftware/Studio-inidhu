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
import '../../widgets/atelier_visuals.dart';
import '../../widgets/order_pdf_actions.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../garments/style_entry_screen.dart';
import 'customer_fabric_screen.dart';
import 'fabric_selection_screen.dart';

/// Live snapshot of the Fabric Details & Style selection for the Final & PDF section.
class FabricFlowFinalSnapshot {
  final FabricSource source;
  final CustomerModel? customer;
  final MeasurementModel? measurement;
  final List<SelectedFabricItem> selectedFabrics;
  final CustomerFabricModel? customerFabric;
  final List<GarmentModel> garments;
  final LiningModel lining;
  final ShawlModel shawl;
  final FabricConsumptionSummary consumption;
  final BillingModel billing;

  const FabricFlowFinalSnapshot({
    required this.source,
    required this.customer,
    required this.measurement,
    required this.selectedFabrics,
    required this.customerFabric,
    required this.garments,
    required this.lining,
    required this.shawl,
    required this.consumption,
    required this.billing,
  });
}

/// Guided Fabric workflow supporting both:
/// 1. In-house purchase (Running fabrics & Unstitched salwar materials, QR in swatches,
///    1m trial swatches, 3-piece split, Material/Meters/U.No/Stock/Lining Yes-No, Style)
/// 2. Customer fabrics (Separate Top & Bottom meters + photos for Top/Bottom/Shawl punched
///    in final image, Top & Pant Lining Yes/No + meters, Style, Shawl Yes/No)
/// ending with Overall Details PDF & Bill PDF.
class FabricInventoryFlowPane extends StatefulWidget {
  final FabricSource fabricSource;
  final ValueChanged<FabricSource> onSourceChanged;
  final CustomerModel? fixedCustomer;
  final MeasurementModel? latestMeasurement;
  final bool askSourceFirst;
  final bool showFinalStepInline;
  final OrderModel? initialSavedOrder;
  final VoidCallback? onOpenFinalPdf;
  final ValueChanged<FabricFlowFinalSnapshot>? onSnapshotChanged;

  const FabricInventoryFlowPane({
    super.key,
    required this.fabricSource,
    required this.onSourceChanged,
    this.fixedCustomer,
    this.latestMeasurement,
    this.askSourceFirst = false,
    this.showFinalStepInline = true,
    this.initialSavedOrder,
    this.onOpenFinalPdf,
    this.onSnapshotChanged,
  });

  @override
  State<FabricInventoryFlowPane> createState() =>
      _FabricInventoryFlowPaneState();
}

class _FabricInventoryFlowPaneState extends State<FabricInventoryFlowPane> {
  late FabricSource _source;
  late bool _selectingSource;
  int _step = 0; // 0: Fabric, 1: Style & Shawl/Lining, 2: Final Summary & PDFs
  CustomerModel? _customer;

  // In-house state
  List<SelectedFabricItem> _selectedInHouse = [];
  bool _inHouseLiningRequired = false;
  final TextEditingController _inHouseLiningMetersCtrl =
      TextEditingController(text: '2.00');

  // Customer fabric state
  final _customerFabricFormKey = GlobalKey<FormState>();
  final _stylePaneKey = GlobalKey<StyleEntryPaneState>();
  CustomerFabricModel? _customerFabric;

  // Style state (shared across both branches)
  String _activeCategory = 'Kurti';
  List<GarmentModel> _garments = [];
  double _additionalFabric = 0;
  bool _returnExcess = false;

  // Shawl toggle for Customer fabrics (also available in Final Summary)
  bool _shawlIncluded = false;
  ShawlDeliveryStatus _shawlDeliveryStatus = ShawlDeliveryStatus.inHouse;
  final TextEditingController _shawlPriceCtrl = TextEditingController(text: '0');
  String _assignedMaster = '';

  // Saved live order & stock reconciliation tracking for real-time Save updates
  String? _savedOrderInternalId;
  String? _savedOrderCode;
  bool _isSavedView = false;
  final Map<String, double> _deductedStockByFabric = {};

  @override
  void initState() {
    super.initState();
    final savedOrder = widget.initialSavedOrder;
    final savedSource =
        savedOrder?.fabricSource ?? widget.fixedCustomer?.preferredFabricSource;
    _source = savedSource ?? widget.fabricSource;
    _selectingSource =
        savedOrder == null && widget.askSourceFirst && savedSource == null;
    _customer = widget.fixedCustomer;
    if (savedOrder != null) {
      _isSavedView = true;
      _savedOrderInternalId = savedOrder.id;
      _savedOrderCode = savedOrder.orderId;
      _selectedInHouse = List<SelectedFabricItem>.from(savedOrder.selectedFabrics);
      for (final item in savedOrder.selectedFabrics) {
        _deductedStockByFabric[item.fabric.id] =
            (_deductedStockByFabric[item.fabric.id] ?? 0) + item.totalMeters;
      }
      _garments = List<GarmentModel>.from(savedOrder.garments);
      _inHouseLiningRequired = savedOrder.lining.liningRequired;
      _inHouseLiningMetersCtrl.text =
          AppFormatters.cleanNumber(savedOrder.lining.liningQuantity);
      _shawlIncluded = savedOrder.shawl.shawlIncluded;
      _shawlDeliveryStatus = savedOrder.shawl.deliveryStatus;
      _shawlPriceCtrl.text =
          AppFormatters.cleanNumber(savedOrder.shawl.shawlPrice);
      _assignedMaster = savedOrder.assignedMaster;
      if (savedOrder.customerFabrics.isNotEmpty) {
        _customerFabric = savedOrder.customerFabrics.first;
      }
    }
    _initCustomerFabric();
    _inHouseLiningMetersCtrl.addListener(_notifySnapshot);
    _shawlPriceCtrl.addListener(_notifySnapshot);
  }

  FabricFlowFinalSnapshot _buildSnapshot() {
    final consumed = _garments.fold<double>(
      0,
      (s, g) => s + g.totalFabricRequired,
    );
    return FabricFlowFinalSnapshot(
      source: _source,
      customer: _customer,
      measurement: widget.latestMeasurement,
      selectedFabrics: List<SelectedFabricItem>.from(_selectedInHouse),
      customerFabric: _customerFabric,
      garments: List<GarmentModel>.from(_garments),
      lining: _effectiveLining,
      shawl: _effectiveShawl,
      consumption: FabricConsumptionSummary(
        initialAvailable: _initialAvailableFabric,
        additionalFabricReceived: _additionalFabric,
        fabricConsumed: consumed,
        returnExcessToCustomer: _returnExcess,
      ),
      billing: _effectiveBilling,
    );
  }

  void _notifySnapshot() {
    widget.onSnapshotChanged?.call(_buildSnapshot());
  }

  @override
  void didUpdateWidget(covariant FabricInventoryFlowPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.askSourceFirst &&
        oldWidget.fabricSource != widget.fabricSource) {
      _source = widget.fabricSource;
    }
    if (widget.fixedCustomer != null) {
      _customer = widget.fixedCustomer;
      if (oldWidget.fixedCustomer?.customerId !=
          widget.fixedCustomer?.customerId) {
        final savedSource = widget.fixedCustomer?.preferredFabricSource;
        _source = savedSource ?? widget.fabricSource;
        _selectingSource = widget.askSourceFirst && savedSource == null;
      }
    }
  }

  void _initCustomerFabric() {
    _customerFabric ??= CustomerFabricModel(
      id: '',
      customerId: _customer?.customerId ?? 'WALK-IN',
      fabricDescription: '',
      topLength: 2.50,
      topWidth: 44,
      bottomLength: 2.00,
      bottomWidth: 44,
    );
  }

  @override
  void dispose() {
    _inHouseLiningMetersCtrl.removeListener(_notifySnapshot);
    _shawlPriceCtrl.removeListener(_notifySnapshot);
    _inHouseLiningMetersCtrl.dispose();
    _shawlPriceCtrl.dispose();
    super.dispose();
  }

  void _chooseSource(FabricSource src) {
    setState(() {
      _source = src;
      _selectingSource = false;
      _step = 0;
    });
    if (widget.fixedCustomer != null) {
      final current = _customer ?? widget.fixedCustomer!;
      if (current.preferredFabricSource != src) {
        final updated = current.copyWith(preferredFabricSource: src);
        _customer = updated;
        AtelierScope.read(context).customerService.updateCustomer(updated);
      }
    }
    widget.onSourceChanged(src);
    _notifySnapshot();
  }

  double get _initialAvailableFabric {
    if (_source == FabricSource.inHouse) {
      return _selectedInHouse.fold(0, (s, e) => s + e.totalMeters);
    }
    return _customerFabric?.totalFabricMeters ?? 0;
  }

  LiningModel get _effectiveLining {
    if (_source == FabricSource.inHouse) {
      final meters = double.tryParse(_inHouseLiningMetersCtrl.text.trim()) ?? 0;
      return LiningModel(
        liningRequired: _inHouseLiningRequired,
        liningSource:
            _inHouseLiningRequired ? LiningSource.inHouse : LiningSource.none,
        liningFabricType: _inHouseLiningRequired ? 'Cotton Voile' : '',
        liningQuantity: _inHouseLiningRequired ? meters : 0,
      );
    }
    final cf = _customerFabric;
    final hasAny =
        (cf?.liningAvailable ?? false) || (cf?.pantLiningAvailable ?? false);
    return LiningModel(
      liningRequired: hasAny,
      liningSource: hasAny ? LiningSource.customer : LiningSource.none,
      liningFabricType: hasAny ? 'Customer Supplied' : '',
      liningQuantity: (cf?.liningAvailable ?? false) ? cf!.liningQuantity : 0,
      pantLiningRequired: cf?.pantLiningAvailable ?? false,
      pantLiningQuantity:
          (cf?.pantLiningAvailable ?? false) ? cf!.pantLiningQuantity : 0,
    );
  }

  ShawlModel get _effectiveShawl {
    final cf = _customerFabric;
    final hasShawl = _shawlIncluded ||
        (cf != null && (cf.shawlLength > 0 || cf.shawlFabricImage.isNotEmpty));
    return ShawlModel(
      shawlIncluded: hasShawl,
      shawlFabric: hasShawl ? (cf?.fabricDescription ?? 'Matching Shawl') : '',
      shawlFabricType: cf?.fabricType ?? '',
      shawlQuantity: hasShawl ? 1 : 0,
      shawlPrice:
          hasShawl ? (double.tryParse(_shawlPriceCtrl.text.trim()) ?? 0) : 0,
      shawlPhoto: cf?.shawlFabricImage ?? '',
      deliveryStatus: _shawlDeliveryStatus,
    );
  }

  BillingModel get _effectiveBilling {
    final fabricCost = _source == FabricSource.inHouse
        ? _selectedInHouse.fold<double>(0, (s, e) => s + e.totalCost)
        : 0.0;
    final garmentTypeCost =
        _garments.fold<double>(0, (s, g) => s + g.totalTypePrice);
    final styleCost =
        _garments.fold<double>(0, (s, g) => s + g.totalStylePrice);
    final liningCost = _effectiveLining.totalLiningCost;
    final shawlCost = _effectiveShawl.shawlPrice;
    return BillingModel(
      fabricCost: fabricCost,
      garmentTypeCost: garmentTypeCost,
      styleCost: styleCost,
      liningCost: liningCost,
      shawlCost: shawlCost,
      billMode: BillMode.fullBill,
    );
  }

  void _goNext() {
    if (_step == 0) {
      if (_source == FabricSource.inHouse) {
        if (_selectedInHouse.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Select or QR-scan at least one in-house fabric first.',
              ),
            ),
          );
          return;
        }
      } else {
        if (!(_customerFabricFormKey.currentState?.validate() ?? false)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Enter customer fabric details and meters first.'),
            ),
          );
          return;
        }
        if ((_customerFabric?.shawlLength ?? 0) > 0 ||
            (_customerFabric?.shawlFabricImage.isNotEmpty ?? false)) {
          _shawlIncluded = true;
        }
      }
      setState(() => _step = 1);
      _notifySnapshot();
      return;
    }

    if (_step == 1) {
      if (widget.showFinalStepInline) {
        _notifySnapshot();
        setState(() => _step = 2);
      } else {
        _saveFabricDetails();
      }
    }
  }

  void _saveFabricDetails() {
    final captured = _stylePaneKey.currentState?.captureUnsavedIfNeeded();
    if (captured != null) {
      _garments = captured;
    }

    final controller = AtelierScope.read(context);
    final measSvc = controller.measurementService;
    final fabricSvc = controller.fabricService;
    final orderSvc = controller.orderService;

    if (_source == FabricSource.customerOwned && _customerFabric != null) {
      final cf = _customerFabric!;
      final exists = cf.id.isNotEmpty &&
          measSvc.allCustomerFabrics.any((f) => f.id == cf.id);
      _customerFabric = exists
          ? measSvc.updateCustomerFabric(cf)
          : measSvc.addCustomerFabric(cf);
    }

    // Reconcile studio stock deltas safely when saving In-house fabric allocations.
    if (_source == FabricSource.inHouse && _selectedInHouse.isNotEmpty) {
      final desired = <String, double>{};
      for (final item in _selectedInHouse) {
        desired[item.fabric.id] =
            (desired[item.fabric.id] ?? 0) + item.totalMeters;
      }
      for (final entry in desired.entries) {
        final prev = _deductedStockByFabric[entry.key] ?? 0;
        final delta = entry.value - prev;
        if (delta > 0.001) {
          final check = fabricSvc.validateStock(entry.key, delta);
          if (!check.isValid) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Insufficient studio stock (${check.available.toStringAsFixed(2)} m left). Update quantity or restock.',
                ),
              ),
            );
            return;
          }
        }
      }
      for (final prevEntry in _deductedStockByFabric.entries.toList()) {
        if (!desired.containsKey(prevEntry.key) && prevEntry.value > 0) {
          fabricSvc.addStock(prevEntry.key, prevEntry.value);
          _deductedStockByFabric.remove(prevEntry.key);
        }
      }
      for (final entry in desired.entries) {
        final prev = _deductedStockByFabric[entry.key] ?? 0;
        final delta = entry.value - prev;
        if (delta > 0.001) {
          fabricSvc.deductStock(entry.key, delta);
        } else if (delta < -0.001) {
          fabricSvc.addStock(entry.key, -delta);
        }
        _deductedStockByFabric[entry.key] = entry.value;
      }
    }

    final snapshot = _buildSnapshot();

    // Persist a live OrderModel for this customer so Dashboard, Orders, Overview, History & Final PDFs stay synced.
    final cust = _customer;
    if (cust != null) {
      final now = DateTime.now();
      final orderModel = OrderModel(
        id: _savedOrderInternalId ?? '',
        orderId: _savedOrderCode ?? '',
        customerId: cust.customerId,
        customerName: cust.name,
        measurements: widget.latestMeasurement,
        fabricSource: _source,
        selectedFabrics: List<SelectedFabricItem>.from(_selectedInHouse),
        customerFabrics:
            _source == FabricSource.customerOwned && _customerFabric != null
                ? [_customerFabric!]
                : const [],
        garments: List<GarmentModel>.from(_garments),
        lining: snapshot.lining,
        shawl: snapshot.shawl,
        consumption: snapshot.consumption,
        billing: snapshot.billing,
        orderStatus: OrderStatus.confirmed,
        paymentStatus: controller.billingService.derivePaymentStatus(
          snapshot.billing.totalAmount,
          snapshot.billing.amountPaid,
        ),
        assignedMaster: _assignedMaster,
        orderDate: now,
        notes: _customerFabric?.forTailorNotes ?? '',
      );

      if (_savedOrderInternalId != null) {
        orderSvc.updateOrder(orderModel);
      } else {
        final created = orderSvc.createOrder(orderModel);
        _savedOrderInternalId = created.id;
        _savedOrderCode = created.orderId;
      }
      controller.customerService.markLatestOrder(cust.customerId, now);
    }

    _notifySnapshot();
    setState(() => _isSavedView = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _savedOrderCode != null
              ? 'Saved ${_savedOrderCode!} & synced stock, billing, and PDFs for ${cust!.name}.'
              : 'Saved fabric & style details for ${cust?.name ?? 'customer'}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final customers = controller.customerService.customers;

    if (_selectingSource) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          const Text(
            'Select Fabric Service',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.obsidianDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Choose In-house Purchase or Customer Fabrics to continue.',
            style: TextStyle(fontSize: 13, color: AppColors.subtleText),
          ),
          const SizedBox(height: 16),
          _SourceOptionCard(
            title: 'In-house Purchase',
            subtitle:
                'Running fabrics & Unstitched salwar materials, stock details (length & width), QR scan in swatches, 1m skin-feel trial swatches, 3-piece salwar set, Material/Meters/U.No/Stock/Lining Yes-No & Style.',
            icon: Icons.layers_outlined,
            selected: _source == FabricSource.inHouse,
            onTap: () => _chooseSource(FabricSource.inHouse),
          ),
          const SizedBox(height: 12),
          _SourceOptionCard(
            title: 'Customer Fabrics',
            subtitle:
                'Own fabric measured separately as Top & Bottom, separate photos for Top, Bottom & Shawl punched in final image, Top & Pant Lining Yes/No + meters, Style & Shawl Yes/No.',
            icon: Icons.add_photo_alternate_outlined,
            selected: _source == FabricSource.customerOwned,
            onTap: () => _chooseSource(FabricSource.customerOwned),
          ),
        ],
      );
    }

    if (_isSavedView) {
      return _buildSavedDetailsView(
        AtelierScope.of(context).billingService.currencySymbol,
      );
    }

    return Column(
      children: [
        // Step Indicator Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              if (widget.askSourceFirst) ...[
                InkWell(
                  onTap: () => setState(() => _selectingSource = true),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.lavenderBorder),
                    ),
                    child: const Icon(
                      Icons.swap_horiz_rounded,
                      size: 16,
                      color: AppColors.royalPurple,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              _StepPill(
                label: _source == FabricSource.inHouse
                    ? '1. In-house Fabric'
                    : '1. Own Fabric',
                active: _step == 0,
                done: _step > 0,
                onTap: () => setState(() => _step = 0),
              ),
              const SizedBox(width: 6),
              _StepPill(
                label: '2. Style',
                active: _step == 1,
                done: widget.showFinalStepInline && _step > 1,
                onTap: () => setState(() => _step = 1),
              ),
              if (widget.showFinalStepInline) ...[
                const SizedBox(width: 6),
                _StepPill(
                  label: '3. Final & PDF',
                  active: _step == 2,
                  done: false,
                  onTap: () => setState(() => _step = 2),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
            children: [
              if (widget.fixedCustomer == null && customers.isNotEmpty) ...[
                AtelierCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: DropdownButtonFormField<CustomerModel?>(
                    initialValue: _customer,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Customer (Optional for PDF / Spec)',
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                    ),
                    items: [
                      const DropdownMenuItem<CustomerModel?>(
                        value: null,
                        child: Text('Walk-in / Quick Spec'),
                      ),
                      for (final c in customers)
                        DropdownMenuItem<CustomerModel?>(
                          value: c,
                          child: Text('${c.customerId} — ${c.name}'),
                        ),
                    ],
                    onChanged: (c) => setState(() => _customer = c),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (_step == 0) _buildFabricStep(),
              if (_step == 1) _buildStyleStep(),
              if (widget.showFinalStepInline && _step == 2) _buildFinalStep(),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (_step > 0) ...[
                    SecondaryButton(
                      label: 'Back',
                      onPressed: () => setState(() => _step--),
                    ),
                    const SizedBox(width: 10),
                  ],
                  if (_step == 0 || _step == 1)
                    Expanded(
                      child: PrimaryButton(
                        label: _step == 0
                            ? 'Next: Style & Details'
                            : (widget.showFinalStepInline
                                ? 'Next: Final Page & PDFs'
                                : 'Save'),
                        icon: _step == 0 || widget.showFinalStepInline
                            ? Icons.arrow_forward_rounded
                            : Icons.check_rounded,
                        onPressed: _goNext,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFabricStep() {
    if (_source == FabricSource.inHouse) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FabricSelectionPane(
            selectedFabrics: _selectedInHouse,
            liningRequired: _inHouseLiningRequired,
            onLiningChanged: (v) {
              setState(() => _inHouseLiningRequired = v);
              _notifySnapshot();
            },
            onChanged: (list) {
              setState(() => _selectedInHouse = list);
              _notifySnapshot();
            },
          ),
          if (_inHouseLiningRequired) ...[
            const SizedBox(height: 12),
            AtelierCard(
              child: TextFormField(
                controller: _inHouseLiningMetersCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Lining Meters Required (m)',
                  suffixText: 'm',
                ),
              ),
            ),
          ],
        ],
      );
    }

    return CustomerFabricPane(
      customerId: _customer?.customerId ?? 'WALK-IN',
      formKey: _customerFabricFormKey,
      initialFabric: _customerFabric,
      onChanged: (cf) {
        setState(() => _customerFabric = cf);
        _notifySnapshot();
      },
    );
  }

  Widget _buildStyleStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StyleEntryPane(
          key: _stylePaneKey,
          activeCategory: _activeCategory,
          garments: _garments,
          initialAvailableFabric: _initialAvailableFabric,
          additionalFabricReceived: _additionalFabric,
          returnExcessToCustomer: _returnExcess,
          onGarmentsChanged: (list) {
            setState(() => _garments = list);
            _notifySnapshot();
          },
          onAdditionalFabricChanged: (v) {
            setState(() => _additionalFabric = v);
            _notifySnapshot();
          },
          onReturnExcessChanged: (v) {
            setState(() => _returnExcess = v);
            _notifySnapshot();
          },
          onActiveCategoryChanged: (cat) => _activeCategory = cat,
          initialNeckNote: _source == FabricSource.customerOwned
              ? _customerFabric?.neckDesign
              : null,
          initialSleeveNote: _source == FabricSource.customerOwned
              ? _customerFabric?.sleeveDesign
              : null,
          initialPantType: _source == FabricSource.customerOwned
              ? _customerFabric?.pantType
              : null,
        ),
        const SizedBox(height: 12),
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Shawl Included? (Yes / No)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                value: _shawlIncluded,
                activeTrackColor: AppColors.royalPurple,
                onChanged: (v) {
                  setState(() => _shawlIncluded = v);
                  _notifySnapshot();
                },
              ),
              if (_shawlIncluded) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _shawlPriceCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Shawl Finishing / Price (Optional)',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Shawl Holding Status',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final status in ShawlDeliveryStatus.values)
                      ChoiceChip(
                        label: Text(status.label),
                        selected: _shawlDeliveryStatus == status,
                        onSelected: (_) {
                          setState(() => _shawlDeliveryStatus = status);
                          _notifySnapshot();
                        },
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (AtelierScope.of(context).masters.isNotEmpty) ...[
          const SizedBox(height: 12),
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Assign Master Tailor',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final m in AtelierScope.of(context).masters)
                      ChoiceChip(
                        label: Text(m.name),
                        selected: _assignedMaster == m.name,
                        onSelected: (_) =>
                            setState(() => _assignedMaster = m.name),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFinalStep() {
    return FabricFinalPdfView(snapshot: _buildSnapshot());
  }

  Widget _buildSavedDetailsView(String currency) {
    final snapshot = _buildSnapshot();
    final cf = snapshot.customerFabric;
    final lining = snapshot.lining;
    final shawl = snapshot.shawl;
    final billing = snapshot.billing;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      children: [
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
                        const Text(
                          'Saved Fabric & Style Details',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.obsidianDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_source.label}${_savedOrderCode != null ? ' • $_savedOrderCode' : ''}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.royalPurple,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SecondaryButton(
                    key: const Key('fabric_details_edit_btn'),
                    label: 'Edit',
                    icon: Icons.edit_outlined,
                    height: 36,
                    onPressed: () => setState(() => _isSavedView = false),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              if (_source == FabricSource.inHouse) ...[
                if (_selectedInHouse.isEmpty)
                  const _SavedDetailRow(
                    label: 'In-house Fabric',
                    value: 'None selected',
                    showDivider: false,
                  )
                else
                  for (var i = 0; i < _selectedInHouse.length; i++)
                    _SavedDetailRow(
                      label:
                          '${_selectedInHouse[i].fabric.fabricName} (${_selectedInHouse[i].fabric.fabricCode})',
                      value:
                          '${AppFormatters.meters(_selectedInHouse[i].totalMeters)} • ${AppFormatters.currency(_selectedInHouse[i].totalCost, symbol: currency)}',
                      showDivider: i < _selectedInHouse.length - 1,
                    ),
              ] else if (cf != null) ...[
                _SavedDetailRow(
                  label: 'Fabric Description',
                  value: cf.fabricDescription.isEmpty
                      ? cf.fabricType
                      : '${cf.fabricDescription} (${cf.fabricType})',
                ),
                _SavedDetailRow(
                  label: 'Top Fabric',
                  value:
                      '${AppFormatters.meters(cf.topLength)} × ${AppFormatters.cleanNumber(cf.topWidth)}"',
                ),
                _SavedDetailRow(
                  label: 'Bottom Fabric',
                  value:
                      '${AppFormatters.meters(cf.bottomLength)} × ${AppFormatters.cleanNumber(cf.bottomWidth)}"',
                ),
                if (cf.shawlLength > 0)
                  _SavedDetailRow(
                    label: 'Shawl Fabric',
                    value:
                        '${AppFormatters.meters(cf.shawlLength)} × ${AppFormatters.cleanNumber(cf.shawlWidth)}"',
                  ),
                _SavedDetailRow(
                  label: 'Top Lining',
                  value: cf.liningAvailable
                      ? 'Yes (${AppFormatters.meters(cf.liningQuantity)})'
                      : 'No',
                ),
                _SavedDetailRow(
                  label: 'Pant Lining',
                  value: cf.pantLiningAvailable
                      ? 'Yes (${AppFormatters.meters(cf.pantLiningQuantity)})'
                      : 'No',
                  showDivider: cf.forTailorNotes.isNotEmpty,
                ),
                if (cf.forTailorNotes.isNotEmpty)
                  _SavedDetailRow(
                    label: 'For Tailor',
                    value: cf.forTailorNotes,
                    showDivider: false,
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Style & Garment Details',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.obsidianDark,
                ),
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 8),
              if (_garments.isEmpty)
                const _SavedDetailRow(
                  label: 'Garments',
                  value: 'No style added',
                  showDivider: false,
                )
              else
                for (var i = 0; i < _garments.length; i++) ...[
                  if (i > 0) const Divider(height: 16),
                  _SavedDetailRow(
                    label: 'Garment Type',
                    value: '${_garments[i].quantity}× ${_garments[i].category}',
                  ),
                  _SavedDetailRow(
                    label: 'Style Name / No.',
                    value:
                        '${_garments[i].styleName} (${_garments[i].styleNumber})',
                  ),
                  _SavedDetailRow(
                    label: 'Meters Required',
                    value: AppFormatters.meters(_garments[i].totalFabricRequired),
                  ),
                  if (_garments[i].neckNote.isNotEmpty)
                    _SavedDetailRow(
                      label: 'Neck Design',
                      value: _garments[i].neckNote,
                    ),
                  if (_garments[i].sleeveNote.isNotEmpty)
                    _SavedDetailRow(
                      label: 'Sleeve Style',
                      value: _garments[i].sleeveNote,
                    ),
                  if (_garments[i].pantType.isNotEmpty)
                    _SavedDetailRow(
                      label: 'Pant Type',
                      value: _garments[i].pantType,
                    ),
                  _SavedDetailRow(
                    label: 'Garment Type Price',
                    value: AppFormatters.currency(
                      _garments[i].totalTypePrice,
                      symbol: currency,
                    ),
                  ),
                  _SavedDetailRow(
                    label: 'Style Price',
                    value: AppFormatters.currency(
                      _garments[i].totalStylePrice,
                      symbol: currency,
                    ),
                    showDivider: false,
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lining, Shawl & Billing Summary',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.obsidianDark,
                ),
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 8),
              _SavedDetailRow(
                label: 'Lining',
                value: lining.liningRequired
                    ? 'Yes (${AppFormatters.meters(lining.totalProvidedMeters)})'
                    : 'No',
              ),
              _SavedDetailRow(
                label: 'Shawl',
                value: shawl.shawlIncluded
                    ? 'Yes (${shawl.deliveryStatus.label})'
                    : 'No',
              ),
              if (_assignedMaster.isNotEmpty)
                _SavedDetailRow(
                  label: 'Assigned Master',
                  value: _assignedMaster,
                ),
              _SavedDetailRow(
                label: 'Total Fabric Consumed',
                value: AppFormatters.meters(snapshot.consumption.fabricConsumed),
              ),
              _SavedDetailRow(
                label: 'Total Amount',
                value: AppFormatters.currency(
                  billing.totalAmount,
                  symbol: currency,
                ),
                showDivider: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Edit Fabric & Style Details',
          icon: Icons.edit_outlined,
          onPressed: () => setState(() => _isSavedView = false),
        ),
      ],
    );
  }
}

class _SavedDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _SavedDetailRow({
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
            ? const Border(bottom: BorderSide(color: Color(0xFFF1ECE6)))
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

/// Standalone export view showing only Overall Details PDF and Bill PDF.
class FabricFinalPdfView extends StatelessWidget {
  final FabricFlowFinalSnapshot snapshot;
  final VoidCallback? onEditFabricDetails;

  const FabricFinalPdfView({
    super.key,
    required this.snapshot,
    this.onEditFabricDetails,
  });

  @override
  Widget build(BuildContext context) {
    final cf = snapshot.customerFabric;
    final source = snapshot.source;
    final customer = snapshot.customer;

    return OrderPdfActionsCard(
      orderId: customer != null ? 'FAB-${customer.customerId}' : 'FAB-SPEC',
      orderDate: DateTime.now(),
      orderStatusLabel: source.label,
      customer: customer,
      measurement: snapshot.measurement,
      fabricSource: source,
      selectedFabrics: snapshot.selectedFabrics,
      customerFabrics:
          source == FabricSource.customerOwned && cf != null ? [cf] : const [],
      garments: snapshot.garments,
      lining: snapshot.lining,
      shawl: snapshot.shawl,
      consumption: snapshot.consumption,
      billing: snapshot.billing,
      paymentStatus: PaymentStatus.unpaid,
      assignedMaster: '',
      notes: cf?.forTailorNotes ?? '',
    );
  }
}

class _SourceOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SourceOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AtelierCard(
      onTap: onTap,
      borderColor: selected ? AppColors.royalPurple : AppColors.lavenderBorder,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFF5EFFD),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.royalPurple),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.obsidianDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.subtleText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: AppColors.royalPurple,
          ),
        ],
      ),
    );
  }
}

class _StepPill extends StatelessWidget {
  final String label;
  final bool active;
  final bool done;
  final VoidCallback onTap;

  const _StepPill({
    required this.label,
    required this.active,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? AppColors.royalPurple
                : (done ? const Color(0xFFE7F9EE) : Colors.white),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? AppColors.royalPurple
                  : (done
                      ? AppColors.statusConfirmed.withValues(alpha: 0.4)
                      : AppColors.lavenderBorder),
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: active
                  ? Colors.white
                  : (done
                      ? AppColors.statusConfirmed
                      : AppColors.obsidianDark),
            ),
          ),
        ),
      ),
    );
  }
}
