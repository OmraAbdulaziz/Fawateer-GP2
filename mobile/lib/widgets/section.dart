import 'package:flutter/material.dart';

import '../config/theme.dart';

/// A section title, with an optional action on the other side ("View all").
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.text)),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.navy),
              ),
            ),
        ],
      ),
    );
  }
}

/// A white panel of rows with thin lines between them, used by every list so they all look the same.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.children, this.padding = EdgeInsets.zero, this.divided = true});

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  final bool divided;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (divided && i > 0) rows.add(const Divider(indent: 16, endIndent: 16));
      rows.add(children[i]);
    }
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
    );
  }
}

/// A small rounded tag (status, countdown, source).
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.background = AppColors.mint, this.foreground = AppColors.navy, this.icon});

  final String text;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: foreground)),
        ],
      ),
    );
  }
}
