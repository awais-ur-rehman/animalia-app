import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class MemphisPainter extends CustomPainter {
  const MemphisPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final rng = Random(42);

    void drawShape(int type, Offset center, double sz, Color color) {
      paint.color = color;
      switch (type % 3) {
        case 0:
          canvas.drawCircle(center, sz / 2, paint);
        case 1:
          final path = Path()
            ..moveTo(center.dx, center.dy - sz / 2)
            ..lineTo(center.dx + sz / 2, center.dy + sz / 2)
            ..lineTo(center.dx - sz / 2, center.dy + sz / 2)
            ..close();
          canvas.drawPath(path, paint);
        default:
          canvas.drawRect(
            Rect.fromCenter(center: center, width: sz * 0.8, height: sz * 0.8),
            paint,
          );
      }
    }

    final colors = [
      AppColors.primary,
      AppColors.secondary.withValues(alpha: 0.3),
      AppColors.divider,
    ];

    for (int i = 0; i < 12; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final sz = 20.0 + rng.nextDouble() * 40;
      drawShape(i, Offset(x, y), sz, colors[i % colors.length]);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
