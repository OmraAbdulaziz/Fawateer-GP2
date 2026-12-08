import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../config/categories.dart';
import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/receipt.dart';
import '../models/receipt_form.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../utils/error_messages.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/category_icon.dart';
import 'receipt_detail_screen.dart';

/// UC5: the "add receipt" form, typed by hand or filled by the AI from a photo.
/// Also edits a receipt the user added before (then [receipt] is not null).
class ReceiptFormScreen extends StatefulWidget {
  const ReceiptFormScreen({super.key, this.receipt});

  final ReceiptDetail? receipt;

  @override
  State<ReceiptFormScreen> createState() => _ReceiptFormScreenState();
}

class _ItemFields {
  final name = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final price = TextEditingController();
  String? warrantyText; // read from the photo; shown, not edited

  void dispose() {
    name.dispose();
    quantity.dispose();
    price.dispose();
  }
}

class _ReceiptFormScreenState extends State<ReceiptFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _merchant = TextEditingController();
  final _total = TextEditingController();
  final List<_ItemFields> _items = [];
  late DateTime _date;
  late TimeOfDay _time;
  String? _dateError;
  String? _category; // null = the AI chooses when the receipt is saved

  // Read from the photo, and sent back unchanged when saving.
  String? _imageId;
  String? _vatNumber;
  String? _returnPolicyText;

  File? _photo;
  bool _reading = false; // waiting for the AI to read the photo
  String? _scanMessage;
  bool _scanFailed = false;
  bool _saving = false;

  bool get _isEdit => widget.receipt != null;

  @override
  void initState() {
    super.initState();
    final receipt = widget.receipt;
    if (receipt == null) {
      final now = toRiyadhTime(DateTime.now());
      _date = DateTime(now.year, now.month, now.day);
      _time = TimeOfDay(hour: now.hour, minute: now.minute);
      _items.add(_ItemFields());
    } else {
      _fillFromReceipt(receipt);
    }
  }

  @override
  void dispose() {
    _merchant.dispose();
    _total.dispose();
    for (final row in _items) {
      row.dispose();
    }
    super.dispose();
  }

  void _fillFromReceipt(ReceiptDetail receipt) {
    final time = toRiyadhTime(receipt.issuedAt);
    _date = DateTime(time.year, time.month, time.day);
    _time = TimeOfDay(hour: time.hour, minute: time.minute);
    _merchant.text = receipt.merchantName;
    _total.text = receipt.total.toStringAsFixed(2);
    _category = receipt.category == 'UNCATEGORIZED' ? null : receipt.category;
    _vatNumber = receipt.merchantVatNumber;
    _returnPolicyText = receipt.returnPolicyText;
    for (final item in receipt.items) {
      final row = _ItemFields();
      row.name.text = item.nameAr ?? item.nameEn ?? '';
      row.quantity.text = '${item.quantity}';
      row.price.text = item.unitPrice.toStringAsFixed(2);
      row.warrantyText = item.warrantyText;
      _items.add(row);
    }
  }

  /// A date or time the AI could not read keeps its old value.
  void _fillFromScan(ReceiptForm draft) {
    _imageId = draft.imageId;
    _vatNumber = draft.merchantVatNumber;
    _returnPolicyText = draft.returnPolicyText;
    _merchant.text = draft.merchantName ?? '';
    _total.text = draft.total?.toStringAsFixed(2) ?? '';
    if (draft.date != null) _date = draft.date!;
    if (draft.time != null) _time = draft.time!;
    _dateError = null;

    _disposeLater(List.of(_items));
    _items.clear();
    for (final item in draft.items) {
      final row = _ItemFields();
      row.name.text = item.name;
      row.quantity.text = '${item.quantity}';
      row.price.text = item.unitPrice?.toStringAsFixed(2) ?? '';
      row.warrantyText = item.warrantyText;
      _items.add(row);
    }
    if (_items.isEmpty) _items.add(_ItemFields());
  }

  /// Text boxes are disposed after the screen has been rebuilt without them.
  void _disposeLater(List<_ItemFields> rows) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final row in rows) {
        row.dispose();
      }
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final t = AppLocalizations.of(context);
    final api = context.read<AppState>().api;

    // A smaller photo uploads faster and is still easy for the AI to read.
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, maxHeight: 1600, imageQuality: 85);
    if (picked == null) return;

    final previousPhoto = _photo;
    setState(() {
      _photo = File(picked.path);
      _reading = true;
      _scanMessage = null;
    });

    ReceiptForm? draft;
    String? error;
    try {
      draft = await api.scanReceipt(picked.path);
    } catch (e) {
      error = _scanErrorMessage(e, t);
    }
    if (!mounted) return;

    setState(() {
      _reading = false;
      if (draft != null) {
        _fillFromScan(draft);
        _scanFailed = false;
        _scanMessage = t.readingDone;
      } else {
        // This photo was not kept by the server. Show the earlier photo, if one was read before.
        _photo = _imageId != null ? previousPhoto : null;
        _scanFailed = true;
        _scanMessage = error;
      }
    });
  }

  /// A plain message for a failed scan.
  String _scanErrorMessage(Object error, AppLocalizations t) {
    if (error is ApiException && error.statusCode == 400) return t.errorNotAPhoto;
    return errorMessage(error, t); // not readable, AI busy, too large, or no connection
  }

  Future<void> _pickDate() async {
    final now = toRiyadhTime(DateTime.now());
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(2000),
      lastDate: today, // a receipt cannot be from the future
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateError = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _addItem() {
    setState(() => _items.add(_ItemFields()));
  }

  void _removeItem(_ItemFields row) {
    setState(() => _items.remove(row));
    _disposeLater([row]);
  }

  /// quantity x price of all rows, to help the user check the total.
  double get _itemsSum {
    var sum = 0.0;
    for (final row in _items) {
      final quantity = int.tryParse(normalizeDigits(row.quantity.text)) ?? 0;
      final price = parseAmount(row.price.text) ?? 0;
      sum += quantity * price;
    }
    return sum;
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);

    // The date picker does not allow the future, but the AI may have misread a date.
    final now = toRiyadhTime(DateTime.now());
    final today = DateTime(now.year, now.month, now.day);
    setState(() => _dateError = _date.isAfter(today) ? t.errorFutureDate : null);
    final fieldsOk = _formKey.currentState!.validate();
    if (!fieldsOk || _dateError != null) return;

    final form = ReceiptForm(
      merchantName: _merchant.text.trim(),
      date: _date,
      time: _time,
      total: parseAmount(_total.text),
      items: [
        for (final row in _items)
          ReceiptFormItem(
            name: row.name.text.trim(),
            quantity: int.parse(normalizeDigits(row.quantity.text)),
            unitPrice: parseAmount(row.price.text),
            warrantyText: row.warrantyText,
          ),
      ],
      category: _category,
      merchantVatNumber: _vatNumber,
      returnPolicyText: _returnPolicyText,
      imageId: _imageId,
    );

    final appState = context.read<AppState>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      // On save the backend also asks the AI for the category (if "Automatic") and the deadlines.
      final saved = _isEdit
          ? await appState.api.updateReceipt(widget.receipt!.id, form)
          : await appState.api.createReceipt(form);
      appState.receiptsChanged();

      if (_isEdit) {
        navigator.pop(saved); // back to the detail screen, which shows the saved receipt
      } else {
        messenger.showSnackBar(SnackBar(content: Text(t.receiptSaved)));
        navigator.pushReplacement(
          MaterialPageRoute(builder: (_) => ReceiptDetailScreen(receiptId: saved.id)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e, t))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final arabic = context.watch<AppState>().isArabic;
    final locale = Localizations.localeOf(context).languageCode;
    final currency = arabic ? 'ر.س' : 'SAR';
    // Time as "7:42 PM", with the same digits as the rest of the app.
    final timeText = DateFormat('h:mm a', locale).format(DateTime(2000, 1, 1, _time.hour, _time.minute));

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? t.editReceiptTitle : t.addReceiptTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!_isEdit) ...[
              _buildPhotoCard(t),
              const SizedBox(height: 20),
            ],
            _SectionTitle(t.receiptInfoTitle),
            TextFormField(
              controller: _merchant,
              decoration: InputDecoration(labelText: t.merchantNameLabel),
              textInputAction: TextInputAction.next,
              validator: (value) => validateRequired(value, t),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _PickerField(
                    label: t.dateLabel,
                    value: formatDate(_date, locale),
                    icon: Icons.calendar_today_outlined,
                    error: _dateError,
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PickerField(
                    label: t.timeLabel,
                    value: timeText,
                    icon: Icons.schedule,
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _category,
              isExpanded: true,
              decoration: InputDecoration(labelText: t.category),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Flexible(child: Text(t.categoryAutomatic, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
                for (final category in selectableCategories)
                  DropdownMenuItem<String?>(
                    value: category,
                    child: Row(
                      children: [
                        CategoryIcon(category: category, size: 28),
                        const SizedBox(width: 10),
                        Text(categoryName(category, t)),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _category = value),
            ),
            _SectionTitle(t.itemsTitle),
            for (final row in _items)
              _ItemRow(
                key: ObjectKey(row), // keeps each row's text boxes when another row is removed
                fields: row,
                currency: currency,
                canRemove: _items.length > 1,
                onRemove: () => _removeItem(row),
                onChanged: () => setState(() {}), // updates "Items add up to"
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add),
                label: Text(t.addItem),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _total,
              decoration: InputDecoration(
                labelText: t.totalLabel,
                suffixText: currency,
                helperText: '${t.totalHelper} · ${t.itemsSum(formatMoney(_itemsSum, arabic))}',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) => validateAmount(value, t, allowZero: false),
            ),
            if (_returnPolicyText != null) ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.assignment_return_outlined, color: AppColors.primary),
                  title: Text(t.returnPolicyLabel, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                  subtitle: Text(mixedText(_returnPolicyText!), style: const TextStyle(color: AppColors.text)),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(t.requiredHint, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: (_saving || _reading) ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text(t.save),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoCard(AppLocalizations t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.scanCardTitle,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _reading ? null : () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(t.takePhoto),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _reading ? null : () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(t.choosePhoto),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            if (_photo != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_photo!, height: 180, width: double.infinity, fit: BoxFit.cover),
              ),
            ],
            if (_reading) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
              const SizedBox(height: 6),
              Text(t.readingReceipt, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
            ],
            if (_scanMessage != null && !_reading) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _scanFailed ? Icons.error_outline : Icons.check_circle_outline,
                    color: _scanFailed ? AppColors.error : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_scanMessage!)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    super.key,
    required this.fields,
    required this.currency,
    required this.canRemove,
    required this.onRemove,
    required this.onChanged,
  });

  final _ItemFields fields;
  final String currency;
  final bool canRemove;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: fields.name,
                    decoration: InputDecoration(labelText: t.itemNameLabel),
                    textInputAction: TextInputAction.next,
                    validator: (value) => validateRequired(value, t),
                  ),
                ),
                if (canRemove)
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(Icons.close),
                    tooltip: t.removeItem,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96,
                  child: TextFormField(
                    controller: fields.quantity,
                    decoration: InputDecoration(labelText: t.quantityLabel),
                    keyboardType: TextInputType.number,
                    validator: (value) => validateQuantity(value, t),
                    onChanged: (_) => onChanged(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: fields.price,
                    decoration: InputDecoration(labelText: t.priceLabel, suffixText: currency),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => validateAmount(value, t),
                    onChanged: (_) => onChanged(),
                  ),
                ),
              ],
            ),
            if (fields.warrantyText != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.verified_user_outlined, size: 16, color: AppColors.accent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${t.warranty}: ${mixedText(fields.warrantyText!)}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A field that opens a date or time picker when tapped.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.error,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, errorText: error, suffixIcon: Icon(icon, size: 20)),
        child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
    );
  }
}
