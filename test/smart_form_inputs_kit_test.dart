import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_form_inputs_kit/smart_form_inputs_kit.dart';

void main() {
  group('BanglaDigitCodec & BanglaSafeNumberInputFormatter', () {
    test('parses Bangla, Devanagari, and currency-formatted numbers cleanly',
        () {
      expect(BanglaDigitCodec.toAsciiDigits('৫০০.৭৫'), '500.75');
      expect(BanglaDigitCodec.toAsciiDigits('१२५०'), '1250');
      expect(BanglaDigitCodec.toBanglaDigits('1250'), '১২৫০');
      expect(BanglaDigitCodec.tryParseDouble('₹ ১,২৫০.৫০'), 1250.5);
      expect(BanglaDigitCodec.tryParseInt('৳ ৫,০০০'), 5000);
    });

    test('normalizes India and Bangladesh phone numbers with Bangla digits',
        () {
      expect(
        BanglaDigitCodec.cleanPhoneNumber('+91 ৯৮৭৬৫-৪৩২১০'),
        '9876543210',
      );
      expect(
        BanglaDigitCodec.cleanPhoneNumber('০৯৮৭৬৫৪৩২১০'),
        '9876543210',
      );
      expect(
        BanglaDigitCodec.cleanPhoneNumber('+880 ১৭১২-৩৪৫৬৭৮'),
        '01712345678',
      );
    });

    test('formatter accepts Bangla digits and blocks non-numeric input', () {
      const formatter = BanglaSafeNumberInputFormatter(maxDecimalDigits: 2);
      const empty = TextEditingValue.empty;

      final accepted = formatter.formatEditUpdate(
        empty,
        const TextEditingValue(text: '৫০০.২৫'),
      );
      expect(accepted.text, '৫০০.২৫');

      final rejectedExtraDecimal = formatter.formatEditUpdate(
        accepted,
        const TextEditingValue(text: '৫০০.২৫৯'),
      );
      expect(rejectedExtraDecimal.text, '৫০০.২৫');

      final rejectedAlpha = formatter.formatEditUpdate(
        accepted,
        const TextEditingValue(text: '৫০০abc'),
      );
      expect(rejectedAlpha.text, '৫০০.২৫');
    });
  });

  group('SmartValidators', () {
    test('validates Bangla amounts, India/BD phones, emails, and UPI IDs', () {
      const bn = FormInputStrings.bn();
      final amountRule = SmartValidators.positiveAmount(
        strings: bn,
        min: 50,
        max: 1000,
        banglaErrorDigits: true,
      );
      expect(amountRule(''), bn.requiredError);
      expect(amountRule('৫০০'), isNull);
      expect(amountRule('২০'), contains('৫০'));
      expect(amountRule('১৫০০'), contains('১০০০'));

      final phoneRule = SmartValidators.phoneInBd(strings: bn);
      expect(phoneRule('৯৮৭৬৫৪৩২১০'), isNull);
      expect(phoneRule('০১৭১২৩৪৫৬৭৮'), isNull);
      expect(phoneRule('১২৩৪৫'), bn.invalidPhoneError);

      final upiRule = SmartValidators.upiId();
      expect(upiRule('keshab@okicici'), isNull);
      expect(upiRule('not-a-upi'), isNotNull);

      final composed = SmartValidators.compose(<FormFieldValidator<String>>[
        SmartValidators.requiredField(),
        SmartValidators.email(),
      ]);
      expect(composed('hello@example.com'), isNull);
      expect(composed('bad-email'), isNotNull);
    });
  });

  group('SmartAmountField & SmartPhoneField widgets', () {
    testWidgets('quick-add chips increment Bangla amount and validate form',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      double? latestAmount;
      String? cleanedPhone;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: Column(
                children: <Widget>[
                  SmartAmountField(
                    isBangla: true,
                    currencySymbol: '₹',
                    onAmountChanged: (val) => latestAmount = val,
                  ),
                  SmartPhoneField(
                    isBangla: true,
                    onCleanedPhoneChanged: (val) => cleanedPhone = val,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField).first, '২৫০');
      await tester.pump();
      expect(latestAmount, 250.0);

      // Tap +₹৫০০ quick chip -> should become ৭৫০ (750.0)!
      await tester.tap(find.text('+₹৫০০'));
      await tester.pump();
      expect(latestAmount, 750.0);
      expect(find.text('৭৫০'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).last, '৯৮৭৬৫৪৩২১০');
      await tester.pump();
      expect(cleanedPhone, '9876543210');
      expect(formKey.currentState!.validate(), isTrue);
    });
  });
}
