import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/measurement_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/status_badge.dart';

/// Side-by-side comparison sheet between any two measurement history records.
class MeasurementComparisonSheet extends StatefulWidget {
  final CustomerModel customer;
  final List<MeasurementModel> records;

  const MeasurementComparisonSheet({
    super.key,
    required this.customer,
    required this.records,
  });

  @override
  State<MeasurementComparisonSheet> createState() =>
      _MeasurementComparisonSheetState();
}

class _MeasurementComparisonSheetState
    extends State<MeasurementComparisonSheet> {
  late MeasurementModel _previous;
  late MeasurementModel _current;
  bool _changesOnly = false;

  @override
  void initState() {
    super.initState();
    _current = widget.records.first;
    _previous =
        widget.records.length > 1 ? widget.records[1] : widget.records.first;
  }

  @override
  Widget build(BuildContext context) {
    final diffs = AtelierScope.read(context)
        .measurementService
        .compareRecords(_previous, _current)
        .where((d) => !_changesOnly || d.hasChanged)
        .toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollCtrl) {
        return Column(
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
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Compare Measurements • ${widget.customer.name}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FilterChip(
                        label: const Text('Changed Only'),
                        selected: _changesOnly,
                        onSelected: (v) => setState(() => _changesOnly = v),
                        selectedColor: AppColors.crimsonSoft,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<MeasurementModel>(
                          initialValue: _previous,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Previous Record',
                            isDense: true,
                          ),
                          items: [
                            for (final r in widget.records)
                              DropdownMenuItem(
                                value: r,
                                child: Text(
                                  '${r.recordId} (${AppFormatters.date(r.measurementDate)})',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12.5),
                                ),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _previous = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<MeasurementModel>(
                          initialValue: _current,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Current Record',
                            isDense: true,
                          ),
                          items: [
                            for (final r in widget.records)
                              DropdownMenuItem(
                                value: r,
                                child: Text(
                                  '${r.recordId} (${AppFormatters.date(r.measurementDate)})',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12.5),
                                ),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _current = v);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(16),
                itemCount: diffs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, idx) {
                  final d = diffs[idx];
                  final deltaText = !d.hasChanged
                      ? 'No change'
                      : '${d.delta > 0 ? '+' : ''}${AppFormatters.cleanNumber(d.delta)}"';

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: d.hasChanged
                          ? AppColors.softSurface
                          : AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: d.hasChanged
                            ? AppColors.crimsonRed.withValues(alpha: 0.35)
                            : AppColors.warmGreige,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                '${AppFormatters.inches(d.previousValue)}  →  ${AppFormatters.inches(d.currentValue)}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.mutedCharcoal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        d.hasChanged
                            ? StatusBadge.highlight(deltaText)
                            : StatusBadge.neutral(deltaText),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

