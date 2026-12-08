// Amounts are doubles because the app only shows them; all calculations happen on the server.

/// One card in the receipt list.
class ReceiptSummary {
  final int id;
  final String merchantName;
  final DateTime issuedAt;
  final double total;
  final String category;
  final String source; // ZERO_TOUCH, SCANNED or MANUAL

  ReceiptSummary({
    required this.id,
    required this.merchantName,
    required this.issuedAt,
    required this.total,
    required this.category,
    required this.source,
  });

  factory ReceiptSummary.fromJson(Map<String, dynamic> json) {
    return ReceiptSummary(
      id: json['id'],
      merchantName: json['merchantName'],
      issuedAt: DateTime.parse(json['issuedAt']),
      total: (json['total'] as num).toDouble(),
      category: json['category'],
      source: json['source'],
    );
  }
}

/// One line of a receipt.
class ReceiptItem {
  final String? nameAr;
  final String? nameEn;
  final bool sensitive; // true = only the encrypted names below are sent; the phone decrypts them
  final String? encryptedNameAr;
  final String? encryptedNameEn;
  final int quantity;
  final double unitPrice;
  final double lineTotal;
  final String? warrantyText; // e.g. "ضمان سنتين"; the backend turns it into a deadline

  // Set on the phone by the detail screen when the user's key opens them.
  String? decryptedNameAr;
  String? decryptedNameEn;

  ReceiptItem({
    required this.nameAr,
    required this.nameEn,
    required this.sensitive,
    this.encryptedNameAr,
    this.encryptedNameEn,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.warrantyText,
  });

  factory ReceiptItem.fromJson(Map<String, dynamic> json) {
    return ReceiptItem(
      nameAr: json['nameAr'],
      nameEn: json['nameEn'],
      sensitive: json['sensitive'],
      encryptedNameAr: json['encryptedNameAr'],
      encryptedNameEn: json['encryptedNameEn'],
      quantity: json['quantity'],
      unitPrice: (json['unitPrice'] as num).toDouble(),
      lineTotal: (json['lineTotal'] as num).toDouble(),
      warrantyText: json['warrantyText'],
    );
  }

  /// The name in the app's language, or the other language if it is missing.
  String name(bool arabic) {
    if (arabic) return nameAr ?? nameEn ?? '';
    return nameEn ?? nameAr ?? '';
  }

  /// A sensitive item's clear name, or null while it is still locked (no key, or a wrong key).
  String? decryptedName(bool arabic) {
    if (arabic) return decryptedNameAr ?? decryptedNameEn;
    return decryptedNameEn ?? decryptedNameAr;
  }
}

/// A warranty or return deadline.
class Deadline {
  final int receiptId;
  final String merchantName;
  final String type; // WARRANTY or RETURN
  final String? itemNameAr;
  final String? itemNameEn;
  final DateTime endDate;
  final int daysLeft;

  Deadline({
    required this.receiptId,
    required this.merchantName,
    required this.type,
    required this.itemNameAr,
    required this.itemNameEn,
    required this.endDate,
    required this.daysLeft,
  });

  factory Deadline.fromJson(Map<String, dynamic> json) {
    return Deadline(
      receiptId: json['receiptId'],
      merchantName: json['merchantName'],
      type: json['type'],
      itemNameAr: json['itemNameAr'],
      itemNameEn: json['itemNameEn'],
      endDate: DateTime.parse(json['endDate']),
      daysLeft: json['daysLeft'],
    );
  }

  bool get isWarranty => type == 'WARRANTY';

  /// For a warranty: the item name. For a return period: the merchant name.
  String title(bool arabic) {
    if (!isWarranty) return merchantName;
    if (arabic) return itemNameAr ?? itemNameEn ?? merchantName;
    return itemNameEn ?? itemNameAr ?? merchantName;
  }
}

/// Everything the receipt detail screen shows.
class ReceiptDetail {
  final int id;
  final String source;
  final String? invoiceNumber;
  final String merchantName;
  final String? merchantVatNumber;
  final String? branch;
  final DateTime issuedAt;
  final double subtotal;
  final double vatAmount;
  final double total;
  final String? paymentMethod;
  final String category;
  final String? returnPolicyText;
  final bool hasImage; // true for a scanned receipt: its photo can be shown
  final List<ReceiptItem> items;
  final List<Deadline> deadlines;

  ReceiptDetail({
    required this.id,
    required this.source,
    required this.invoiceNumber,
    required this.merchantName,
    required this.merchantVatNumber,
    required this.branch,
    required this.issuedAt,
    required this.subtotal,
    required this.vatAmount,
    required this.total,
    required this.paymentMethod,
    required this.category,
    required this.returnPolicyText,
    required this.hasImage,
    required this.items,
    required this.deadlines,
  });

  factory ReceiptDetail.fromJson(Map<String, dynamic> json) {
    final items = <ReceiptItem>[];
    for (final item in json['items']) {
      items.add(ReceiptItem.fromJson(item));
    }
    final deadlines = <Deadline>[];
    for (final deadline in json['deadlines']) {
      deadlines.add(Deadline.fromJson(deadline));
    }

    return ReceiptDetail(
      id: json['id'],
      source: json['source'],
      invoiceNumber: json['invoiceNumber'],
      merchantName: json['merchantName'],
      merchantVatNumber: json['merchantVatNumber'],
      branch: json['branch'],
      issuedAt: DateTime.parse(json['issuedAt']),
      subtotal: (json['subtotal'] as num).toDouble(),
      vatAmount: (json['vatAmount'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      paymentMethod: json['paymentMethod'],
      category: json['category'],
      returnPolicyText: json['returnPolicyText'],
      hasImage: json['hasImage'] ?? false,
      items: items,
      deadlines: deadlines,
    );
  }

  /// Receipts the user added (scanned or manual) can be edited; Zero-Touch receipts come from the shop.
  bool get canEdit => source != 'ZERO_TOUCH';
}
