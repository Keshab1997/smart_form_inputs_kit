import 'package:flutter/material.dart';

import 'bangla_digit_codec.dart';
import 'form_input_strings.dart';
import 'smart_validators.dart';

/// Material 3 currency/number form field accepting both `0-9` and `০-৯`,
/// with optional 1-tap quick-increment chips (`+100`, `+500`, `+1000`).
class SmartAmountField extends StatefulWidget {
  const SmartAmountField({
    super.key,
    this.controller,
    this.initialAmount,
    this.currencySymbol = '₹',
    this.quickAddAmounts = const <double>[100, 500, 1000],
    this.isBangla = false,
    this.strings,
    this.labelText,
    this.hintText,
    this.allowDecimal = true,
    this.minAmount,
    this.maxAmount,
    this.required = true,
    this.onAmountChanged,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final double? initialAmount;
  final String currencySymbol;
  final List<double> quickAddAmounts;
  final bool isBangla;
  final FormInputStrings? strings;
  final String? labelText;
  final String? hintText;
  final bool allowDecimal;
  final double? minAmount;
  final double? maxAmount;
  final bool required;
  final ValueChanged<double?>? onAmountChanged;
  final bool enabled;

  @override
  State<SmartAmountField> createState() => _SmartAmountFieldState();
}

class _SmartAmountFieldState extends State<SmartAmountField> {
  TextEditingController? _internalController;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  FormInputStrings get _strings =>
      widget.strings ?? FormInputStrings.of(isBangla: widget.isBangla);

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      final initialText = widget.initialAmount == null
          ? ''
          : BanglaDigitCodec.formatCompactAmount(
              widget.initialAmount!,
              banglaDigits: widget.isBangla,
            );
      _internalController = TextEditingController(text: initialText);
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  void _notifyParsed(String text) {
    widget.onAmountChanged?.call(BanglaDigitCodec.tryParseDouble(text));
    setState(() {});
  }

  void _addQuickAmount(double delta) {
    final current =
        BanglaDigitCodec.tryParseDouble(_effectiveController.text) ?? 0.0;
    final next = current + delta;
    final formatted = BanglaDigitCodec.formatCompactAmount(
      next,
      banglaDigits: widget.isBangla,
      maxDecimals: widget.allowDecimal ? 2 : 0,
    );
    _effectiveController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    _notifyParsed(formatted);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = _strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TextFormField(
          controller: _effectiveController,
          enabled: widget.enabled,
          keyboardType: TextInputType.numberWithOptions(
            decimal: widget.allowDecimal,
          ),
          inputFormatters: <BanglaSafeNumberInputFormatter>[
            BanglaSafeNumberInputFormatter(allowDecimal: widget.allowDecimal),
          ],
          validator: SmartValidators.positiveAmount(
            strings: strings,
            required: widget.required,
            min: widget.minAmount,
            max: widget.maxAmount,
            banglaErrorDigits: widget.isBangla,
          ),
          onChanged: _notifyParsed,
          decoration: InputDecoration(
            labelText: widget.labelText ?? strings.amountLabel,
            hintText: widget.hintText ?? strings.amountHint,
            prefixText: '${widget.currencySymbol} ',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            suffixIcon: _effectiveController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: strings.clearTooltip,
                    onPressed: widget.enabled
                        ? () {
                            _effectiveController.clear();
                            _notifyParsed('');
                          }
                        : null,
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
          ),
        ),
        if (widget.quickAddAmounts.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: widget.quickAddAmounts.map((delta) {
              final chipAmount = BanglaDigitCodec.formatCompactAmount(
                delta,
                banglaDigits: widget.isBangla,
              );
              return ActionChip(
                backgroundColor: scheme.secondaryContainer,
                labelStyle: TextStyle(color: scheme.onSecondaryContainer),
                onPressed: widget.enabled ? () => _addQuickAmount(delta) : null,
                label: Text('+${widget.currencySymbol}$chipAmount'),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

/// Material 3 phone number input field supporting English & Bengali digits
/// and India (`+91`) / Bangladesh (`+880`) validation.
class SmartPhoneField extends StatelessWidget {
  const SmartPhoneField({
    super.key,
    this.controller,
    this.countryDialPrefix = '+91',
    this.allowIndia = true,
    this.allowBangladesh = true,
    this.isBangla = false,
    this.strings,
    this.labelText,
    this.hintText,
    this.required = true,
    this.onCleanedPhoneChanged,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String countryDialPrefix;
  final bool allowIndia;
  final bool allowBangladesh;
  final bool isBangla;
  final FormInputStrings? strings;
  final String? labelText;
  final String? hintText;
  final bool required;
  final ValueChanged<String>? onCleanedPhoneChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final effectiveStrings = strings ?? FormInputStrings.of(isBangla: isBangla);

    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.phone,
      validator: SmartValidators.phoneInBd(
        strings: effectiveStrings,
        required: required,
        allowIndia: allowIndia,
        allowBangladesh: allowBangladesh,
      ),
      onChanged: (raw) {
        onCleanedPhoneChanged?.call(BanglaDigitCodec.cleanPhoneNumber(raw));
      },
      decoration: InputDecoration(
        labelText: labelText ?? effectiveStrings.phoneLabel,
        hintText: hintText ?? effectiveStrings.phoneHint,
        prefixIcon: const Icon(Icons.phone_outlined),
        prefixText: '$countryDialPrefix ',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
