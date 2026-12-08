import '../l10n/app_localizations.dart';

// Each check returns an error message, or null when the value is fine.

String? validateRequired(String? value, AppLocalizations t) {
  if (value == null || value.trim().isEmpty) return t.errorRequired;
  return null;
}

String? validateEmail(String? value, AppLocalizations t) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return t.errorRequired;
  // A simple shape check: something@something.something
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return t.errorEmailInvalid;
  }
  return null;
}

String? validateNewPassword(String? value, AppLocalizations t) {
  if (value == null || value.isEmpty) return t.errorRequired;
  if (value.length < 8) return t.errorPasswordShort;
  return null;
}

/// Arabic keyboards type the digits ٠١٢٣٤٥٦٧٨٩ and the decimal mark ٫.
/// This turns them into 0-9 and "." so the number can be read. "1,234.50" becomes "1234.50".
String normalizeDigits(String text) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  var result = text.trim().replaceAll('٫', '.').replaceAll(',', '');
  for (var i = 0; i < arabicDigits.length; i++) {
    result = result.replaceAll(arabicDigits[i], '$i');
  }
  return result;
}

/// "12.50" gives 12.5. Null if the text is not an amount with at most 2 decimals.
double? parseAmount(String text) {
  final normalized = normalizeDigits(text);
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(normalized)) return null;
  return double.parse(normalized);
}

/// A price (0 is allowed, e.g. a free item) or a total (must be more than 0).
String? validateAmount(String? value, AppLocalizations t, {bool allowZero = true}) {
  if (value == null || value.trim().isEmpty) return t.errorRequired;
  final amount = parseAmount(value);
  if (amount == null) return t.errorAmount;
  if (!allowZero && amount == 0) return t.errorAmount;
  return null;
}

/// A whole number from 1 to 9999.
String? validateQuantity(String? value, AppLocalizations t) {
  if (value == null || value.trim().isEmpty) return t.errorRequired;
  final quantity = int.tryParse(normalizeDigits(value));
  if (quantity == null || quantity < 1 || quantity > 9999) return t.errorQuantity;
  return null;
}
