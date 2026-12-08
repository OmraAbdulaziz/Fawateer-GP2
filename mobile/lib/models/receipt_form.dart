import 'package:flutter/material.dart';

// The "add receipt" form (UC5), the same JSON as ReceiptForm in the backend.

class ReceiptFormItem {
  final String name;
  final int quantity;
  final double? unitPrice; // null when the AI could not read it
  final String? warrantyText; // read from the photo, e.g. "ضمان سنتين"

  ReceiptFormItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.warrantyText,
  });

  factory ReceiptFormItem.fromJson(Map<String, dynamic> json) {
    return ReceiptFormItem(
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble(),
      warrantyText: json['warrantyText'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'warrantyText': warrantyText,
    };
  }
}

/// The whole form. After a scan, any field the AI could not read is null.
class ReceiptForm {
  final String? merchantName;
  final DateTime? date; // the day only, in Saudi time
  final TimeOfDay? time;
  final double? total; // what the user paid, VAT included
  final List<ReceiptFormItem> items;
  final String? category; // null = the AI chooses when the receipt is saved
  final String? merchantVatNumber; // read from the photo
  final String? returnPolicyText; // read from the photo
  final String? imageId; // the photo kept by the scan; null = typed by hand

  ReceiptForm({
    required this.merchantName,
    required this.date,
    required this.time,
    required this.total,
    required this.items,
    this.category,
    this.merchantVatNumber,
    this.returnPolicyText,
    this.imageId,
  });

  factory ReceiptForm.fromJson(Map<String, dynamic> json) {
    final items = <ReceiptFormItem>[];
    for (final item in json['items'] ?? []) {
      items.add(ReceiptFormItem.fromJson(item));
    }

    // "19:42:00" -> 19:42
    TimeOfDay? time;
    if (json['time'] != null) {
      final parts = (json['time'] as String).split(':');
      time = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }

    return ReceiptForm(
      merchantName: json['merchantName'],
      date: json['date'] == null ? null : DateTime.parse(json['date']),
      time: time,
      total: (json['total'] as num?)?.toDouble(),
      items: items,
      category: json['category'],
      merchantVatNumber: json['merchantVatNumber'],
      returnPolicyText: json['returnPolicyText'],
      imageId: json['imageId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'merchantName': merchantName,
      'date': date == null ? null : _twoDigitsDate(date!),
      'time': time == null ? null : '${_twoDigits(time!.hour)}:${_twoDigits(time!.minute)}',
      'total': total,
      'items': [for (final item in items) item.toJson()],
      'category': category,
      'merchantVatNumber': merchantVatNumber,
      'returnPolicyText': returnPolicyText,
      'imageId': imageId,
    };
  }

  /// yyyy-MM-dd, the date format the backend expects.
  static String _twoDigitsDate(DateTime date) {
    return '${date.year}-${_twoDigits(date.month)}-${_twoDigits(date.day)}';
  }

  static String _twoDigits(int number) => number.toString().padLeft(2, '0');
}
