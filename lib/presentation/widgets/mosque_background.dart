import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Night-sky gradient, crescent, dome, minarets and hanging lanterns.
class MosqueBackgroundPainter extends CustomPainter {
  const MosqueBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.forestDeep, AppColors.forest, Color(0xFF0A4A38)],
        ).createShader(rect),
    );

    // Subtle geometric pattern (eight-point stars).
    final pat = Paint()
      ..color = AppColors.gold.withAlpha(18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 64.0;
    for (double y = 0; y < h; y += step) {
      for (double x = 0; x < w; x += step) {
        final c = Offset(x + step / 2, y + step / 2);
        final path = Path();
        for (int i = 0; i < 16; i++) {
          final a = math.pi * 2 * i / 16;
          final r = i.isEven ? 14.0 : 7.0;
          final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
          i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        path.close();
        canvas.drawPath(path, pat);
      }
    }

    // Crescent.
    final moonC = Offset(w * 0.8, h * 0.1);
    canvas.drawPath(
        Path.combine(PathOperation.difference,
            Path()..addOval(Rect.fromCircle(center: moonC, radius: 22)),
            Path()..addOval(Rect.fromCircle(center: moonC.translate(9, -4), radius: 19))),
        Paint()..color = AppColors.goldLight);

    // Mosque silhouette along the bottom third.
    final sil = Paint()..color = const Color(0xFF021510);
    final base = h * 0.94;
    canvas.drawRect(Rect.fromLTWH(0, base - 30, w, h - base + 30), sil);
    canvas.drawArc(
        Rect.fromCenter(center: Offset(w / 2, base - 30), width: w * 0.36, height: h * 0.2),
        math.pi, math.pi, true, sil);
    for (final x in [w * 0.12, w * 0.88]) {
      canvas.drawRect(Rect.fromLTWH(x - 7, base - 130, 14, 100), sil);
      final top = Path()
        ..moveTo(x - 10, base - 130)
        ..lineTo(x, base - 160)
        ..lineTo(x + 10, base - 130)
        ..close();
      canvas.drawPath(top, sil);
    }

    // Lanterns.
    final gold = Paint()..color = AppColors.gold;
    final glow = Paint()..color = AppColors.goldLight.withAlpha(90);
    for (final x in [w * 0.1, w * 0.9]) {
      canvas.drawLine(Offset(x, 0), Offset(x, 56), gold..strokeWidth = 1.5);
      canvas.drawCircle(Offset(x, 82), 24, glow);
      final body = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, 82), width: 22, height: 34),
          const Radius.circular(8));
      canvas.drawRRect(body, Paint()..color = AppColors.goldDark);
      canvas.drawRRect(body.deflate(3), Paint()..color = AppColors.goldLight);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
