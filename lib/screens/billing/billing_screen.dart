import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/fabric_model.dart';
import '../../models/garment_model.dart';
import '../../models/lining_model.dart';
import '../../models/order_model.dart';
import '../../models/shawl_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';

/// Interactive Billing Pane computing Fabric, Garment, Lining, Contrast Lining,
/// Shawl, Additional Charges, Discount, and Payment Status.
class BillingPane extends StatefulWidget {
  final FabricSource fabricSource;
  final List<SelectedFabricItem> selectedFabrics;
  final List<GarmentModel> garments;
  final LiningModel lining;
  final ShawlModel shawl;
  final double totalFabricConsumed;
  final BillingModel billing;
  final PaymentStatus paymentStatus;
  final void Function(BillingModel billing, PaymentStatus status) onChanged;

  const BillingPane({
    super.key,
    required this.fabricSource,
    required this.selectedFabrics,
    required this.garments,
    required this.lining,
    required this.shawl,
    required this.totalFabricConsumed,
    required this.billing,
    required this.paymentStatus,
    required this.onChanged,
  });

  @override
  State<BillingPane> createState() => _BillingPaneState();
}

class _BillingPaneState extends State<BillingPane> {
  Future<void> _addAdditionalCharge() async {
    final item = await showDialog<AdditionalChargeItem>(
      context: context,
      builder: (_) => const _AddChargeDialog(),
    );

    if (item != null && mounted) {
      final updated = widget.billing.copyWith(
        additionalChargeItems: [...widget.billing.additionalChargeItems, item],
      );
      final status = AtelierScope.read(context)
          .billingService
          .derivePaymentStatus(updated.totalAmount, updated.amountPaid);
      widget.onChanged(updated, status);
    }
  }

  Future<void> _editDiscount() async {
    final result = await SingleValueInputDialog.show(
      context,
      title: 'Apply Discount',
      labelText: 'Discount Amount',
      initialValue: AppFormatters.cleanNumber(widget.billing.discount),
      confirmLabel: 'Apply',
      validator: (v) => AppValidators.positiveNumber(
        v,
        label: 'Discount',
        allowZero: true,
      ),
    );

    if (result != null && mounted) {
      final disc = double.tryParse(result) ?? 0;
      final updated = widget.billing.copyWith(discount: disc);
      final status = AtelierScope.read(context)
          .billingService
          .derivePaymentStatus(updated.totalAmount, updated.amountPaid);
      widget.onChanged(updated, status);
    }
  }

  Future<void> _recordPartialPayment() async {
    final result = await SingleValueInputDialog.show(
      context,
      title: 'Record Payment Amount',
      labelText: 'Amount Paid',
      initialValue: AppFormatters.cleanNumber(
        widget.billing.amountPaid > 0
            ? widget.billing.amountPaid
            : (widget.billing.totalAmount / 2).roundToDouble(),
      ),
      confirmLabel: 'Save Payment',
      validator: (v) => AppValidators.positiveNumber(
        v,
        label: 'Amount',
        allowZero: true,
      ),
    );

    if (result != null && mounted) {
      final paid = double.tryParse(result) ?? 0;
      final updated = widget.billing.copyWith(amountPaid: paid);
      final status = AtelierScope.read(context)
          .billingService
          .derivePaymentStatus(updated.totalAmount, paid);
      widget.onChanged(updated, status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = AtelierScope.of(context).billingService.currencySymbol;
    final b = widget.billing;

    final lineItems = <({String item, String qty, String unit, double unitPrice, double total})>[
      if (widget.fabricSource == FabricSource.inHouse)
        for (final f in widget.selectedFabrics)
          (
            item:
                'Fabric Consumed: ${f.fabric.fabricName} (${f.fabric.fabricCode})',
            qty: AppFormatters.cleanNumber(f.totalMeters),
            unit: 'm',
            unitPrice: f.fabric.pricePerMeter,
            total: f.totalCost,
          )
      else
        (
          item: 'Total Fabric Consumed (Customer-Owned Fabric)',
          qty: AppFormatters.cleanNumber(widget.totalFabricConsumed),
          unit: 'm',
          unitPrice: 0,
          total: 0,
        ),
      for (final g in widget.garments) ...[
        (
          item: 'Garment Type: ${g.category}',
          qty: '${g.quantity}',
          unit: 'pc',
          unitPrice: g.garmentTypePrice,
          total: g.totalTypePrice,
        ),
        (
          item: 'Style Chosen: ${g.styleName} (${g.styleNumber})',
          qty: '${g.quantity}',
          unit: 'pc',
          unitPrice: g.price,
          total: g.totalStylePrice,
        ),
      ],
      if (widget.lining.liningRequired)
        (
          item:
              'Lining (${widget.lining.liningSource.label} • ${widget.lining.liningFabricType})',
          qty: AppFormatters.cleanNumber(widget.lining.totalProvidedMeters),
          unit: 'm',
          unitPrice: widget.lining.liningSource == LiningSource.inHouse
              ? widget.lining.pricePerMeter
              : 0,
          total: b.liningCost,
        ),
      if (widget.lining.liningRequired && widget.lining.contrastLining)
        (
          item: 'Contrast Lining (${widget.lining.contrastLiningType})',
          qty: AppFormatters.cleanNumber(widget.lining.contrastLiningQuantity),
          unit: 'm',
          unitPrice: widget.lining.contrastPricePerMeter,
          total: b.contrastLiningCost,
        ),
      if (widget.shawl.shawlIncluded)
        (
          item: 'Shawl (${widget.shawl.shawlFabric})',
          qty: '${widget.shawl.shawlQuantity}',
          unit: 'pc',
          unitPrice: widget.shawl.shawlQuantity > 0
              ? b.shawlCost / widget.shawl.shawlQuantity
              : b.shawlCost,
          total: b.shawlCost,
        ),
      for (final ac in b.additionalChargeItems)
        (
          item: ac.label,
          qty: '1',
          unit: 'fee',
          unitPrice: ac.amount,
          total: ac.amount,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Handwritten Billing Table Format (Item, Style, Fabric Consumption, Lining, Price/m, Price/style)
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Customisation Billing Sheet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowHeight: 38,
                  dataRowMinHeight: 40,
                  dataRowMaxHeight: 52,
                  columnSpacing: 18,
                  horizontalMargin: 8,
                  headingTextStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoalBlack,
                  ),
                  dataTextStyle: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.charcoalBlack,
                  ),
                  columns: const [
                    DataColumn(label: Text('Item')),
                    DataColumn(label: Text('Style')),
                    DataColumn(label: Text('Fabric')),
                    DataColumn(label: Text('Lining')),
                    DataColumn(label: Text('Type Price')),
                    DataColumn(label: Text('Style Price')),
                  ],
                  rows: [
                    for (final g in widget.garments)
                      DataRow(
                        cells: [
                          DataCell(Text('${g.quantity}× ${g.category}')),
                          DataCell(Text(g.styleName)),
                          DataCell(
                            Text(AppFormatters.cleanNumber(g.totalFabricRequired)),
                          ),
                          DataCell(
                            Text(
                              widget.lining.liningRequired
                                  ? AppFormatters.cleanNumber(
                                      g.category == 'Pant'
                                          ? widget.lining.pantLiningQuantity
                                          : widget.lining.liningQuantity,
                                    )
                                  : 'No',
                            ),
                          ),
                          DataCell(
                            Text(
                              AppFormatters.currency(
                                g.totalTypePrice,
                                symbol: currency,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              AppFormatters.currency(
                                g.totalStylePrice,
                                symbol: currency,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Invoice Line Items Card
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Invoice Breakdown',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  StatusBadge.paymentStatus(widget.paymentStatus),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Total Fabric Consumed: ${AppFormatters.meters(widget.totalFabricConsumed)}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.subtleText,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              for (var i = 0; i < lineItems.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lineItems[i].item,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${lineItems[i].qty} ${lineItems[i].unit} × ${AppFormatters.currency(lineItems[i].unitPrice, symbol: currency)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.subtleText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppFormatters.currency(
                          lineItems[i].total,
                          symbol: currency,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < lineItems.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Additional Charges & Discount Controls
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SecondaryButton(
                    label: 'Add Additional Charge',
                    icon: Icons.add_rounded,
                    height: 40,
                    onPressed: _addAdditionalCharge,
                  ),
                  SecondaryButton(
                    label: 'Add Discount',
                    icon: Icons.discount_outlined,
                    height: 40,
                    onPressed: _editDiscount,
                  ),
                ],
              ),
              if (b.additionalChargeItems.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final ac in b.additionalChargeItems)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          ac.label,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Text(
                        AppFormatters.currency(ac.amount, symbol: currency),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        tooltip: 'Remove charge',
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.crimsonRed,
                        ),
                        onPressed: () {
                          final updatedList =
                              List<AdditionalChargeItem>.from(
                            b.additionalChargeItems,
                          )..removeWhere((e) => e.id == ac.id);
                          final updated = b.copyWith(
                            additionalChargeItems: updatedList,
                          );
                          final st = AtelierScope.read(context)
                              .billingService
                              .derivePaymentStatus(
                                updated.totalAmount,
                                updated.amountPaid,
                              );
                          widget.onChanged(updated, st);
                        },
                      ),
                    ],
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Total Summary & Part Bill / Full Bill Actions
        AtelierCard(
          borderColor: AppColors.charcoalBlack,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Billing Mode',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Full Bill')),
                      selected: b.billMode == BillMode.fullBill,
                      selectedColor: AppColors.crimsonRed,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: b.billMode == BillMode.fullBill
                            ? Colors.white
                            : AppColors.charcoalBlack,
                      ),
                      onSelected: (_) {
                        final updated = b.copyWith(
                          billMode: BillMode.fullBill,
                          amountPaid: b.totalAmount,
                        );
                        widget.onChanged(updated, PaymentStatus.paid);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Part Bill')),
                      selected: b.billMode == BillMode.partBill,
                      selectedColor: AppColors.charcoalBlack,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: b.billMode == BillMode.partBill
                            ? Colors.white
                            : AppColors.charcoalBlack,
                      ),
                      onSelected: (_) {
                        final updated = b.copyWith(billMode: BillMode.partBill);
                        final st = AtelierScope.read(context)
                            .billingService
                            .derivePaymentStatus(
                              updated.totalAmount,
                              updated.amountPaid,
                            );
                        widget.onChanged(updated, st);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _BillSumRow(
                'Fabric Consumed (${AppFormatters.meters(widget.totalFabricConsumed)}) & Price',
                b.fabricCost,
                currency,
              ),
              _BillSumRow('Garment Type Price', b.garmentTypeCost, currency),
              _BillSumRow('Style Price', b.styleCost, currency),
              if (b.garmentTypeCost == 0 && b.styleCost == 0 && b.garmentCost > 0)
                _BillSumRow('Garment Cost', b.garmentCost, currency),
              _BillSumRow(
                widget.lining.allowPartBilling
                    ? 'Lining Price (Part-Billed Shortage)'
                    : 'Lining Price',
                b.liningCost,
                currency,
              ),
              if (b.contrastLiningCost > 0)
                _BillSumRow(
                  'Contrast Lining Cost',
                  b.contrastLiningCost,
                  currency,
                ),
              if (b.shawlCost > 0) _BillSumRow('Shawl Cost', b.shawlCost, currency),
              if (b.additionalCharges > 0)
                _BillSumRow(
                  'Additional Charges',
                  b.additionalCharges,
                  currency,
                ),
              if (b.discount > 0)
                _BillSumRow(
                  'Discount',
                  -b.discount,
                  currency,
                  valueColor: AppColors.statusConfirmed,
                ),
              const Divider(height: 20),
              Row(
                children: [
                  const Text(
                    'Total Amount',
                    style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    AppFormatters.currency(b.totalAmount, symbol: currency),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.crimsonRed,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Paid: ${AppFormatters.currency(b.amountPaid, symbol: currency)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.statusConfirmed,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Balance Due: ${AppFormatters.currency(b.balanceDue, symbol: currency)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedCharcoal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SecondaryButton(
                    label: 'Mark as Paid',
                    icon: Icons.check_circle_outline_rounded,
                    height: 40,
                    onPressed: () {
                      final updated = b.copyWith(amountPaid: b.totalAmount);
                      widget.onChanged(updated, PaymentStatus.paid);
                    },
                  ),
                  SecondaryButton(
                    label: 'Partial Payment',
                    icon: Icons.payments_outlined,
                    height: 40,
                    onPressed: _recordPartialPayment,
                  ),
                  SecondaryButton(
                    label: 'Mark as Pending',
                    icon: Icons.schedule_rounded,
                    height: 40,
                    onPressed: () {
                      final updated = b.copyWith(amountPaid: 0);
                      widget.onChanged(updated, PaymentStatus.unpaid);
                    },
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

class _BillSumRow extends StatelessWidget {
  final String label;
  final double amount;
  final String currency;
  final Color? valueColor;

  const _BillSumRow(this.label, this.amount, this.currency, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.mutedCharcoal,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            AppFormatters.currency(amount, symbol: currency),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.charcoalBlack,
            ),
          ),
        ],
      ),
    );
  }
}

/// Standalone screen for editing and saving an existing order's bill.
class BillingScreen extends StatefulWidget {
  final OrderModel order;

  const BillingScreen({super.key, required this.order});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  late BillingModel _billing;
  late PaymentStatus _paymentStatus;

  @override
  void initState() {
    super.initState();
    _billing = widget.order.billing;
    _paymentStatus = widget.order.paymentStatus;
  }

  void _saveBill() {
    AtelierScope.read(context).orderService.updateOrderBilling(
          widget.order.id,
          _billing,
          _paymentStatus,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Billing saved for ${widget.order.orderId}.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: 'Billing • ${widget.order.orderId}',
        subtitle: widget.order.customerName,
      ),
      body: ResponsivePageBody(
        maxWidth: 740,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: BillingPane(
                  fabricSource: widget.order.fabricSource,
                  selectedFabrics: widget.order.selectedFabrics,
                  garments: widget.order.garments,
                  lining: widget.order.lining,
                  shawl: widget.order.shawl,
                  totalFabricConsumed: widget.order.consumption.fabricConsumed,
                  billing: _billing,
                  paymentStatus: _paymentStatus,
                  onChanged: (b, st) => setState(() {
                    _billing = b;
                    _paymentStatus = st;
                  }),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.cardWhite,
                border: Border(top: BorderSide(color: AppColors.warmGreige)),
              ),
              child: SafeArea(
                top: false,
                child: PrimaryButton(
                  label: 'Save Bill',
                  icon: Icons.receipt_long_rounded,
                  onPressed: _saveBill,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddChargeDialog extends StatefulWidget {
  const _AddChargeDialog();

  @override
  State<_AddChargeDialog> createState() => _AddChargeDialogState();
}

class _AddChargeDialogState extends State<_AddChargeDialog> {
  final _key = GlobalKey<FormState>();
  final _labelCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _labelCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Additional Charge'),
      content: Form(
        key: _key,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _labelCtrl,
              decoration: const InputDecoration(
                labelText: 'Charge Description *',
                hintText: 'e.g. Hand Embroidery, Express Stitching',
              ),
              validator: (v) =>
                  AppValidators.requiredText(v, fieldName: 'Description'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount *'),
              validator: (v) =>
                  AppValidators.positiveNumber(v, label: 'Amount'),
            ),
          ],
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_key.currentState?.validate() ?? false) {
              Navigator.of(context).pop(
                AdditionalChargeItem(
                  id: 'ac_${DateTime.now().microsecondsSinceEpoch}',
                  label: _labelCtrl.text.trim(),
                  amount: double.parse(_amountCtrl.text.trim()),
                ),
              );
            }
          },
          child: const Text('Add Charge'),
        ),
      ],
    );
  }
}
