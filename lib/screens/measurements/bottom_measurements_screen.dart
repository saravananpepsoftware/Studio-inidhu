import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/measurement_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/measurement_chrome.dart';
import '../../widgets/measurement_field.dart';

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
    return Form(
      key: _formKey,
      child: MeasurementScaffold(
        title: 'Bottom Measurements',
        subtitle:
            'Customer: ${widget.customer.customerId} • ${widget.customer.name}',
        headerAction: MeasurementOutlinePillButton(
          label: 'Add Field',
          icon: Icons.add_rounded,
          onPressed: _addCustomField,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          children: [
            MeasurementSummaryBanner(
              badgeText: 'Top ${widget.trialTopSize}',
              badgeIcon: Icons.checkroom_rounded,
              badgeActive: false,
              onBadgeTap: () => Navigator.of(context).pop(),
              secondaryBadgeText: 'Bottom ${widget.trialBottomSize}',
              secondaryBadgeIcon: Icons.height_rounded,
              secondaryBadgeActive: true,
            ),
            const SizedBox(height: 18),
            const MeasurementSectionHeader(
              title: 'Standard Bottom Measurements',
              icon: Icons.height_rounded,
            ),
            const SizedBox(height: 10),
            MeasurementGroupCard(
              children: [
                MeasurementField(
                  label: 'Pant Length',
                  controller: _pantLengthCtrl,
                  requiredField: true,
                  groupedRow: true,
                  note: _fieldNotes['pantLength'],
                  onNoteChanged: (n) => _fieldNotes['pantLength'] = n,
                ),
                MeasurementField(
                  label: 'Elastic Measurement',
                  controller: _elasticCtrl,
                  requiredField: true,
                  groupedRow: true,
                  note: _fieldNotes['elasticMeasurement'],
                  onNoteChanged: (n) => _fieldNotes['elasticMeasurement'] = n,
                ),
              ],
            ),
            const SizedBox(height: 18),
            MeasurementSectionHeader(
              title: 'Additional Configurable Fields',
              icon: Icons.tune_rounded,
              trailing: MeasurementOutlinePillButton(
                label: 'Add Field',
                icon: Icons.add_rounded,
                onPressed: _addCustomField,
              ),
            ),
            const SizedBox(height: 10),
            if (_customFields.isEmpty)
              const MeasurementGroupCard(
                padding: EdgeInsets.all(16),
                children: [
                  Text(
                    'Optional fields like Thigh, Hip, or Ankle Opening can be added using Add Field.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.subtleText,
                    ),
                  ),
                ],
              )
            else
              MeasurementGroupCard(
                children: [
                  for (var i = 0; i < _customFields.length; i++)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: MeasurementField(
                            label: _customFields[i].label,
                            controller: _customFields[i].controller,
                            groupedRow: true,
                            note: _customFields[i].note,
                            onNoteChanged: (n) => _customFields[i].note = n,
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
                            size: 19,
                            color: AppColors.errorRed,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            const SizedBox(height: 18),
            MeasurementGroupCard(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
              children: [
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Overall Measurement Record Notes',
                    hintText: 'Fitting remarks, posture ease, heel allowance...',
                    filled: true,
                    fillColor: const Color(0xFFFAF8FE),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE9E0F7)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE9E0F7)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.royalPurple,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    "Save as Customer's Standard Measurements",
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.obsidianDark,
                    ),
                  ),
                  value: _saveAsStandard,
                  activeTrackColor: AppColors.royalPurple,
                  onChanged: (v) => setState(() => _saveAsStandard = v),
                ),
              ],
            ),
          ],
        ),
        bottomBar: MeasurementBottomBar(
          child: MeasurementPrimaryPillButton(
            label: 'Save Complete Measurement Profile',
            icon: Icons.check_circle_outline_rounded,
            onPressed: _saveAll,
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _labelCtrl,
                decoration: const InputDecoration(
                  labelText: 'Field Label *',
                  hintText: 'e.g. Thigh, Hip, Ankle Opening',
                ),
                validator: (v) =>
                    AppValidators.requiredText(v, fieldName: 'Field label'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _valueCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Measurement (in) *',
                  hintText: 'e.g. 14.5',
                ),
                validator: (v) =>
                    AppValidators.requiredMeasurement(v, label: 'Measurement'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'e.g. Comfort fit around ankle',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!(_dialogKey.currentState?.validate() ?? false)) return;
            Navigator.of(context).pop(
              CustomMeasurementField(
                label: _labelCtrl.text.trim(),
                value: double.parse(_valueCtrl.text.trim()),
                note: _noteCtrl.text.trim(),
              ),
            );
          },
          child: const Text('Add Field'),
        ),
      ],
    );
  }
}
