import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/measurement_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';
import 'measurement_comparison_sheet.dart';
import 'trial_size_selection_screen.dart';

/// Displays chronological versioned measurement history timeline for a customer,
/// allowing staff to inspect any historical snapshot or compare two records.
class MeasurementHistoryScreen extends StatefulWidget {
  final CustomerModel customer;

  const MeasurementHistoryScreen({super.key, required this.customer});

  @override
  State<MeasurementHistoryScreen> createState() =>
      _MeasurementHistoryScreenState();
}

class _MeasurementHistoryScreenState extends State<MeasurementHistoryScreen> {
  String? _expandedRecordId;

  @override
  Widget build(BuildContext context) {
    final records = AtelierScope.of(context)
        .measurementService
        .recordsForCustomer(widget.customer.customerId);

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: 'Measurement History',
        subtitle: '${widget.customer.customerId} • ${widget.customer.name}',
        actions: [
          if (records.length >= 2)
            TextButton.icon(
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => MeasurementComparisonSheet(
                  customer: widget.customer,
                  records: records,
                ),
              ),
              icon: const Icon(Icons.compare_arrows_rounded, size: 18),
              label: const Text('Compare'),
            ),
        ],
      ),
      body: ResponsivePageBody(
        maxWidth: 780,
        child: records.isEmpty
            ? EmptyState(
                icon: Icons.straighten_rounded,
                title: 'No measurement history yet',
                message:
                    'Record initial measurements to start tracking fit changes over time.',
                actionLabel: 'Add Measurement',
                onAction: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        TrialSizeSelectionScreen(customer: widget.customer),
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                itemCount: records.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, index) {
                  if (index == 0) {
                    return Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${records.length} Preserved Record${records.length == 1 ? '' : 's'}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SecondaryButton(
                          label: 'New Update',
                          icon: Icons.add_rounded,
                          height: 40,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TrialSizeSelectionScreen(
                                customer: widget.customer,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final record = records[index - 1];
                  final isExpanded = _expandedRecordId == record.id ||
                      (_expandedRecordId == null && index == 1);
                  final topMap = record.topMeasurements.toMap();

                  return AtelierCard(
                    onTap: () => setState(() {
                      _expandedRecordId = isExpanded ? '' : record.id;
                    }),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: record.isStandard
                                    ? AppColors.crimsonRed
                                    : AppColors.charcoalBlack,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${AppFormatters.date(record.measurementDate)} – ${record.label}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      StatusBadge.neutral(record.recordId),
                                      StatusBadge.neutral(
                                        'Top ${record.trialTopSize} / Bottom ${record.trialBottomSize}',
                                      ),
                                      if (record.isStandard)
                                        StatusBadge.highlight('Current Standard'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                            ),
                          ],
                        ),
                        if (record.notes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            record.notes,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.mutedCharcoal,
                            ),
                          ),
                        ],
                        if (isExpanded) ...[
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              for (final spec in TopMeasurements.specs)
                                _MetricPill(
                                  label: spec.label,
                                  value: AppFormatters.inches(
                                    topMap[spec.key] ?? 0,
                                  ),
                                ),
                              _MetricPill(
                                label: 'Pant Length',
                                value: AppFormatters.inches(
                                  record.bottomMeasurements.pantLength,
                                ),
                              ),
                              _MetricPill(
                                label: 'Elastic',
                                value: AppFormatters.inches(
                                  record.bottomMeasurements.elasticMeasurement,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  final String label;
  final String value;

  const _MetricPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.softIvory,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.warmGreige),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.charcoalBlack,
        ),
      ),
    );
  }
}

