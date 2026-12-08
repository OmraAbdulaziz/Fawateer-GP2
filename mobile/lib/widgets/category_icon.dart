import 'package:flutter/material.dart';

import '../config/categories.dart';
import '../config/theme.dart';

/// The category's grey outline icon in a fixed-size box, so rows line up.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.category, this.size = 40, this.color = AppColors.textMuted});

  final String category;
  final double size; // the box; the icon is a bit more than half of it
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Icon(categoryIcon(category), color: color, size: size * 0.56),
    );
  }
}
