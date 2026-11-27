import 'package:flutter/foundation.dart';

/// Localized labels and validation error messages for [smart_form_inputs_kit].
@immutable
class FormInputStrings {
  const FormInputStrings({
    required this.requiredError,
    required this.invalidAmountError,
    required this.positiveAmountError,
    required this.minAmountErrorPrefix,
    required this.maxAmountErrorPrefix,
    required this.invalidIntegerError,
    required this.invalidPhoneError,
    required this.invalidEmailError,
    required this.invalidUpiError,
    required this.amountLabel,
    required this.amountHint,
    required this.phoneLabel,
    required this.phoneHint,
    required this.clearTooltip,
  });

  const FormInputStrings.en()
      : requiredError = 'This field is required',
        invalidAmountError = 'Enter a valid number',
        positiveAmountError = 'Enter an amount greater than 0',
        minAmountErrorPrefix = 'Minimum allowed is ',
        maxAmountErrorPrefix = 'Maximum allowed is ',
        invalidIntegerError = 'Enter a whole number',
        invalidPhoneError = 'Enter a valid mobile number',
        invalidEmailError = 'Enter a valid email address',
        invalidUpiError = 'Enter a valid UPI ID (e.g. name@upi)',
        amountLabel = 'Amount',
        amountHint = '0.00',
        phoneLabel = 'Mobile Number',
        phoneHint = '9876543210',
        clearTooltip = 'Clear';

  const FormInputStrings.bn()
      : requiredError = 'এই ঘরটি পূরণ করা আবশ্যক',
        invalidAmountError = 'সঠিক সংখ্যা লিখুন (যেমন ৫০০ বা 500)',
        positiveAmountError = '০-এর বেশি পরিমাণ লিখুন',
        minAmountErrorPrefix = 'সর্বনিম্ন অনুমোদিত পরিমাণ: ',
        maxAmountErrorPrefix = 'সর্বোচ্চ অনুমোদিত পরিমাণ: ',
        invalidIntegerError = 'পূর্ণসংখ্যা লিখুন',
        invalidPhoneError = 'সঠিক মোবাইল নম্বর লিখুন',
        invalidEmailError = 'সঠিক ইমেইল ঠিকানা লিখুন',
        invalidUpiError = 'সঠিক UPI আইডি লিখুন (যেমন name@upi)',
        amountLabel = 'পরিমাণ',
        amountHint = '০.০০',
        phoneLabel = 'মোবাইল নম্বর',
        phoneHint = '৯৮৭৬৫৪৩২১০',
        clearTooltip = 'মুছুন';

  factory FormInputStrings.of({required bool isBangla}) =>
      isBangla ? const FormInputStrings.bn() : const FormInputStrings.en();

  final String requiredError;
  final String invalidAmountError;
  final String positiveAmountError;
  final String minAmountErrorPrefix;
  final String maxAmountErrorPrefix;
  final String invalidIntegerError;
  final String invalidPhoneError;
  final String invalidEmailError;
  final String invalidUpiError;
  final String amountLabel;
  final String amountHint;
  final String phoneLabel;
  final String phoneHint;
  final String clearTooltip;
}
