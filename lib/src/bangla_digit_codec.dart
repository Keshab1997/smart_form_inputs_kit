import 'package:flutter/services.dart';

/// Pure-Dart digit normalizer & numeric parser supporting English (`0-9`),
/// Bengali (`০-৯`), and Devanagari (`०-९`) numerals.
class BanglaDigitCodec {
  const BanglaDigitCodec._();

  static const int _banglaZero = 0x09E6; // ০
  static const int _banglaNine = 0x09EF; // ৯
  static const int _devanagariZero = 0x0966; // ०
  static const int _devanagariNine = 0x096F; // ९
  static const int _asciiZero = 0x30; // 0
  static const int _asciiNine = 0x39; // 9

  /// Converts Bengali (`০-৯`) and Devanagari (`०-९`) digits in [input] to ASCII `0-9`.
  static String toAsciiDigits(String input) {
    if (input.isEmpty) return input;
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= _banglaZero && rune <= _banglaNine) {
        buffer.writeCharCode(_asciiZero + (rune - _banglaZero));
      } else if (rune >= _devanagariZero && rune <= _devanagariNine) {
        buffer.writeCharCode(_asciiZero + (rune - _devanagariZero));
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  /// Converts ASCII `0-9` digits in [input] to Bengali `০-৯`.
  static String toBanglaDigits(String input) {
    if (input.isEmpty) return input;
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= _asciiZero && rune <= _asciiNine) {
        buffer.writeCharCode(_banglaZero + (rune - _asciiZero));
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  /// Strips currency symbols (`₹`, `৳`, `$`), commas, and whitespace, converts
  /// localized digits to ASCII, and parses a `double` (or `null` if invalid).
  static double? tryParseDouble(String? raw) {
    if (raw == null) return null;
    final ascii =
        toAsciiDigits(raw).replaceAll(RegExp(r'[₹৳$,\s\u00A0]'), '').trim();
    if (ascii.isEmpty) return null;
    return double.tryParse(ascii);
  }

  /// Parses an `int` after normalizing localized digits and grouping commas.
  static int? tryParseInt(String? raw) {
    if (raw == null) return null;
    final ascii =
        toAsciiDigits(raw).replaceAll(RegExp(r'[₹৳$,\s\u00A0]'), '').trim();
    if (ascii.isEmpty) return null;
    return int.tryParse(ascii);
  }

  /// Normalizes Indian (`+91` / `098...` -> 10 digits) and Bangladesh
  /// (`+8801...` -> 11 digits `01...`) mobile numbers into clean ASCII digits.
  static String cleanPhoneNumber(String? raw) {
    if (raw == null) return '';
    final ascii =
        toAsciiDigits(raw).replaceAll(RegExp(r'[\s\-().]'), '').trim();
    if (ascii.startsWith('+91') && ascii.length == 13) {
      return ascii.substring(3);
    }
    if (ascii.startsWith('91') && ascii.length == 12) {
      return ascii.substring(2);
    }
    if (ascii.startsWith('+880') && ascii.length == 14) {
      return '0${ascii.substring(4)}';
    }
    if (ascii.startsWith('880') && ascii.length == 13) {
      return '0${ascii.substring(3)}';
    }
    if (ascii.length == 11 &&
        ascii.startsWith('0') &&
        !ascii.startsWith('01')) {
      // Indian STD-prefixed mobile like 09876543210 -> 9876543210
      return ascii.substring(1);
    }
    return ascii;
  }

  /// Formats a numeric amount cleanly without trailing `.00` when integer.
  static String formatCompactAmount(
    double value, {
    bool banglaDigits = false,
    int maxDecimals = 2,
  }) {
    final isWhole = (value - value.truncateToDouble()).abs() < 1e-9;
    final raw = isWhole
        ? value.round().toString()
        : value
            .toStringAsFixed(maxDecimals)
            .replaceFirst(RegExp(r'0+$'), '')
            .replaceFirst(RegExp(r'\.$'), '');
    return banglaDigits ? toBanglaDigits(raw) : raw;
  }
}

/// Allows typing both English (`0-9`) and Bengali (`০-৯`) digits smoothly
/// while blocking non-numeric noise and enforcing decimal precision.
class BanglaSafeNumberInputFormatter extends TextInputFormatter {
  const BanglaSafeNumberInputFormatter({
    this.allowDecimal = true,
    this.allowNegative = false,
    this.maxDecimalDigits = 2,
    this.normalizeToAscii = false,
  });

  final bool allowDecimal;
  final bool allowNegative;
  final int maxDecimalDigits;
  final bool normalizeToAscii;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final candidate = normalizeToAscii
        ? BanglaDigitCodec.toAsciiDigits(newValue.text)
        : newValue.text;
    final asciiCheck = BanglaDigitCodec.toAsciiDigits(candidate);

    final pattern = _buildPattern();
    if (!pattern.hasMatch(asciiCheck)) {
      return oldValue;
    }

    if (candidate == newValue.text) {
      return newValue;
    }

    return TextEditingValue(
      text: candidate,
      selection: TextSelection.collapsed(
        offset: newValue.selection.end.clamp(0, candidate.length),
      ),
    );
  }

  RegExp _buildPattern() {
    final sign = allowNegative ? '-?' : '';
    if (!allowDecimal || maxDecimalDigits <= 0) {
      return RegExp('^$sign\\d*\$');
    }
    return RegExp('^$sign\\d*(\\.\\d{0,$maxDecimalDigits})?\$');
  }
}
