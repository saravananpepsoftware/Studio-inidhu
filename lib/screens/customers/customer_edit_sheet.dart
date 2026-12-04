import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';
import '../fabrics/customer_fabric_screen.dart';
import '../measurements/measurement_history_screen.dart';
import '../measurements/top_measurements_screen.dart';
import '../measurements/trial_size_selection_screen.dart';
import '../orders/order_detail_screen.dart';
import '../orders/order_workflow_screen.dart';

/// Comprehensive modal bottom sheet showing all customer details in Edit view:
/// Profile & Contact info, Preferences, Latest Measurements, Orders, and Fabric Inventory.
class CustomerEditSheet extends StatefulWidget {
  final CustomerModel customer;

  const CustomerEditSheet({super.key, required this.customer});

  @override
  State<CustomerEditSheet> createState() => _CustomerEditSheetState();
}

class _CustomerEditSheetState extends State<CustomerEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _primaryCtrl;
  late final TextEditingController _secondaryCtrl;
  late final TextEditingController _whatsappCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _tailoringPrefCtrl;
  late final TextEditingController _liningPrefCtrl;
  late final TextEditingController _shawlPrefCtrl;
  late bool _isActive;
  late bool _whatsappVerified;

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    _nameCtrl = TextEditingController(text: c.name);
    _primaryCtrl = TextEditingController(text: c.primaryContact);
    _secondaryCtrl = TextEditingController(text: c.secondaryContact);
    _whatsappCtrl = TextEditingController(text: c.whatsappNumber);
    _addressCtrl = TextEditingController(text: c.address);
    _notesCtrl = TextEditingController(text: c.notes);
    _tailoringPrefCtrl = TextEditingController(text: c.tailoringPreferences);
    _liningPrefCtrl = TextEditingController(text: c.liningPreferences);
    _shawlPrefCtrl = TextEditingController(text: c.shawlPreferences);
    _isActive = c.isActive;
    _whatsappVerified = c.whatsappVerified;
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
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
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
      tailoringPreferences: _tailoringPrefCtrl.text.trim(),
      liningPreferences: _liningPrefCtrl.text.trim(),
      shawlPreferences: _shawlPrefCtrl.text.trim(),
      isActive: _isActive,
    );
    AtelierScope.read(context).customerService.updateCustomer(updated);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Updated ${updated.name} (${updated.customerId}).'),
      ),
    );
  }

  Future<void> _delete() async {
    final confirm = await ConfirmationDialog.show(
      context,
      title: 'Delete Customer?',
      message:
          'Remove ${widget.customer.name} (${widget.customer.customerId}) from the active customer directory?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirm || !mounted) return;
    AtelierScope.read(context).customerService.deleteCustomer(widget.customer.id);
    Navigator.of(context).pop();
  }

  Future<void> _editMeasurements(BuildContext context) async {
    final measurementSvc = AtelierScope.read(context).measurementService;
    final latest = measurementSvc.latestForCustomer(widget.customer.customerId);

    if (latest != null) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TopMeasurementsScreen(
            customer: widget.customer,
            trialTopSize: latest.trialTopSize,
            trialBottomSize: latest.trialBottomSize,
            initialTop: latest.topMeasurements,
            initialBottom: latest.bottomMeasurements,
          ),
        ),
      );
    } else {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TrialSizeSelectionScreen(customer: widget.customer),
        ),
      );
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final currency = controller.billingService.currencySymbol;
    final records = controller.measurementService
        .recordsForCustomer(widget.customer.customerId);
    final latestMeasurement = records.isNotEmpty ? records.first : null;
    final orders =
        controller.orderService.ordersForCustomer(widget.customer.customerId);
    final customerFabrics = controller.measurementService
        .fabricsForCustomer(widget.customer.customerId);
    final swatches =
        controller.fabricService.swatchesForCustomer(widget.customer.customerId);

    return Scaffold(
      backgroundColor: AppColors.softLavender,
      body: SafeArea(
        bottom: false,
        child: ResponsivePageBody(
          maxWidth: 760,
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => Navigator.of(context).maybePop(),
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFECE6F6),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0E141322),
                                  blurRadius: 10,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              size: 19,
                              color: AppColors.obsidianDark,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Edit ${widget.customer.customerId}',
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: AppColors.obsidianDark,
                                letterSpacing: -0.3,
                              ),
                            ),
                            Text(
                              '${widget.customer.name} • Registered ${AppFormatters.date(widget.customer.createdAt)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.subtleText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _delete,
                        tooltip: 'Delete customer',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.errorRed,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFEAE2F6)),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                    children: [
                        // 1. Contact & Profile Details
                        _EditSectionCard(
                          title: 'Profile & Contact Details',
                          icon: Icons.person_outline_rounded,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                StatusBadge.highlight(
                                  'ID: ${widget.customer.customerId}',
                                ),
                                StatusBadge.neutral(
                                  'Registered ${AppFormatters.date(widget.customer.createdAt)}',
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Customer Name *',
                              ),
                              validator: (v) => AppValidators.requiredText(
                                v,
                                fieldName: 'Customer name',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _primaryCtrl,
                              keyboardType: TextInputType.phone,
                              inputFormatters:
                                  AppValidators.phoneInputFormatters,
                              decoration: const InputDecoration(
                                labelText: 'Primary Contact *',
                              ),
                              validator: (v) => AppValidators.requiredPhone(
                                v,
                                label: 'primary contact',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _secondaryCtrl,
                              keyboardType: TextInputType.phone,
                              inputFormatters:
                                  AppValidators.phoneInputFormatters,
                              decoration: const InputDecoration(
                                labelText: 'Secondary Contact',
                              ),
                              validator: (v) => AppValidators.optionalPhone(
                                v,
                                label: 'secondary contact',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _whatsappCtrl,
                              keyboardType: TextInputType.phone,
                              inputFormatters:
                                  AppValidators.phoneInputFormatters,
                              decoration: const InputDecoration(
                                labelText: 'WhatsApp Number',
                              ),
                              validator: (v) => AppValidators.optionalPhone(
                                v,
                                label: 'WhatsApp number',
                              ),
                            ),
                            const SizedBox(height: 8),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              tileColor: Colors.transparent,
                              title: const Text('WhatsApp Verified'),
                              value: _whatsappVerified,
                              activeTrackColor: AppColors.royalPurple,
                              onChanged: (v) =>
                                  setState(() => _whatsappVerified = v),
                            ),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              tileColor: Colors.transparent,
                              title: const Text('Active Customer'),
                              value: _isActive,
                              activeTrackColor: AppColors.royalPurple,
                              onChanged: (v) => setState(() => _isActive = v),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _addressCtrl,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Shipping Address',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _notesCtrl,
                              maxLines: 2,
                              decoration:
                                  const InputDecoration(labelText: 'Notes'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 2. Tailoring Preferences
                        _EditSectionCard(
                          title: 'Tailoring & Style Preferences',
                          icon: Icons.checkroom_outlined,
                          children: [
                            TextFormField(
                              controller: _tailoringPrefCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Tailoring Preferences',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _liningPrefCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Lining Preferences',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _shawlPrefCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Shawl Preferences',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 3. Measurements Summary + Edit Trigger
                        _EditSectionCard(
                          title: 'Measurements (${records.length})',
                          icon: Icons.straighten_rounded,
                          action: Wrap(
                            spacing: 6,
                            children: [
                              if (records.isNotEmpty)
                                TextButton(
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => MeasurementHistoryScreen(
                                        customer: widget.customer,
                                      ),
                                    ),
                                  ),
                                  child: const Text('History'),
                                ),
                              TextButton.icon(
                                onPressed: () => _editMeasurements(context),
                                icon: const Icon(Icons.edit_outlined, size: 16),
                                label: Text(
                                  latestMeasurement == null ? 'Add' : 'Edit',
                                ),
                              ),
                            ],
                          ),
                          children: [
                            if (latestMeasurement == null)
                              const Text(
                                'No measurements recorded yet. Tap Add to record trial sizes & body measurements.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.subtleText,
                                ),
                              )
                            else ...[
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  StatusBadge.highlight(
                                    'Top ${latestMeasurement.trialTopSize} / Bottom ${latestMeasurement.trialBottomSize}',
                                  ),
                                  StatusBadge.neutral(
                                    latestMeasurement.recordId,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  _MiniSpecPill(
                                    'Chest',
                                    AppFormatters.inches(
                                      latestMeasurement.topMeasurements.chest,
                                    ),
                                  ),
                                  _MiniSpecPill(
                                    'Waist',
                                    AppFormatters.inches(
                                      latestMeasurement.topMeasurements.waist,
                                    ),
                                  ),
                                  _MiniSpecPill(
                                    'Seat',
                                    AppFormatters.inches(
                                      latestMeasurement.topMeasurements.seat,
                                    ),
                                  ),
                                  _MiniSpecPill(
                                    'Shoulder',
                                    AppFormatters.inches(
                                      latestMeasurement
                                          .topMeasurements.shoulder,
                                    ),
                                  ),
                                  _MiniSpecPill(
                                    'Kurti',
                                    AppFormatters.inches(
                                      latestMeasurement
                                          .topMeasurements.garmentLengthKurti,
                                    ),
                                  ),
                                  _MiniSpecPill(
                                    'Pant Len',
                                    AppFormatters.inches(
                                      latestMeasurement
                                          .bottomMeasurements.pantLength,
                                    ),
                                  ),
                                  _MiniSpecPill(
                                    'Elastic',
                                    AppFormatters.inches(
                                      latestMeasurement.bottomMeasurements
                                          .elasticMeasurement,
                                    ),
                                  ),
                                ],
                              ),
                              if (latestMeasurement.displayNote.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Note: ${latestMeasurement.displayNote}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.mutedCharcoal,
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 4. Customer Orders
                        _EditSectionCard(
                          title: 'Orders (${orders.length})',
                          icon: Icons.receipt_long_outlined,
                          action: TextButton.icon(
                            onPressed: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => OrderWorkflowScreen(
                                    initialCustomer: widget.customer,
                                  ),
                                ),
                              );
                              if (mounted) setState(() {});
                            },
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: const Text('New Order'),
                          ),
                          children: [
                            if (orders.isEmpty)
                              const Text(
                                'No tailoring orders placed for this customer yet.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.subtleText,
                                ),
                              )
                            else
                              for (var i = 0; i < orders.length; i++) ...[
                                if (i > 0) const Divider(height: 14),
                                InkWell(
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => OrderDetailScreen(
                                        orderId: orders[i].id,
                                      ),
                                    ),
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Wrap(
                                                spacing: 6,
                                                runSpacing: 4,
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                children: [
                                                  Text(
                                                    orders[i].orderId,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      fontSize: 13.5,
                                                    ),
                                                  ),
                                                  StatusBadge.orderStatus(
                                                    orders[i].orderStatus,
                                                  ),
                                                  StatusBadge.paymentStatus(
                                                    orders[i].paymentStatus,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                '${orders[i].garmentSummary} • Total ${AppFormatters.currency(orders[i].billing.totalAmount, symbol: currency)}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.subtleText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          size: 20,
                                          color: AppColors.subtleText,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 5. Fabric Inventory & Trial Swatches
                        _EditSectionCard(
                          title:
                              'Fabric Inventory (${customerFabrics.length + swatches.length})',
                          icon: Icons.layers_outlined,
                          action: TextButton.icon(
                            onPressed: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CustomerFabricScreen(
                                    customer: widget.customer,
                                  ),
                                ),
                              );
                              if (mounted) setState(() {});
                            },
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: const Text('Add Fabric'),
                          ),
                          children: [
                            if (customerFabrics.isEmpty && swatches.isEmpty)
                              const Text(
                                'No customer-supplied fabrics or trial swatches recorded yet.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.subtleText,
                                ),
                              ),
                            for (var i = 0; i < customerFabrics.length; i++) ...[
                              if (i > 0) const Divider(height: 12),
                              Text(
                                '${customerFabrics[i].fabricDescription} (${customerFabrics[i].fabricType})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Top: ${AppFormatters.meters(customerFabrics[i].topLength)} • Bottom: ${AppFormatters.meters(customerFabrics[i].bottomLength)}'
                                '${customerFabrics[i].shawlLength > 0 ? ' • Shawl: ${AppFormatters.meters(customerFabrics[i].shawlLength)}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mutedCharcoal,
                                ),
                              ),
                              Text(
                                'Top Lining: ${customerFabrics[i].liningAvailable ? 'Yes (${AppFormatters.meters(customerFabrics[i].liningQuantity)})' : 'No'}'
                                ' • Pant Lining: ${customerFabrics[i].pantLiningAvailable ? 'Yes (${AppFormatters.meters(customerFabrics[i].pantLiningQuantity)})' : 'No'}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.subtleText,
                                ),
                              ),
                            ],
                            for (final sw in swatches) ...[
                              const Divider(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Swatch: ${sw.fabricName} (${sw.fabricCode}) • ${AppFormatters.meters(sw.trialLengthMeters)}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  StatusBadge.swatchStatus(sw.status),
                                ],
                              ),
                            ],
                          ],
                        ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFEEE8F7))),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      SecondaryButton(
                        label: 'Cancel',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Save Changes',
                          onPressed: _save,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
}

class _EditSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? action;
  final List<Widget> children;

  const _EditSectionCard({
    required this.title,
    required this.icon,
    required this.children,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEEE7F8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B5B17C2),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppColors.royalPurple),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.obsidianDark,
                    ),
                  ),
                ),
                ?action,
              ],
            ),
            const Divider(height: 16, color: Color(0xFFF3EEFA)),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _MiniSpecPill extends StatelessWidget {
  final String label;
  final String value;

  const _MiniSpecPill(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF5EFFD),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFEBE1FB)),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppColors.obsidianDark,
        ),
      ),
    );
  }
}
