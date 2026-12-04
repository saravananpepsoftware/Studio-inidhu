import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../data/garment_catalog.dart';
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
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/measurement_field.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';
import '../customers/customer_registration_screen.dart';
import '../fabrics/customer_fabric_screen.dart';
import '../fabrics/fabric_selection_screen.dart';
import '../garments/garment_type_selection_screen.dart';
import '../garments/style_entry_screen.dart';
import '../lining/lining_management_screen.dart';
import '../shawl/shawl_management_screen.dart';
import '../billing/billing_screen.dart';
import 'order_confirmation_screen.dart';
import 'order_summary_screen.dart';

/// Complete 12-Step Sequential Order Creation Workflow strictly matching the business sequence:
/// 1. Customer -> 2. Trial Size -> 3. Measurements -> 4. Fabric Source -> 5. Fabric Selection ->
/// 6. Garment Type -> 7. Style Details -> 8. Lining -> 9. Shawl -> 10. Order Review ->
/// 11. Billing -> 12. Save Order.
class OrderWorkflowScreen extends StatefulWidget {
  final CustomerModel? initialCustomer;
  final FabricModel? initialFabric;

  const OrderWorkflowScreen({
    super.key,
    this.initialCustomer,
    this.initialFabric,
  });

  @override
  State<OrderWorkflowScreen> createState() => _OrderWorkflowScreenState();
}

class _OrderWorkflowScreenState extends State<OrderWorkflowScreen> {
  static const List<String> _stepTitles = [
    'Customer',
    'Trial Size',
    'Measurements',
    'Fabric Source',
    'Fabric Selection',
    'Garment Type',
    'Style Details',
    'Lining',
    'Shawl',
    'Order Review',
    'Billing',
    'Save Order',
  ];

  int _step = 0;

  // Step 1: Customer
  CustomerModel? _customer;
  final _customerSearchCtrl = TextEditingController();

  // Step 2: Trial Size
  String _topTrialSize = 'M';
  String _bottomTrialSize = 'M';

  // Step 3: Measurements
  final _measurementFormKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _topControllers = {};
  final TextEditingController _pantLengthCtrl = TextEditingController();
  final TextEditingController _elasticCtrl = TextEditingController();
  final TextEditingController _measurementNotesCtrl = TextEditingController();
  final List<({String label, TextEditingController ctrl})> _customBottomFields =
      [];
  bool _saveMeasurementAsStandard = true;
  bool _measurementDirty = false;
  int _measurementSubTab = 0; // 0 = Top, 1 = Bottom
  MeasurementModel? _savedOrderMeasurement;

  // Step 4 & 5: Fabric Source & Selection
  FabricSource _fabricSource = FabricSource.inHouse;
  List<SelectedFabricItem> _selectedInHouseFabrics = [];
  CustomerFabricModel? _customerFabricDraft;
  final _customerFabricFormKey = GlobalKey<FormState>();

  // Step 6 & 7: Garment Type & Style Details
  String _activeGarmentCategory = 'Kurti';
  List<GarmentModel> _garments = [];
  double _additionalFabricReceived = 0;
  bool _returnExcessToCustomer = false;

  // Step 8 & 9: Lining & Shawl
  LiningModel _lining = const LiningModel();
  ShawlModel _shawl = const ShawlModel();

  // Step 10 & 11 & 12: Review, Billing, Master & Save
  String _orderNotes = '';
  String _assignedMaster = '';
  BillingModel _billing = const BillingModel();
  PaymentStatus _paymentStatus = PaymentStatus.unpaid;
  OrderStatus _initialOrderStatus = OrderStatus.confirmed;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      if (widget.initialCustomer != null) {
        _selectCustomer(widget.initialCustomer!);
      }
      if (widget.initialFabric != null) {
        _fabricSource = FabricSource.inHouse;
        _selectedInHouseFabrics = [
          SelectedFabricItem(
            fabric: widget.initialFabric!,
            quantityMeters: 2.50,
          ),
        ];
      }
      _loadMeasurementTemplates();
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _customerSearchCtrl.dispose();
    for (final c in _topControllers.values) {
      c.dispose();
    }
    _pantLengthCtrl.dispose();
    _elasticCtrl.dispose();
    _measurementNotesCtrl.dispose();
    for (final cf in _customBottomFields) {
      cf.ctrl.dispose();
    }
    super.dispose();
  }

  void _selectCustomer(CustomerModel c) {
    final measurementSvc = AtelierScope.read(context).measurementService;
    final latest = measurementSvc.latestForCustomer(c.customerId);
    setState(() {
      _customer = c;
      _savedOrderMeasurement = latest;
      if (latest != null) {
        _topTrialSize = AppConstants.trialSizes.contains(latest.trialTopSize)
            ? latest.trialTopSize
            : 'Custom';
        _bottomTrialSize =
            AppConstants.trialSizes.contains(latest.trialBottomSize)
                ? latest.trialBottomSize
                : 'Custom';
      }
    });
  }

  void _loadMeasurementTemplates({bool preferSavedIfMatching = false}) {
    final measurementSvc = AtelierScope.read(context).measurementService;
    final existing = _customer != null
        ? measurementSvc.latestForCustomer(_customer!.customerId)
        : null;

    final useSaved = preferSavedIfMatching && existing != null;
    final top = useSaved
        ? existing.topMeasurements
        : measurementSvc.topTemplateForSize(_topTrialSize);
    final bottom = useSaved
        ? existing.bottomMeasurements
        : measurementSvc.bottomTemplateForSize(_bottomTrialSize);

    final topMap = top.toMap();
    for (final spec in TopMeasurements.specs) {
      final text = AppFormatters.cleanNumber(topMap[spec.key] ?? 0);
      if (_topControllers.containsKey(spec.key)) {
        _topControllers[spec.key]!.text = text;
      } else {
        _topControllers[spec.key] = TextEditingController(text: text);
      }
    }
    _pantLengthCtrl.text = AppFormatters.cleanNumber(bottom.pantLength);
    _elasticCtrl.text = AppFormatters.cleanNumber(bottom.elasticMeasurement);

    for (final cf in _customBottomFields) {
      cf.ctrl.dispose();
    }
    _customBottomFields.clear();
    for (final cf in bottom.customFields) {
      _customBottomFields.add((
        label: cf.label,
        ctrl: TextEditingController(text: AppFormatters.cleanNumber(cf.value)),
      ));
    }
    _measurementDirty = false;
  }

  MeasurementModel _buildMeasurementDraft() {
    final topValues = <String, double>{};
    for (final spec in TopMeasurements.specs) {
      topValues[spec.key] =
          double.tryParse(_topControllers[spec.key]?.text.trim() ?? '') ?? 0;
    }
    final top = TopMeasurements.fromMap(topValues);
    final bottom = BottomMeasurements(
      pantLength: double.tryParse(_pantLengthCtrl.text.trim()) ?? 0,
      elasticMeasurement: double.tryParse(_elasticCtrl.text.trim()) ?? 0,
      customFields: [
        for (final cf in _customBottomFields)
          CustomMeasurementField(
            label: cf.label,
            value: double.tryParse(cf.ctrl.text.trim()) ?? 0,
          ),
      ],
    );

    return MeasurementModel(
      id: _savedOrderMeasurement?.id ?? '',
      recordId: _savedOrderMeasurement?.recordId ?? 'NEW',
      customerId: _customer?.customerId ?? '',
      trialTopSize: _topTrialSize,
      trialBottomSize: _bottomTrialSize,
      topMeasurements: top,
      bottomMeasurements: bottom,
      measurementDate: DateTime.now(),
      notes: _measurementNotesCtrl.text.trim(),
      isStandard: _saveMeasurementAsStandard,
    );
  }

  double get _initialAvailableFabric {
    if (_fabricSource == FabricSource.inHouse) {
      return _selectedInHouseFabrics.fold(0.0, (s, e) => s + e.totalMeters);
    }
    return _customerFabricDraft?.totalFabricMeters ?? 0.0;
  }

  double get _totalFabricConsumed =>
      _garments.fold(0.0, (s, g) => s + g.totalFabricRequired);

  FabricConsumptionSummary get _consumptionSummary => FabricConsumptionSummary(
        initialAvailable: _initialAvailableFabric,
        additionalFabricReceived: _additionalFabricReceived,
        fabricConsumed: _totalFabricConsumed,
        returnExcessToCustomer: _returnExcessToCustomer,
      );

  void _syncBillingTotals() {
    final billingSvc = AtelierScope.read(context).billingService;
    final computed = billingSvc.calculateBilling(
      fabricSource: _fabricSource,
      selectedFabrics: _selectedInHouseFabrics,
      garments: _garments,
      lining: _lining,
      shawl: _shawl,
      additionalChargeItems: _billing.additionalChargeItems,
      discount: _billing.discount,
      amountPaid: _billing.amountPaid,
      billMode: _billing.billMode,
      notes: _billing.notes,
    );
    _billing = computed;
    _paymentStatus =
        billingSvc.derivePaymentStatus(computed.totalAmount, computed.amountPaid);
  }

  void _syncDefaultLiningEstimate() {
    if (_fabricSource == FabricSource.customerOwned &&
        _customerFabricDraft != null &&
        (_customerFabricDraft!.liningAvailable ||
            _customerFabricDraft!.pantLiningAvailable) &&
        !_lining.liningRequired) {
      _lining = _lining.copyWith(
        liningRequired: true,
        liningSource: LiningSource.customer,
        liningQuantity: _customerFabricDraft!.liningQuantity,
        pantLiningRequired: _customerFabricDraft!.pantLiningAvailable,
        pantLiningQuantity: _customerFabricDraft!.pantLiningQuantity,
      );
      return;
    }
    if (_lining.liningRequired &&
        _lining.liningSource == LiningSource.inHouse &&
        _lining.liningQuantity == 0) {
      var req = 0.0;
      for (final g in _garments) {
        req += GarmentCatalog.metaFor(g.category).defaultLiningMeters * g.quantity;
      }
      _lining = _lining.copyWith(
        requiredLiningQuantity: req,
        liningQuantity: req,
      );
    }
  }

  Future<void> _nextStep() async {
    switch (_step) {
      case 0: // Customer
        if (_customer == null) {
          _showError('Please select or register a customer to continue.');
          return;
        }
        break;
      case 1: // Trial Size
        final existing = AtelierScope.read(context)
            .measurementService
            .latestForCustomer(_customer!.customerId);
        final matchesExisting = existing != null &&
            existing.trialTopSize == _topTrialSize &&
            existing.trialBottomSize == _bottomTrialSize;
        _loadMeasurementTemplates(preferSavedIfMatching: matchesExisting);
        break;
      case 2: // Measurements
        if (!(_measurementFormKey.currentState?.validate() ?? false)) {
          _showError('Please complete all required measurement fields.');
          return;
        }
        final draft = _buildMeasurementDraft();
        if (_savedOrderMeasurement == null || _measurementDirty) {
          _savedOrderMeasurement = AtelierScope.read(context)
              .measurementService
              .saveMeasurementRecord(
                customerId: _customer!.customerId,
                trialTopSize: _topTrialSize,
                trialBottomSize: _bottomTrialSize,
                topMeasurements: draft.topMeasurements,
                bottomMeasurements: draft.bottomMeasurements,
                notes: draft.notes,
                isStandard: _saveMeasurementAsStandard,
              );
        }
        break;
      case 3: // Fabric Source
        if (_fabricSource == FabricSource.customerOwned &&
            _customerFabricDraft == null) {
          _customerFabricDraft = CustomerFabricModel(
            id: '',
            customerId: _customer!.customerId,
            fabricDescription: '',
            topLength: 2.50,
            topWidth: 44,
            bottomLength: 2.00,
            bottomWidth: 44,
          );
        }
        break;
      case 4: // Fabric Selection
        if (_fabricSource == FabricSource.inHouse) {
          if (_selectedInHouseFabrics.isEmpty) {
            _showError('Please select at least one in-house fabric.');
            return;
          }
        } else {
          if (!(_customerFabricFormKey.currentState?.validate() ?? false)) {
            _showError('Please enter customer fabric description & length.');
            return;
          }
          if ((_customerFabricDraft?.totalFabricMeters ?? 0) <= 0) {
            _showError('Please enter fabric quantity in meters.');
            return;
          }
          if (_customerFabricDraft != null &&
              (_customerFabricDraft!.shawlLength > 0 ||
                  _customerFabricDraft!.shawlFabricImage.isNotEmpty) &&
              !_shawl.shawlIncluded) {
            _shawl = _shawl.copyWith(
              shawlIncluded: true,
              shawlFabric: _customerFabricDraft!.fabricDescription,
              shawlFabricType: _customerFabricDraft!.fabricType,
              shawlPhoto: _customerFabricDraft!.shawlFabricImage,
            );
          }
        }
        break;
      case 5: // Garment Type
        break;
      case 6: // Style Details
        if (_garments.isEmpty) {
          _showError('Please add at least one garment style to the order.');
          return;
        }
        if (!_consumptionSummary.isSufficient) {
          final proceed = await ConfirmationDialog.show(
            context,
            title: 'Fabric Shortage Detected',
            message:
                'Shortage of ${AppFormatters.meters(_consumptionSummary.shortage)}. Do you want to proceed and record this shortage on the order?',
            confirmLabel: 'Proceed Anyway',
          );
          if (!proceed) return;
        }
        _syncDefaultLiningEstimate();
        break;
      case 7: // Lining
        break;
      case 8: // Shawl
        _syncBillingTotals();
        break;
      case 9: // Order Review
        _syncBillingTotals();
        break;
      case 10: // Billing
        break;
      case 11: // Save Order
        _finalizeOrder();
        return;
    }

    if (mounted) {
      setState(() => _step = (_step + 1).clamp(0, 11));
    }
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() => _step--);
    }
  }

  void _finalizeOrder() {
    final controller = AtelierScope.read(context);
    final orderId = controller.orderService.generateNextOrderId();

    // Deduct stock for in-house fabrics
    if (_fabricSource == FabricSource.inHouse) {
      for (final item in _selectedInHouseFabrics) {
        controller.fabricService.deductStock(item.fabric.id, item.totalMeters);
      }
    } else if (_customerFabricDraft != null) {
      controller.measurementService.addCustomerFabric(_customerFabricDraft!);
    }

    final savedMeasurement = _savedOrderMeasurement ?? _buildMeasurementDraft();

    final order = OrderModel(
      id: 'o_${DateTime.now().microsecondsSinceEpoch}',
      orderId: orderId,
      customerId: _customer!.customerId,
      customerName: _customer!.name,
      measurements: savedMeasurement,
      fabricSource: _fabricSource,
      selectedFabrics:
          _fabricSource == FabricSource.inHouse ? _selectedInHouseFabrics : [],
      customerFabrics: _fabricSource == FabricSource.customerOwned &&
              _customerFabricDraft != null
          ? [_customerFabricDraft!]
          : [],
      garments: _garments,
      lining: _lining,
      shawl: _shawl,
      consumption: _consumptionSummary,
      billing: _billing,
      orderStatus: _initialOrderStatus,
      paymentStatus: _paymentStatus,
      assignedMaster: _assignedMaster,
      orderDate: DateTime.now(),
      deliveryDate: DateTime.now().add(const Duration(days: 7)),
      notes: _orderNotes,
    );

    final created = controller.orderService.createOrder(order);
    controller.customerService.markLatestOrder(
      _customer!.customerId,
      created.orderDate,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => OrderConfirmationScreen(
          order: created,
          currencySymbol: controller.billingService.currencySymbol,
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.crimsonRed,
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: 'New Order • Step ${_step + 1} of 12',
        subtitle: _stepTitles[_step],
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Cancel order wizard',
          onPressed: () async {
            final leave = await ConfirmationDialog.show(
              context,
              title: 'Exit Order Workflow?',
              message: 'Unsaved order progress will be discarded.',
              confirmLabel: 'Exit',
              isDestructive: true,
            );
            if (leave && context.mounted) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: ResponsivePageBody(
        maxWidth: 820,
        child: Column(
          children: [
            // Sequential Step Progress Header
            Container(
              color: AppColors.cardWhite,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (_step + 1) / 12,
                      minHeight: 6,
                      backgroundColor: AppColors.statusNeutralBg,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.crimsonRed,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < _stepTitles.length; i++) ...[
                          InkWell(
                            onTap: i < _step
                                ? () => setState(() => _step = i)
                                : null,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: i == _step
                                    ? AppColors.crimsonRed
                                    : (i < _step
                                        ? AppColors.charcoalBlack
                                        : AppColors.softIvory),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: i == _step
                                      ? AppColors.crimsonRed
                                      : AppColors.warmGreige,
                                ),
                              ),
                              child: Text(
                                '${i + 1}. ${_stepTitles[i]}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: i <= _step
                                      ? Colors.white
                                      : AppColors.mutedCharcoal,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Active Step Content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: SingleChildScrollView(
                  key: ValueKey<int>(_step),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: _buildStepBody(),
                ),
              ),
            ),

            // Sticky Bottom Navigation
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.cardWhite,
                border: Border(top: BorderSide(color: AppColors.warmGreige)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    if (_step > 0) ...[
                      SecondaryButton(
                        label: 'Back',
                        icon: Icons.arrow_back_rounded,
                        onPressed: _prevStep,
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: PrimaryButton(
                        label: _nextButtonLabel(),
                        icon: _step == 11
                            ? Icons.check_circle_outline_rounded
                            : Icons.arrow_forward_rounded,
                        onPressed: _nextStep,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _nextButtonLabel() {
    switch (_step) {
      case 9:
        return 'Confirm & Continue to Billing';
      case 10:
        return 'Continue to Save Order';
      case 11:
        return 'Save & Place Order';
      default:
        return 'Next: ${_stepTitles[_step + 1]}';
    }
  }

  Widget _buildStepBody() {
    switch (_step) {
      case 0:
        return _buildStep1Customer();
      case 1:
        return _buildStep2TrialSize();
      case 2:
        return _buildStep3Measurements();
      case 3:
        return _buildStep4FabricSource();
      case 4:
        return _fabricSource == FabricSource.inHouse
            ? FabricSelectionPane(
                selectedFabrics: _selectedInHouseFabrics,
                liningRequired: _lining.liningRequired,
                onLiningChanged: (req) => setState(() {
                  _lining = _lining.copyWith(
                    liningRequired: req,
                    liningSource: LiningSource.inHouse,
                  );
                }),
                onChanged: (list) =>
                    setState(() => _selectedInHouseFabrics = list),
              )
            : CustomerFabricPane(
                customerId: _customer?.customerId ?? '',
                formKey: _customerFabricFormKey,
                initialFabric: _customerFabricDraft,
                onChanged: (cf) => setState(() => _customerFabricDraft = cf),
              );
      case 5:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Garment Type',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Choose the garment category to open physical catalogue style entry.',
              style: TextStyle(fontSize: 12.5, color: AppColors.subtleText),
            ),
            const SizedBox(height: 12),
            GarmentTypeSelectionPane(
              selectedCategory: _activeGarmentCategory,
              onSelectCategory: (cat) {
                setState(() {
                  _activeGarmentCategory = cat;
                  _step = 6;
                });
              },
            ),
          ],
        );
      case 6:
        return StyleEntryPane(
          activeCategory: _activeGarmentCategory,
          garments: _garments,
          initialAvailableFabric: _initialAvailableFabric,
          additionalFabricReceived: _additionalFabricReceived,
          returnExcessToCustomer: _returnExcessToCustomer,
          onGarmentsChanged: (list) => setState(() => _garments = list),
          onAdditionalFabricChanged: (val) =>
              setState(() => _additionalFabricReceived = val),
          onReturnExcessChanged: (val) =>
              setState(() => _returnExcessToCustomer = val),
          onSelectAnotherFabric: () => setState(() => _step = 4),
          onActiveCategoryChanged: (cat) => _activeGarmentCategory = cat,
          initialNeckNote: _fabricSource == FabricSource.customerOwned
              ? _customerFabricDraft?.neckDesign
              : null,
          initialSleeveNote: _fabricSource == FabricSource.customerOwned
              ? _customerFabricDraft?.sleeveDesign
              : null,
          initialPantType: _fabricSource == FabricSource.customerOwned
              ? _customerFabricDraft?.pantType
              : null,
        );
      case 7:
        return LiningManagementPane(
          lining: _lining,
          garments: _garments,
          onChanged: (l) => setState(() => _lining = l),
        );
      case 8:
        return ShawlManagementPane(
          shawl: _shawl,
          onChanged: (s) => setState(() => _shawl = s),
        );
      case 9:
        _syncBillingTotals();
        final nextOrderId =
            AtelierScope.read(context).orderService.generateNextOrderId();
        return OrderSummaryPane(
          customer: _customer,
          measurement: _savedOrderMeasurement ?? _buildMeasurementDraft(),
          fabricSource: _fabricSource,
          selectedFabrics: _selectedInHouseFabrics,
          customerFabrics:
              _customerFabricDraft != null ? [_customerFabricDraft!] : [],
          garments: _garments,
          lining: _lining,
          shawl: _shawl,
          consumption: _consumptionSummary,
          assignedMaster: _assignedMaster,
          notes: _orderNotes,
          onNotesChanged: (n) => _orderNotes = n,
          onEditStep: (targetStep) => setState(() => _step = targetStep),
          orderId: nextOrderId,
          orderDate: DateTime.now(),
          orderStatusLabel: _initialOrderStatus.label,
          billing: _billing,
          paymentStatus: _paymentStatus,
        );
      case 10:
        return BillingPane(
          fabricSource: _fabricSource,
          selectedFabrics: _selectedInHouseFabrics,
          garments: _garments,
          lining: _lining,
          shawl: _shawl,
          totalFabricConsumed: _totalFabricConsumed,
          billing: _billing,
          paymentStatus: _paymentStatus,
          onChanged: (b, st) => setState(() {
            _billing = b;
            _paymentStatus = st;
          }),
        );
      case 11:
      default:
        return _buildStep12SaveOrder();
    }
  }

  Widget _buildStep1Customer() {
    final customerSvc = AtelierScope.of(context).customerService;
    final filtered = customerSvc.searchAndFilter(query: _customerSearchCtrl.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Select or Register Customer',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
              ),
            ),
            SecondaryButton(
              label: 'New Customer',
              icon: Icons.person_add_alt_1_outlined,
              height: 40,
              onPressed: () async {
                final created = await Navigator.of(context).push<CustomerModel>(
                  MaterialPageRoute(
                    builder: (_) =>
                        const CustomerRegistrationScreen(returnToCaller: true),
                  ),
                );
                if (created != null && mounted) {
                  _selectCustomer(created);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_customer != null) ...[
          AtelierCard(
            borderColor: AppColors.crimsonRed,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge.highlight('Selected: ${_customer!.customerId}'),
                    const Spacer(),
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.crimsonRed,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _customer!.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Primary: ${_customer!.primaryContact}${_customer!.secondaryContact.isNotEmpty ? ' • Secondary: ${_customer!.secondaryContact}' : ''}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedCharcoal,
                  ),
                ),
                if (_customer!.address.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Address: ${_customer!.address}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.subtleText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        TextField(
          controller: _customerSearchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search existing customer by name, ID, or phone...',
            prefixIcon: Icon(Icons.search_rounded, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'No customers found',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Register a customer to start creating this tailoring order.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedCharcoal,
                  ),
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Register Customer',
                  icon: Icons.person_add_alt_1_outlined,
                  onPressed: () async {
                    final created =
                        await Navigator.of(context).push<CustomerModel>(
                      MaterialPageRoute(
                        builder: (_) => const CustomerRegistrationScreen(
                          returnToCaller: true,
                        ),
                      ),
                    );
                    if (created != null && mounted) {
                      _selectCustomer(created);
                    }
                  },
                ),
              ],
            ),
          ),
        for (final c in filtered) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AtelierCard(
              onTap: () => _selectCustomer(c),
              borderColor: _customer?.id == c.id
                  ? AppColors.crimsonRed
                  : AppColors.warmGreige,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${c.customerId} — ${c.name}',
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          c.primaryContact,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.mutedCharcoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_customer?.id == c.id)
                    const Icon(
                      Icons.radio_button_checked_rounded,
                      color: AppColors.crimsonRed,
                    )
                  else
                    const Icon(
                      Icons.radio_button_unchecked_rounded,
                      color: AppColors.warmGreige,
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep2TrialSize() {
    final svc = AtelierScope.of(context).measurementService;
    final topPreview = svc.topTemplateForSize(_topTrialSize);
    final bottomPreview = svc.bottomTemplateForSize(_bottomTrialSize);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Top Trial Size',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  StatusBadge.highlight(_topTrialSize),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in AppConstants.trialSizes)
                    ChoiceChip(
                      label: Text(s),
                      selected: _topTrialSize == s,
                      selectedColor: AppColors.crimsonRed,
                      labelStyle: TextStyle(
                        color: _topTrialSize == s
                            ? Colors.white
                            : AppColors.charcoalBlack,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => setState(() => _topTrialSize = s),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Template Preview: Chest ${AppFormatters.inches(topPreview.chest)} • Waist ${AppFormatters.inches(topPreview.waist)} • Seat ${AppFormatters.inches(topPreview.seat)} • Kurti ${AppFormatters.inches(topPreview.garmentLengthKurti)}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.mutedCharcoal,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Bottom Trial Size',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  StatusBadge.highlight(_bottomTrialSize),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in AppConstants.trialSizes)
                    ChoiceChip(
                      label: Text(s),
                      selected: _bottomTrialSize == s,
                      selectedColor: AppColors.crimsonRed,
                      labelStyle: TextStyle(
                        color: _bottomTrialSize == s
                            ? Colors.white
                            : AppColors.charcoalBlack,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => setState(() => _bottomTrialSize = s),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Template Preview: Pant Length ${AppFormatters.inches(bottomPreview.pantLength)} • Elastic ${AppFormatters.inches(bottomPreview.elasticMeasurement)}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.mutedCharcoal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3Measurements() {
    final existing = _customer != null
        ? AtelierScope.of(context)
            .measurementService
            .latestForCustomer(_customer!.customerId)
        : null;

    return Form(
      key: _measurementFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AtelierCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge.highlight(
                      'Top $_topTrialSize / Bottom $_bottomTrialSize',
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _loadMeasurementTemplates(preferSavedIfMatching: false);
                        });
                      },
                      child: const Text('Load Size Template'),
                    ),
                    if (existing != null)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _loadMeasurementTemplates(preferSavedIfMatching: true);
                          });
                        },
                        child: Text('Load ${existing.recordId}'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _SubTabButton(
                        label: 'Top Measurements (21)',
                        selected: _measurementSubTab == 0,
                        onTap: () => setState(() => _measurementSubTab = 0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SubTabButton(
                        label: 'Bottom Measurements',
                        selected: _measurementSubTab == 1,
                        onTap: () => setState(() => _measurementSubTab = 1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_measurementSubTab == 0) ...[
            for (final section in TopMeasurements.sections) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8, top: 4),
                child: Text(
                  section,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final spec in TopMeasurements.specs
                  .where((s) => s.section == section)) ...[
                MeasurementField(
                  label: spec.label,
                  controller: _topControllers[spec.key]!,
                  requiredField: section == 'Body Measurements',
                  onChanged: (_) => _measurementDirty = true,
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 8),
            ],
            SecondaryButton(
              label: 'Switch to Bottom Measurements',
              icon: Icons.arrow_downward_rounded,
              expand: true,
              onPressed: () => setState(() => _measurementSubTab = 1),
            ),
          ] else ...[
            MeasurementField(
              label: 'Pant Length',
              controller: _pantLengthCtrl,
              requiredField: true,
              onChanged: (_) => _measurementDirty = true,
            ),
            const SizedBox(height: 8),
            MeasurementField(
              label: 'Elastic Measurement',
              controller: _elasticCtrl,
              requiredField: true,
              onChanged: (_) => _measurementDirty = true,
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _customBottomFields.length; i++) ...[
              MeasurementField(
                label: _customBottomFields[i].label,
                controller: _customBottomFields[i].ctrl,
                onChanged: (_) => _measurementDirty = true,
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            TextFormField(
              controller: _measurementNotesCtrl,
              onChanged: (_) => _measurementDirty = true,
              decoration: const InputDecoration(
                labelText: 'Measurement Notes (Optional)',
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                "Save as Customer's Standard Measurements",
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              value: _saveMeasurementAsStandard,
              activeTrackColor: AppColors.crimsonRed,
              onChanged: (v) {
                setState(() {
                  _saveMeasurementAsStandard = v;
                  _measurementDirty = true;
                });
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep4FabricSource() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Fabric Source',
          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Choose whether the customer is purchasing studio fabric or bringing their own.',
          style: TextStyle(fontSize: 13, color: AppColors.subtleText),
        ),
        const SizedBox(height: 14),
        _FabricSourceOptionCard(
          title: 'Option A — In-house Fabric Purchase',
          subtitle:
              'Select from Running Fabrics or Unstitched Salwar Materials, scan QR tags, validate stock & compute fabric pricing.',
          icon: Icons.layers_outlined,
          selected: _fabricSource == FabricSource.inHouse,
          onTap: () => setState(() => _fabricSource = FabricSource.inHouse),
        ),
        const SizedBox(height: 12),
        _FabricSourceOptionCard(
          title: 'Option B — Customer-Owned Fabric',
          subtitle:
              'Upload Top/Bottom/Additional fabric photos, measure fabric in meters & record customer lining availability.',
          icon: Icons.add_photo_alternate_outlined,
          selected: _fabricSource == FabricSource.customerOwned,
          onTap: () =>
              setState(() => _fabricSource = FabricSource.customerOwned),
        ),
      ],
    );
  }

  Widget _buildStep12SaveOrder() {
    final controller = AtelierScope.of(context);
    final currency = controller.billingService.currencySymbol;
    final nextOrderId = controller.orderService.generateNextOrderId();
    final masters = controller.masters;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AtelierCard(
          borderColor: AppColors.crimsonRed,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusBadge.highlight(nextOrderId),
                  const SizedBox(width: 8),
                  StatusBadge.paymentStatus(_paymentStatus),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Ready to Save Order for ${_customer?.name ?? ''}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_garments.length} garment item(s) • Total ${AppFormatters.currency(_billing.totalAmount, symbol: currency)} (${_billing.billMode.label})',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.mutedCharcoal,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Assign Master Tailor',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final name = await SingleValueInputDialog.show(
                        context,
                        title: 'Add Master Tailor',
                        labelText: 'Master Name *',
                        keyboardType: TextInputType.name,
                        confirmLabel: 'Add Master',
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Master name is required'
                            : null,
                      );
                      if (name != null && mounted) {
                        controller.addMaster(name: name);
                        setState(() => _assignedMaster = name);
                      }
                    },
                    icon: const Icon(Icons.person_add_outlined, size: 16),
                    label: const Text('Add Master'),
                  ),
                ],
              ),
              if (masters.isEmpty)
                const Text(
                  'No masters added yet. Tap "Add Master" to assign this order.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.subtleText),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in masters)
                      ChoiceChip(
                        label: Text(m.name),
                        selected: _assignedMaster == m.name,
                        selectedColor: AppColors.crimsonRed,
                        labelStyle: TextStyle(
                          color: _assignedMaster == m.name
                              ? Colors.white
                              : AppColors.charcoalBlack,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            setState(() => _assignedMaster = m.name),
                      ),
                  ],
                ),
              const SizedBox(height: 16),
              const Text(
                'Initial Order Status',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final st in [
                    OrderStatus.confirmed,
                    OrderStatus.inProgress,
                    OrderStatus.draft,
                  ])
                    ChoiceChip(
                      label: Text(st.label),
                      selected: _initialOrderStatus == st,
                      selectedColor: AppColors.charcoalBlack,
                      labelStyle: TextStyle(
                        color: _initialOrderStatus == st
                            ? Colors.white
                            : AppColors.charcoalBlack,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) =>
                          setState(() => _initialOrderStatus = st),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SubTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.charcoalBlack : AppColors.softIvory,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.charcoalBlack : AppColors.warmGreige,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.charcoalBlack,
          ),
        ),
      ),
    );
  }
}

class _FabricSourceOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _FabricSourceOptionCard({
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
      borderColor: selected ? AppColors.crimsonRed : AppColors.warmGreige,
      backgroundColor:
          selected ? AppColors.crimsonSoft.withValues(alpha: 0.4) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: selected ? AppColors.crimsonRed : AppColors.softIvory,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: selected ? Colors.white : AppColors.charcoalBlack,
            ),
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
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.mutedCharcoal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
            color: selected ? AppColors.crimsonRed : AppColors.warmGreige,
          ),
        ],
      ),
    );
  }
}
