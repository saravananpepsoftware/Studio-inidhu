import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Reusable confirmation modal styled to match the atelier design system.
class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.isDestructive = false,
  });

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDestructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.warmGreige),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.charcoalBlack,
        ),
      ),
      content: Text(
        message,
        style: const TextStyle(
          fontSize: 14,
          height: 1.45,
          color: AppColors.mutedCharcoal,
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(88, 42),
          ),
          child: Text(cancelLabel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isDestructive ? AppColors.crimsonRed : AppColors.charcoalBlack,
            foregroundColor: Colors.white,
            minimumSize: const Size(96, 42),
          ),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

/// Reusable single-field modal input dialog that safely owns & disposes its controller.
class SingleValueInputDialog extends StatefulWidget {
  final String title;
  final String labelText;
  final String initialValue;
  final String? suffixText;
  final String confirmLabel;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const SingleValueInputDialog({
    super.key,
    required this.title,
    required this.labelText,
    this.initialValue = '',
    this.suffixText,
    this.confirmLabel = 'Save',
    this.keyboardType = const TextInputType.numberWithOptions(decimal: true),
    this.validator,
  });

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String labelText,
    String initialValue = '',
    String? suffixText,
    String confirmLabel = 'Save',
    TextInputType keyboardType =
        const TextInputType.numberWithOptions(decimal: true),
    String? Function(String?)? validator,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => SingleValueInputDialog(
        title: title,
        labelText: labelText,
        initialValue: initialValue,
        suffixText: suffixText,
        confirmLabel: confirmLabel,
        keyboardType: keyboardType,
        validator: validator,
      ),
    );
  }

  @override
  State<SingleValueInputDialog> createState() => _SingleValueInputDialogState();
}

class _SingleValueInputDialogState extends State<SingleValueInputDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _ctrl,
          keyboardType: widget.keyboardType,
          decoration: InputDecoration(
            labelText: widget.labelText,
            suffixText: widget.suffixText,
          ),
          validator: widget.validator,
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(_ctrl.text.trim());
            }
          },
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
