import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';

/// An amount with a large number and a small currency beside it; tabular digits keep totals lined up.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.size = 16,
    this.color = AppColors.text,
    this.currencyColor,
    this.weight = FontWeight.w700,
  });

  final double amount;
  final double size;
  final Color color;
  final Color? currencyColor;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    final arabic = context.watch<AppState>().isArabic;
    final number = Text(
      formatAmount(amount),
      textDirection: TextDirection.ltr,
      style: TextStyle(fontSize: size, fontWeight: weight, color: color, height: 1.1, fontFeatures: tabularFigures),
    );
    final currency = Text(
      currencyLabel(arabic),
      style: TextStyle(fontSize: size * 0.42 < 12 ? 12 : size * 0.42, fontWeight: FontWeight.w500, color: currencyColor ?? color),
    );
    // In a right-to-left row the first child is on the right: the number, then the currency on its left.
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: arabic
          ? [number, const SizedBox(width: 6), currency]
          : [currency, const SizedBox(width: 6), number],
    );
  }
}
