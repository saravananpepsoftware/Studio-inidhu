import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';

/// Decimal measurement input row styled with a soft lavender icon badge,
/// `- value in +` pill stepper, inline decimal editor, and edit/note toggle.
class MeasurementField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? note;
  final ValueChanged<String>? onNoteChanged;
  final ValueChanged<String>? onChanged;
  final String unit;
  final bool requiredField;
  final bool groupedRow;
  final IconData? icon;

  const MeasurementField({
    super.key,
    required this.label,
    required this.controller,
    this.note,
    this.onNoteChanged,
    this.onChanged,
    this.unit = AppConstants.measurementUnit,
    this.requiredField = false,
    this.groupedRow = false,
    this.icon,
  });

  @override
  State<MeasurementField> createState() => _MeasurementFieldState();
}

class _MeasurementFieldState extends State<MeasurementField> {
  bool _showNote = false;
  late TextEditingController _noteController;
  final FocusNode _valueFocusNode = FocusNode();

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
    _valueFocusNode.dispose();
    super.dispose();
  }

  void _stepValue(double delta) {
    final current = double.tryParse(widget.controller.text.trim()) ?? 0;
    final next = ((current + delta).clamp(0.0, 999.0) * 100).round() / 100;
    final formatted = AppFormatters.cleanNumber(next);
    widget.controller.text = formatted;
    widget.controller.selection = TextSelection.collapsed(
      offset: formatted.length,
    );
    widget.onChanged?.call(formatted);
  }

  IconData _resolveIcon() {
    if (widget.icon != null) return widget.icon!;
    final lower = widget.label.toLowerCase();
    if (lower.contains('chest') || lower.contains('bust')) {
      return Icons.accessibility_new_rounded;
    }
    if (lower.contains('waist') || lower.contains('hip') || lower.contains('seat')) {
      return Icons.straighten_rounded;
    }
    if (lower.contains('shoulder')) {
      return Icons.checkroom_outlined;
    }
    if (lower.contains('sleeve') || lower.contains('arm')) {
      return Icons.dry_cleaning_outlined;
    }
    if (lower.contains('neck') || lower.contains('collar')) {
      return Icons.radio_button_unchecked_rounded;
    }
    if (lower.contains('pant') || lower.contains('elastic') || lower.contains('length')) {
      return Icons.height_rounded;
    }
    return Icons.straighten_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final hasNote = _noteController.text.trim().isNotEmpty;
    final content = Padding(
      padding: EdgeInsets.symmetric(
        vertical: widget.groupedRow ? 10 : 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F1FE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _resolveIcon(),
                  size: 17,
                  color: AppColors.royalPurple,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.obsidianDark,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Lavender pill stepper: [ -  value in  + ]
              Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5EFFD),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFEBE1FB)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StepperTapButton(
                      icon: Icons.remove_rounded,
                      tooltip: 'Decrease ${widget.label}',
                      onTap: () => _stepValue(-0.5),
                    ),
                    SizedBox(
                      width: 60,
                      child: TextFormField(
                        focusNode: _valueFocusNode,
                        controller: widget.controller,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}'),
                          ),
                        ],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.obsidianDark,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 6,
                          ),
                          suffixText: ' ${widget.unit}',
                          suffixStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.subtleText,
                          ),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                        ),
                        validator: widget.requiredField
                            ? (v) => AppValidators.requiredMeasurement(
                                  v,
                                  label: widget.label,
                                )
                            : AppValidators.optionalMeasurement,
                        onChanged: widget.onChanged,
                      ),
                    ),
                    _StepperTapButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Increase ${widget.label}',
                      onTap: () => _stepValue(0.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Edit / Note square icon button
              Tooltip(
                message: widget.onNoteChanged != null
                    ? 'Add or edit field note'
                    : 'Edit ${widget.label}',
                child: InkWell(
                  onTap: () {
                    if (widget.onNoteChanged != null) {
                      setState(() => _showNote = !_showNote);
                    } else {
                      _valueFocusNode.requestFocus();
                    }
                  },
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: (_showNote || hasNote)
                          ? const Color(0xFFF3EBFE)
                          : const Color(0xFFFAF8FE),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: (_showNote || hasNote)
                            ? AppColors.royalPurple.withValues(alpha: 0.35)
                            : const Color(0xFFEAE3F6),
                      ),
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 15,
                      color: (_showNote || hasNote)
                          ? AppColors.royalPurple
                          : AppColors.mutedCharcoal,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_showNote && widget.onNoteChanged != null) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: _noteController,
              onChanged: widget.onNoteChanged,
              style: const TextStyle(fontSize: 12.5),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Note for ${widget.label} (e.g. ease, fitting remark)...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: AppColors.subtleText,
                ),
                prefixIcon: const Icon(
                  Icons.notes_rounded,
                  size: 16,
                  color: AppColors.royalPurple,
                ),
                filled: true,
                fillColor: const Color(0xFFFAF8FE),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE9E0F7)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE9E0F7)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.royalPurple,
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (widget.groupedRow) {
      return content;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
      child: content,
    );
  }
}

class _StepperTapButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _StepperTapButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 26,
          height: 28,
          child: Icon(
            icon,
            size: 16,
            color: AppColors.royalPurple,
          ),
        ),
      ),
    );
  }
}
