import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/measurement_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/measurement_field.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';

/// Bottom Measurement form (Pant Length, Elastic Measurement, plus configurable fields).
class BottomMeasurementsScreen extends StatefulWidget {
  final CustomerModel customer;
  final String trialTopSize;
  final String trialBottomSize;
  final TopMeasurements topMeasurements;
  final BottomMeasurements initialBottom;
  final bool saveAsStandard;

  const BottomMeasurementsScreen({
    super.key,
    required this.customer,
    required this.trialTopSize,
    required this.trialBottomSize,
    required this.topMeasurements,
    required this.initialBottom,
    this.saveAsStandard = true,
  });

  @override
  State<BottomMeasurementsScreen> createState() =>
      _BottomMeasurementsScreenState();
}

class _BottomMeasurementsScreenState extends State<BottomMeasurementsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _pantLengthCtrl;
  late final TextEditingController _elasticCtrl;
  late final TextEditingController _notesCtrl;
  late bool _saveAsStandard;

  final List<_CustomFieldItem> _customFields = [];
  final Map<String, String> _fieldNotes = {};

  @override
  void initState() {
    super.initState();
    _pantLengthCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(widget.initialBottom.pantLength),
    );
    _elasticCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(widget.initialBottom.elasticMeasurement),
    );
    _notesCtrl = TextEditingController();
    _saveAsStandard = widget.saveAsStandard;
    _fieldNotes.addAll(widget.initialBottom.fieldNotes);
    for (final cf in widget.initialBottom.customFields) {
      _customFields.add(
        _CustomFieldItem(
          label: cf.label,
          controller: TextEditingController(
            text: AppFormatters.cleanNumber(cf.value),
          ),
          note: cf.note,
        ),
      );
    }
  }

  @override
  void dispose() {
    _pantLengthCtrl.dispose();
    _elasticCtrl.dispose();
    _notesCtrl.dispose();
    for (final cf in _customFields) {
      cf.controller.dispose();
    }
    super.dispose();
  }

  Future<void> _addCustomField() async {
    final result = await showDialog<CustomMeasurementField>(
      context: context,
      builder: (_) => const _AddCustomBottomFieldDialog(),
    );

    if (result != null) {
      setState(() {
        _customFields.add(
          _CustomFieldItem(
            label: result.label,
            controller: TextEditingController(
              text: AppFormatters.cleanNumber(result.value),
            ),
            note: result.note,
          ),
        );
      });
    }
  }

  void _saveAll() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final bottom = BottomMeasurements(
      pantLength: double.tryParse(_pantLengthCtrl.text.trim()) ?? 0,
      elasticMeasurement: double.tryParse(_elasticCtrl.text.trim()) ?? 0,
      customFields: [
        for (final cf in _customFields)
          CustomMeasurementField(
            label: cf.label,
            value: double.tryParse(cf.controller.text.trim()) ?? 0,
            note: cf.note,
          ),
      ],
      fieldNotes: Map.from(_fieldNotes),
    );

    final record = AtelierScope.read(context)
        .measurementService
        .saveMeasurementRecord(
          customerId: widget.customer.customerId,
          trialTopSize: widget.trialTopSize,
          trialBottomSize: widget.trialBottomSize,
          topMeasurements: widget.topMeasurements,
          bottomMeasurements: bottom,
          notes: _notesCtrl.text,
          isStandard: _saveAsStandard,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved ${record.recordId} (${record.label}) for ${widget.customer.name}.',
        ),
      ),
    );

    Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: 'Bottom Measurements',
        subtitle:
            '${widget.customer.name} • Bottom Size ${widget.trialBottomSize} (Inches)',
      ),
      body: ResponsivePageBody(
        maxWidth: 740,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    AtelierCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          StatusBadge.highlight(
                            'Bottom ${widget.trialBottomSize}',
                          ),
                          const SizedBox(width: 8),
                          StatusBadge.neutral('Top ${widget.trialTopSize} Ready'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Standard Bottom Measurements',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    MeasurementField(
                      label: 'Pant Length',
                      controller: _pantLengthCtrl,
                      requiredField: true,
                      note: _fieldNotes['pantLength'],
                      onNoteChanged: (n) => _fieldNotes['pantLength'] = n,
                    ),
                    const SizedBox(height: 10),
                    MeasurementField(
                      label: 'Elastic Measurement',
                      controller: _elasticCtrl,
                      requiredField: true,
                      note: _fieldNotes['elasticMeasurement'],
                      onNoteChanged: (n) =>
                          _fieldNotes['elasticMeasurement'] = n,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Additional Configurable Fields',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SecondaryButton(
                          label: 'Add Field',
                          icon: Icons.add_rounded,
                          height: 38,
                          onPressed: _addCustomField,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_customFields.isEmpty)
                      const AtelierCard(
                        child: Text(
                          'Optional fields like Thigh, Hip, or Ankle Opening can be added above.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.mutedCharcoal,
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < _customFields.length; i++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: MeasurementField(
                                label: _customFields[i].label,
                                controller: _customFields[i].controller,
                                note: _customFields[i].note,
                                onNoteChanged: (n) =>
                                    _customFields[i].note = n,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove field',
                              onPressed: () {
                                setState(() {
                                  _customFields[i].controller.dispose();
                                  _customFields.removeAt(i);
                                });
                              },
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.crimsonRed,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    const SizedBox(height: 16),
                    AtelierCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _notesCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Overall Measurement Record Notes',
                              hintText:
                                  'Fitting remarks, posture ease, heel allowance...',
                            ),
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              "Save as Customer's Standard Measurements",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            value: _saveAsStandard,
                            activeTrackColor: AppColors.crimsonRed,
                            onChanged: (v) =>
                                setState(() => _saveAsStandard = v),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                    label: 'Save Complete Measurement Profile',
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: _saveAll,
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

class _CustomFieldItem {
  final String label;
  final TextEditingController controller;
  String note;

  _CustomFieldItem({
    required this.label,
    required this.controller,
    this.note = '',
  });
}

class _AddCustomBottomFieldDialog extends StatefulWidget {
  const _AddCustomBottomFieldDialog();

  @override
  State<_AddCustomBottomFieldDialog> createState() =>
      _AddCustomBottomFieldDialogState();
}

class _AddCustomBottomFieldDialogState
    extends State<_AddCustomBottomFieldDialog> {
  final _dialogKey = GlobalKey<FormState>();
  final _labelCtrl = TextEditingController();
  final _valueCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _labelCtrl.dispose();
    _valueCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Bottom Measurement Field'),
      content: Form(
        key: _dialogKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _labelCtrl,
              decoration: const InputDecoration(
                labelText: 'Field Label *',
                hintText: 'e.g. Thigh, Hip, Knee, Flare',
              ),
              validator: (v) =>
                  AppValidators.requiredText(v, fieldName: 'Label'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _valueCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Measurement (in) *',
                hintText: 'e.g. 22.5',
              ),
              validator: (v) =>
                  AppValidators.requiredMeasurement(v, label: 'Measurement'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteCtrl,
              decoration: const InputDecoration(labelText: 'Note (Optional)'),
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
            if (_dialogKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(
                CustomMeasurementField(
                  label: _labelCtrl.text.trim(),
                  value: double.parse(_valueCtrl.text.trim()),
                  note: _noteCtrl.text.trim(),
                ),
              );
            }
          },
          child: const Text('Add Field'),
        ),
      ],
    );
  }
}
