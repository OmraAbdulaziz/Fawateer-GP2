import 'package:fawateer/l10n/app_localizations.dart';
import 'package:fawateer/models/receipt_form.dart';
import 'package:fawateer/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t = lookupAppLocalizations(const Locale('en'));

  test('The total blocks saving when it is empty, not a number, or zero', () {
    expect(validateAmount('', t, allowZero: false), t.errorRequired);
    expect(validateAmount('abc', t, allowZero: false), t.errorAmount);
    expect(validateAmount('12.555', t, allowZero: false), t.errorAmount); // more than 2 decimals
    expect(validateAmount('0', t, allowZero: false), t.errorAmount);
    expect(validateAmount('588.00', t, allowZero: false), isNull);
    // Typed on an Arabic keyboard: ٥٨٨٫٥٠ is 588.50
    expect(parseAmount('٥٨٨٫٥٠'), 588.5);
  });

  test('A scan result fills the form, and the form is sent back in the backend format', () {
    // What the backend returns after reading a photo. The AI could not read the price of the 2nd item.
    final draft = ReceiptForm.fromJson({
      'merchantName': 'Horizon Electronics',
      'date': '2026-10-09',
      'time': '19:42:00',
      'total': 588.0,
      'items': [
        {'name': 'JBL Headphones', 'quantity': 1, 'unitPrice': 449.0, 'warrantyText': '2-year warranty'},
        {'name': 'USB-C Cable', 'quantity': 2, 'unitPrice': null, 'warrantyText': null},
      ],
      'category': null,
      'merchantVatNumber': '310987654300003',
      'returnPolicyText': 'Returns within 7 days',
      'imageId': '0f8fad5b-d9cb-469f-a165-70867728950e.png',
    });

    expect(draft.date, DateTime(2026, 10, 9));
    expect(draft.time, const TimeOfDay(hour: 19, minute: 42));
    expect(draft.items[0].warrantyText, '2-year warranty');
    expect(draft.items[1].unitPrice, isNull); // the user fills it in

    final json = draft.toJson();
    expect(json['date'], '2026-10-09');
    expect(json['time'], '19:42');
    expect(json['imageId'], '0f8fad5b-d9cb-469f-a165-70867728950e.png');
  });
}
