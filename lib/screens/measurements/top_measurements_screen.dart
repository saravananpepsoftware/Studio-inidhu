import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/measurement_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/measurement_field.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';
import 'bottom_measurements_screen.dart';

/// Top Measurement form containing all 21 required measurements grouped into 4 sections.
class TopMeasurementsScreen extends StatefulWidget {
  final CustomerModel customer;
  final String trialTopSize;
  final String trialBottomSize;
  final TopMeasurements initialTop;
  final BottomMeasurements initialBottom;

  const TopMeasurementsScreen({
    super.key,
    required this.customer,
    required this.trialTopSize,
    required this.trialBottomSize,
    required this.initialTop,
    required this.initialBottom,
  });

  @override
  State<TopMeasurementsScreen> createState() => _TopMeasurementsScreenState();
}

class _TopMeasurementsScreenState extends State<TopMeasurementsScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _notes = {};
  bool _saveAsStandard = true;

  @override
  void initState() {
    super.initState();
    _loadValues(widget.initialTop);
  }

  void _loadValues(TopMeasurements top) {
    final map = top.toMap();
    for (final spec in TopMeasurements.specs) {
      final text = AppFormatters.cleanNumber(map[spec.key] ?? 0);
      if (_controllers.containsKey(spec.key)) {
        _controllers[spec.key]!.text = text;
      } else {
        _controllers[spec.key] = TextEditingController(text: text);
      }
    }
    _notes
      ..clear()
      ..addAll(top.fieldNotes);
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TopMeasurements _buildTopMeasurements() {
    final values = <String, double>{};
    for (final spec in TopMeasurements.specs) {
      values[spec.key] =
          double.tryParse(_controllers[spec.key]?.text.trim() ?? '') ?? 0;
    }
    return TopMeasurements.fromMap(values, fieldNotes: Map.from(_notes));
  }

  void _resetToTemplate() {
    final template = AtelierScope.read(context)
        .measurementService
        .topTemplateForSize(widget.trialTopSize.split(' ').first);
    setState(() {
      _loadValues(template);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reset fields to ${widget.trialTopSize} template values.'),
      ),
    );
  }

  Future<void> _continueToBottom() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final top = _buildTopMeasurements();

    final saved = await Navigator.of(context).push<MeasurementModel>(
      MaterialPageRoute(
        builder: (_) => BottomMeasurementsScreen(
          customer: widget.customer,
          trialTopSize: widget.trialTopSize,
          trialBottomSize: widget.trialBottomSize,
          topMeasurements: top,
          initialBottom: widget.initialBottom,
          saveAsStandard: _saveAsStandard,
        ),
      ),
    );

    if (saved != null && mounted) {
      Navigator.of(context).pop(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: 'Top Measurements',
        subtitle:
            '${widget.customer.name} • Top Size ${widget.trialTopSize} (Inches)',
        actions: [
          TextButton.icon(
            onPressed: _resetToTemplate,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reset'),
          ),
        ],
      ),
      body: ResponsivePageBody(
        maxWidth: 780,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  children: [
                    AtelierCard(
                      padding: const EdgeInsets.all(14),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          StatusBadge.highlight('Top ${widget.trialTopSize}'),
                          StatusBadge.neutral('Unit: Inches (in)'),
                          const Text(
                            '23 Fields',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.subtleText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final section in TopMeasurements.sections) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, top: 4),
                        child: Text(
                          section,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.charcoalBlack,
                          ),
                        ),
                      ),
                      for (final spec in TopMeasurements.specs
                          .where((s) => s.section == section)) ...[
                        MeasurementField(
                          label: spec.label,
                          controller: _controllers[spec.key]!,
                          note: _notes[spec.key],
                          requiredField: section == 'Body Measurements',
                          onNoteChanged: (n) {
                            if (n.trim().isEmpty) {
                              _notes.remove(spec.key);
                            } else {
                              _notes[spec.key] = n;
                            }
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                      const SizedBox(height: 10),
                    ],
                    AtelierCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          "Save as Customer's Standard Measurements",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Reuses these dimensions automatically on future orders.',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: _saveAsStandard,
                        activeTrackColor: AppColors.crimsonRed,
                        onChanged: (v) => setState(() => _saveAsStandard = v),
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
                  child: Row(
                    children: [
                      SecondaryButton(
                        label: 'Reset',
                        icon: Icons.refresh_rounded,
                        onPressed: _resetToTemplate,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Next: Bottom Measurements',
                          icon: Icons.arrow_forward_rounded,
                          onPressed: _continueToBottom,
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
    );
  }
}
