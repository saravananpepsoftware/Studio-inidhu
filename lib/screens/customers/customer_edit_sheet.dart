import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';

/// Modal bottom sheet to update customer details, WhatsApp status, or delete customer.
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
      SnackBar(content: Text('Updated ${updated.name} (${updated.customerId}).')),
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.86,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        expand: false,
        builder: (context, scrollCtrl) {
          return Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.warmGreige,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Edit ${widget.customer.customerId}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _delete,
                        tooltip: 'Delete customer',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.crimsonRed,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.all(20),
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(labelText: 'Customer Name *'),
                        validator: (v) => AppValidators.requiredText(
                          v,
                          fieldName: 'Customer name',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _primaryCtrl,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(labelText: 'Primary Contact *'),
                        validator: (v) =>
                            AppValidators.requiredPhone(v, label: 'primary contact'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _secondaryCtrl,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(labelText: 'Secondary Contact'),
                        validator: (v) => AppValidators.optionalPhone(
                          v,
                          label: 'secondary contact',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _whatsappCtrl,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(labelText: 'WhatsApp Number'),
                        validator: (v) =>
                            AppValidators.optionalPhone(v, label: 'WhatsApp number'),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('WhatsApp Verified'),
                        value: _whatsappVerified,
                        activeTrackColor: AppColors.crimsonRed,
                        onChanged: (v) => setState(() => _whatsappVerified = v),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Active Customer'),
                        value: _isActive,
                        activeTrackColor: AppColors.crimsonRed,
                        onChanged: (v) => setState(() => _isActive = v),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _addressCtrl,
                        maxLines: 2,
                        decoration:
                            const InputDecoration(labelText: 'Shipping Address'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _tailoringPrefCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tailoring Preferences',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _liningPrefCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Lining Preferences'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _shawlPrefCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Shawl Preferences'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Notes'),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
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
              ],
            ),
          );
        },
      ),
    );
  }
}

