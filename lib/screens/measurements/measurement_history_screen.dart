import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/measurement_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/measurement_chrome.dart';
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

    return MeasurementScaffold(
      title: 'Measurement History',
      subtitle: 'Customer: ${widget.customer.customerId} • ${widget.customer.name}',
      headerAction: records.length >= 2
          ? MeasurementOutlinePillButton(
              label: 'Compare',
              icon: Icons.compare_arrows_rounded,
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => MeasurementComparisonSheet(
                  customer: widget.customer,
                  records: records,
                ),
              ),
            )
          : null,
      body: records.isEmpty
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
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
              itemCount: records.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                if (index == 0) {
                  final latest = records.first;
                  return Column(
                    children: [
                      MeasurementSummaryBanner(
                        badgeText: '${records.length} Saved',
                        badgeIcon: Icons.history_rounded,
                        metric1Icon: Icons.straighten_rounded,
                        metric1Text: 'Top ${latest.trialTopSize}',
                        metric2Icon: Icons.layers_outlined,
                        metric2Text: 'Unit: Inches (in)',
                      ),
                      const SizedBox(height: 16),
                      MeasurementSectionHeader(
                        title:
                            '${records.length} Preserved Record${records.length == 1 ? '' : 's'}',
                        icon: Icons.timeline_rounded,
                        trailing: MeasurementOutlinePillButton(
                          label: 'New Update',
                          icon: Icons.add_rounded,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TrialSizeSelectionScreen(
                                customer: widget.customer,
                              ),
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

                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    onTap: () => setState(() {
                      _expandedRecordId = isExpanded ? '' : record.id;
                    }),
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFEEE7F8)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D5B17C2),
                            blurRadius: 16,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: record.isStandard
                                      ? const Color(0xFFF3EBFE)
                                      : const Color(0xFFFAF8FE),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  record.isStandard
                                      ? Icons.verified_outlined
                                      : Icons.straighten_rounded,
                                  size: 17,
                                  color: record.isStandard
                                      ? AppColors.royalPurple
                                      : AppColors.mutedCharcoal,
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
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.obsidianDark,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        StatusBadge.neutral(record.recordId),
                                        StatusBadge.neutral(
                                          'Top ${record.trialTopSize} / Bottom ${record.trialBottomSize}',
                                        ),
                                        if (record.isStandard)
                                          StatusBadge.highlight(
                                            'Current Standard',
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: AppColors.mutedCharcoal,
                              ),
                            ],
                          ),
                          if (record.notes.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              record.notes,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.subtleText,
                              ),
                            ),
                          ],
                          if (isExpanded) ...[
                            const SizedBox(height: 12),
                            const Divider(
                              height: 1,
                              color: Color(0xFFF3EEFA),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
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
                    ),
                  ),
                );
              },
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
        color: const Color(0xFFF5EFFD),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFEBE1FB)),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.obsidianDark,
        ),
      ),
    );
  }
}
