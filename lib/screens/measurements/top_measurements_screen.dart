import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/measurement_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/measurement_chrome.dart';
import '../../widgets/measurement_field.dart';
import 'bottom_measurements_screen.dart';

/// Top Measurement form containing all required measurements grouped into sections.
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

  IconData _sectionIcon(String section) {
    final lower = section.toLowerCase();
    if (lower.contains('body')) return Icons.checkroom_outlined;
    if (lower.contains('sleeve')) return Icons.dry_cleaning_outlined;
    if (lower.contains('neck') || lower.contains('garment')) {
      return Icons.design_services_outlined;
    }
    return Icons.straighten_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: MeasurementScaffold(
        title: 'Top Measurements',
        subtitle:
            'Customer: ${widget.customer.customerId} • ${widget.customer.name}',
        headerAction: MeasurementOutlinePillButton(
          label: 'Reset',
          icon: Icons.refresh_rounded,
          onPressed: _resetToTemplate,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          children: [
            MeasurementSummaryBanner(
              badgeText: 'Top ${widget.trialTopSize}',
              badgeIcon: Icons.checkroom_rounded,
              badgeActive: true,
              secondaryBadgeText: 'Bottom ${widget.trialBottomSize}',
              secondaryBadgeIcon: Icons.height_rounded,
              secondaryBadgeActive: false,
              onSecondaryBadgeTap: _continueToBottom,
            ),
            const SizedBox(height: 18),
            for (final section in TopMeasurements.sections) ...[
              MeasurementSectionHeader(
                title: section,
                icon: _sectionIcon(section),
              ),
              const SizedBox(height: 10),
              MeasurementGroupCard(
                children: [
                  for (final spec in TopMeasurements.specs
                      .where((s) => s.section == section))
                    MeasurementField(
                      label: spec.label,
                      controller: _controllers[spec.key]!,
                      note: _notes[spec.key],
                      requiredField: section == 'Body Measurements',
                      groupedRow: true,
                      onNoteChanged: (n) {
                        if (n.trim().isEmpty) {
                          _notes.remove(spec.key);
                        } else {
                          _notes[spec.key] = n;
                        }
                      },
                    ),
                ],
              ),
              const SizedBox(height: 18),
            ],
            MeasurementGroupCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              children: [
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
                  subtitle: const Text(
                    'Reuses these dimensions automatically on future orders.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.subtleText,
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
          child: Row(
            children: [
              MeasurementOutlinePillButton(
                label: 'Reset',
                icon: Icons.refresh_rounded,
                onPressed: _resetToTemplate,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MeasurementPrimaryPillButton(
                  label: 'Next: Bottom Measurements',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _continueToBottom,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
