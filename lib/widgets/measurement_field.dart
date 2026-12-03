import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

/// Decimal measurement input field with unit suffix, ruler icon, and optional field note.
class MeasurementField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? note;
  final ValueChanged<String>? onNoteChanged;
  final ValueChanged<String>? onChanged;
  final String unit;
  final bool requiredField;

  const MeasurementField({
    super.key,
    required this.label,
    required this.controller,
    this.note,
    this.onNoteChanged,
    this.onChanged,
    this.unit = AppConstants.measurementUnit,
    this.requiredField = false,
  });

  @override
  State<MeasurementField> createState() => _MeasurementFieldState();
}

class _MeasurementFieldState extends State<MeasurementField> {
  bool _showNote = false;
  late TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _showNote = (widget.note ?? '').isNotEmpty;
    _noteController = TextEditingController(text: widget.note ?? '');
  }

  @override
  void didUpdateWidget(covariant MeasurementField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.note != oldWidget.note && widget.note != _noteController.text) {
      _noteController.text = widget.note ?? '';
      if ((widget.note ?? '').isNotEmpty) {
        _showNote = true;
      }
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warmGreige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.softIvory,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.straighten_rounded,
                  size: 16,
                  color: AppColors.charcoalBlack,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoalBlack,
                  ),
                ),
              ),
              SizedBox(
                width: 96,
                child: TextFormField(
                  controller: widget.controller,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoalBlack,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    suffixText: ' ${widget.unit}',
                    suffixStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.subtleText,
                    ),
                    filled: true,
                    fillColor: AppColors.softSurface,
                  ),
                  validator: widget.requiredField
                      ? (v) =>
                          AppValidators.requiredMeasurement(v, label: widget.label)
                      : AppValidators.optionalMeasurement,
                  onChanged: widget.onChanged,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.edit_outlined,
                size: 16,
                color: AppColors.subtleText,
              ),
              if (widget.onNoteChanged != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Add note',
                  onPressed: () => setState(() => _showNote = !_showNote),
                  icon: Icon(
                    _showNote
                        ? Icons.sticky_note_2_rounded
                        : Icons.sticky_note_2_outlined,
                    size: 18,
                    color: _showNote
                        ? AppColors.crimsonRed
                        : AppColors.subtleText,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
          if (_showNote && widget.onNoteChanged != null) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: _noteController,
              style: const TextStyle(fontSize: 12.5),
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'Optional fitting note...',
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
              onChanged: widget.onNoteChanged,
            ),
          ],
        ],
      ),
    );
  }
}

