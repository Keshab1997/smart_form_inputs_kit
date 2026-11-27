# `smart_form_inputs_kit`

Zero-plugin Bangla-digit-safe (`০-৯` & `0-9`) form inputs, formatters, and validators for Flutter (`EN` + `বাংলা`):

- **`BanglaDigitCodec`**: Converts Bengali (`০-৯`) and Devanagari (`०-९`) digits to ASCII, parses `'৫০০'` or `'₹ ১,২৫০.৫০'` directly into `double`/`int`, and normalizes Indian (`+91`) & Bangladesh (`+880`) mobile numbers.
- **`BanglaSafeNumberInputFormatter`**: `TextInputFormatter` accepting both English and Bengali digits with decimal precision control.
- **`SmartValidators`**: Composable `en`/`bn` validators for required fields, positive amounts, integer ranges, India/BD mobile numbers, email, and UPI IDs (`name@bank`).
- **`SmartAmountField` & `SmartPhoneField`**: Theme-driven Material 3 inputs with 1-tap quick-increment chips (`+100`, `+500`, `+1000`).
