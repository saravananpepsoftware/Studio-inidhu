import 'package:flutter/services.dart';

/// Reusable form validators and input formatters for customer, measurement, fabric, and order forms.
class AppValidators {
  AppValidators._();

  /// Restricts phone number inputs strictly to digits and at most 10 characters.
  static final List<TextInputFormatter> phoneInputFormatters = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(10),
  ];

  static String? requiredText(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? customerId(String? value, {bool Function(String)? isDuplicate}) {
    if (value == null || value.trim().isEmpty) {
      return 'Customer ID is required';
    }
    final cleaned = value.trim().toUpperCase();
    final pattern = RegExp(r'^CUS-\d{3,}$');
    if (!pattern.hasMatch(cleaned)) {
      return 'Use format CUS-001';
    }
    if (isDuplicate != null && isDuplicate(cleaned)) {
      return 'Customer ID already exists';
    }
    return null;
  }

  static String? requiredPhone(String? value, {String label = 'Contact number'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return optionalPhone(value, label: label);
  }

  static String? optionalPhone(String? value, {String label = 'Contact number'}) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length != 10) {
      return 'Enter a valid 10-digit $label';
    }
    return null;
  }

  static String? positiveNumber(String? value, {String label = 'Value', bool allowZero = false}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return 'Enter a valid number';
    }
    if (allowZero ? parsed < 0 : parsed <= 0) {
      return allowZero ? '$label cannot be negative' : '$label must be greater than 0';
    }
    return null;
  }

  static String? optionalMeasurement(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0 || parsed > 150) {
      return 'Invalid measurement';
    }
    return null;
  }

  static String? requiredMeasurement(String? value, {String label = 'Measurement'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0 || parsed > 150) {
      return 'Enter valid $label (0.1 - 150)';
    }
    return null;
  }

  static String? positiveInteger(String? value, {String label = 'Quantity'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return '$label must be at least 1';
    }
    return null;
  }
}

