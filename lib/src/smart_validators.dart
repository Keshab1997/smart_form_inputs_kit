import 'package:flutter/widgets.dart';

import 'bangla_digit_codec.dart';
import 'form_input_strings.dart';

/// Stateless, composable form field validators supporting both English and
/// Bengali numerals.
class SmartValidators {
  const SmartValidators._();

  static final RegExp _indiaMobileRe = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _bangladeshMobileRe = RegExp(r'^01[3-9]\d{8}$');
  static final RegExp _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[a-zA-Z]{2,}$');
  static final RegExp _upiRe =
      RegExp(r'^[a-zA-Z0-9._\-]{2,256}@[a-zA-Z]{2,64}$');

  /// Runs [validators] in order and returns the first non-null error.
  static FormFieldValidator<String> compose(
    List<FormFieldValidator<String>> validators,
  ) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }

  /// Ensures the field is non-empty after trimming whitespace.
  static FormFieldValidator<String> requiredField({
    FormInputStrings strings = const FormInputStrings.en(),
    String? message,
  }) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return message ?? strings.requiredError;
      }
      return null;
    };
  }

  /// Validates positive (or bounded) currency/decimal amounts, accepting both
  /// `'500'` and `'৫০০'`.
  static FormFieldValidator<String> positiveAmount({
    FormInputStrings strings = const FormInputStrings.en(),
    bool required = true,
    bool allowZero = false,
    double? min,
    double? max,
    bool banglaErrorDigits = false,
  }) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return required ? strings.requiredError : null;
      }
      final parsed = BanglaDigitCodec.tryParseDouble(value);
      if (parsed == null || parsed.isNaN || parsed.isInfinite) {
        return strings.invalidAmountError;
      }
      if (allowZero ? parsed < 0 : parsed <= 0) {
        return strings.positiveAmountError;
      }
      if (min != null && parsed < min) {
        final formattedMin = BanglaDigitCodec.formatCompactAmount(
          min,
          banglaDigits: banglaErrorDigits,
        );
        return '${strings.minAmountErrorPrefix}$formattedMin';
      }
      if (max != null && parsed > max) {
        final formattedMax = BanglaDigitCodec.formatCompactAmount(
          max,
          banglaDigits: banglaErrorDigits,
        );
        return '${strings.maxAmountErrorPrefix}$formattedMax';
      }
      return null;
    };
  }

  /// Validates integer inputs within optional [min] and [max] bounds.
  static FormFieldValidator<String> integerRange({
    FormInputStrings strings = const FormInputStrings.en(),
    bool required = true,
    int? min,
    int? max,
    bool banglaErrorDigits = false,
  }) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return required ? strings.requiredError : null;
      }
      final parsed = BanglaDigitCodec.tryParseInt(value);
      if (parsed == null) {
        return strings.invalidIntegerError;
      }
      if (min != null && parsed < min) {
        final minLabel = banglaErrorDigits
            ? BanglaDigitCodec.toBanglaDigits(min.toString())
            : min.toString();
        return '${strings.minAmountErrorPrefix}$minLabel';
      }
      if (max != null && parsed > max) {
        final maxLabel = banglaErrorDigits
            ? BanglaDigitCodec.toBanglaDigits(max.toString())
            : max.toString();
        return '${strings.maxAmountErrorPrefix}$maxLabel';
      }
      return null;
    };
  }

  /// Validates Indian 10-digit (`9876543210`) and/or Bangladesh 11-digit
  /// (`01712345678`) mobile numbers, including Bengali digits and `+91`/`+880`.
  static FormFieldValidator<String> phoneInBd({
    FormInputStrings strings = const FormInputStrings.en(),
    bool required = true,
    bool allowIndia = true,
    bool allowBangladesh = true,
  }) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return required ? strings.requiredError : null;
      }
      final cleaned = BanglaDigitCodec.cleanPhoneNumber(value);
      final validIn = allowIndia && _indiaMobileRe.hasMatch(cleaned);
      final validBd = allowBangladesh && _bangladeshMobileRe.hasMatch(cleaned);
      if (!validIn && !validBd) {
        return strings.invalidPhoneError;
      }
      return null;
    };
  }

  /// Validates standard email addresses.
  static FormFieldValidator<String> email({
    FormInputStrings strings = const FormInputStrings.en(),
    bool required = true,
  }) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return required ? strings.requiredError : null;
      }
      if (!_emailRe.hasMatch(value.trim())) {
        return strings.invalidEmailError;
      }
      return null;
    };
  }

  /// Validates Indian NPCI UPI Virtual Payment Addresses (`user@bank`).
  static FormFieldValidator<String> upiId({
    FormInputStrings strings = const FormInputStrings.en(),
    bool required = true,
  }) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return required ? strings.requiredError : null;
      }
      if (!_upiRe.hasMatch(value.trim())) {
        return strings.invalidUpiError;
      }
      return null;
    };
  }
}
