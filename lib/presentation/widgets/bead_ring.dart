import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/providers.dart';

const int kBeadCount = 33;

/// Interactive pseudo-3D rosary. Only this widget repaints on each tap.
class BeadRing extends ConsumerWidget {
  final Animation<double> animation; // 0 -> 1 on each tap
  const BeadRing({super.key, required this.animation});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(tasbeehProvider.select((s) => s.count));
    final goal = ref.watch(tasbeehProvider.select((s) => s.goal));
    final bead = ref.watch(settingsProvider.select((s) => s.bead));
    return LayoutBuilder(builder: (context, c) {
      final centerY = c.maxHeight * 0.42;
      return Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: animation,
                builder: (_, __) => CustomPaint(
                  painter: _BeadPainter(
                    rotation: (count - 1 + Curves.easeOut.transform(animation.value)),
                    style: bead,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: centerY - 56,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$count',
                    key: const Key('counter_text'),
                    style: const TextStyle(
                        fontSize: 72,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight,
                        decoration: TextDecoration.none)),
                Text('/ $goal',
                    style: TextStyle(
                        fontSize: 16,
                        color: AppColors.goldLight.withAlpha(190),
                        decoration: TextDecoration.none)),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _BeadPainter extends CustomPainter {
  final double rotation;
  final int style;
  _BeadPainter({required this.rotation, required this.style});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.42;
    final rx = size.width * 0.36;
    final ry = size.height * 0.30;
    final step = 2 * math.pi / kBeadCount;
    final cols = AppColors.bead(style);

    // Green thread.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
      Paint()
        ..color = AppColors.emeraldLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final items = <_Bead>[];
    for (int i = 0; i < kBeadCount; i++) {
      final a = math.pi / 2 + (i - rotation) * step; // bead 0 rests at the bottom
      final depth = (math.sin(a) + 1) / 2; // 1 = nearest (bottom)
      items.add(_Bead(i, Offset(cx + rx * math.cos(a), cy + ry * math.sin(a)), depth));
    }
    items.sort((a, b) => a.depth.compareTo(b.depth));

    final base = math.min(size.width, size.height) * 0.052;
    for (final b in items) {
      final r = base * (0.72 + 0.5 * b.depth);
      final spacer = b.i % 11 == 0;
      final colors = spacer
          ? const [AppColors.goldLight, AppColors.gold, AppColors.goldDark]
          : cols;
      final rr = spacer ? r * 0.8 : r;
      // Shadow
      canvas.drawCircle(b.pos.translate(2, 3), rr,
          Paint()..color = const Color(0x66000000));
      final rect = Rect.fromCircle(center: b.pos, radius: rr);
      canvas.drawCircle(
        b.pos,
        rr,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.4, -0.45),
            radius: 1.0,
            colors: [colors[0], colors[1], colors[2]],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(rect),
      );
      // Specular highlight.
      canvas.drawCircle(b.pos.translate(-rr * 0.35, -rr * 0.4), rr * 0.18,
          Paint()..color = const Color(0x55FFFFFF));
    }

    // Tassel + "Allah" hanger at the fixed bottom point.
    final top = Offset(cx, cy + ry + base * 1.9);
    final gold = Paint()..color = AppColors.gold;
    canvas.drawLine(Offset(cx, cy + ry), top, Paint()
      ..color = AppColors.emeraldLight
      ..strokeWidth = 3);
    canvas.drawCircle(top, base * 1.1, gold);
    final tp = TextPainter(
      text: TextSpan(
          text: 'الله',
          style: TextStyle(
              color: AppColors.forest,
              fontSize: base * 1.05,
              fontWeight: FontWeight.w800)),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(canvas, top - Offset(tp.width / 2, tp.height / 2));
    final tassel = Path()
      ..moveTo(cx - base * 0.5, top.dy + base * 1.1)
      ..lineTo(cx + base * 0.5, top.dy + base * 1.1)
      ..lineTo(cx + base * 0.9, top.dy + base * 3.6)
      ..lineTo(cx - base * 0.9, top.dy + base * 3.6)
      ..close();
    canvas.drawPath(tassel, Paint()..color = AppColors.emerald);
    for (int k = -3; k <= 3; k++) {
      canvas.drawLine(
          Offset(cx + k * base * 0.14, top.dy + base * 1.1),
          Offset(cx + k * base * 0.26, top.dy + base * 3.6),
          Paint()
            ..color = AppColors.goldLight.withAlpha(120)
            ..strokeWidth = 1);
    }
  }

  @override
  bool shouldRepaint(covariant _BeadPainter o) =>
      o.rotation != rotation || o.style != style;
}

class _Bead {
  final int i;
  final Offset pos;
  final double depth;
  _Bead(this.i, this.pos, this.depth);
}
