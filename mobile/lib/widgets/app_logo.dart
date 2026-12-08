import 'package:flutter/material.dart';

import '../config/theme.dart';

/// The Fawateer mark: a torn-paper receipt whose first printed line is the letter "ف".
/// Drawn with shapes so it is sharp at every size; the master is assets/logo/fawateer-mark.svg.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 48, this.withTile = true});

  final double size;

  /// false on a navy background: the receipt is drawn without its navy tile.
  final bool withTile;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _LogoPainter(withTile: withTile)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.withTile});

  final bool withTile;

  @override
  void paint(Canvas canvas, Size size) {
    // Everything is drawn in a 120 x 120 box, then scaled to the real size.
    canvas.scale(size.width / 120);

    if (withTile) {
      final tile = RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 120, 120), const Radius.circular(28));
      canvas.drawRRect(tile, Paint()..color = AppColors.navy);
    }

    // The receipt: straight top, zigzag bottom like torn paper.
    final receipt = Path()
      ..moveTo(32, 22)
      ..lineTo(88, 22)
      ..lineTo(88, 96);
    double x = 88;
    bool down = true;
    while (x - 6 >= 32) {
      x -= 6;
      receipt.lineTo(x, down ? 102 : 96);
      down = !down;
    }
    receipt
      ..lineTo(32, 100)
      ..close();
    canvas.drawPath(receipt, Paint()..color = AppColors.mint);

    final ink = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // The letter ف: a curved tail that runs into a baseline, a round head, and its dot.
    final letter = Path()
      ..moveTo(42, 51)
      ..quadraticBezierTo(40, 64, 51, 64)
      ..lineTo(72, 64);
    canvas.drawPath(letter, ink);
    canvas.drawCircle(const Offset(72, 56), 8, ink);
    canvas.drawCircle(const Offset(72, 37.5), 4.6, Paint()..color = AppColors.navy);

    // Two shorter item lines, right-aligned like Arabic text.
    final lines = Paint()
      ..color = AppColors.navy.withValues(alpha: 0.35)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(44, 79), const Offset(76, 79), lines);
    canvas.drawLine(const Offset(56, 88), const Offset(76, 88), lines);
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => oldDelegate.withTile != withTile;
}

/// The mark with the name "فواتير" and a small "FAWATEER" tag.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.markSize = 34, this.onNavy = false});

  final double markSize;

  /// true on the navy login field: mint name, receipt without its tile.
  final bool onNavy;

  @override
  Widget build(BuildContext context) {
    final ink = onNavy ? AppColors.mint : AppColors.navy;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogoMark(size: markSize, withTile: !onNavy),
        SizedBox(width: markSize * 0.28),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'فواتير',
              textDirection: TextDirection.rtl,
              style: TextStyle(fontSize: markSize * 0.62, height: 1.1, fontWeight: FontWeight.w700, color: ink),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: markSize * 0.12, vertical: 1),
              decoration: BoxDecoration(
                color: onNavy ? AppColors.mint : AppColors.navy,
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                'FAWATEER',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: markSize * 0.22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: markSize * 0.02,
                  color: onNavy ? AppColors.navy : AppColors.mint,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
