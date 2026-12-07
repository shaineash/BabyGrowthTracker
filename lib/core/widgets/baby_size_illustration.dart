import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models/content_models.dart';

/// Simple drawn picture of the fruit or vegetable that matches the baby's
/// size for a pregnancy week. The drawing grows as the weeks go up.
class BabySizeIllustration extends StatelessWidget {
  const BabySizeIllustration({
    super.key,
    required this.week,
    this.size = 140,
    this.background,
    this.showLabel = false,
    this.labelColor,
  });

  final PregnancyWeek week;
  final double size;
  final Color? background;
  final bool showLabel;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final picture = TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: _scaleFor(week.week)),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
            builder: (_, scale, _) => CustomPaint(
        size: Size.square(size),
        painter: _FruitPainter(week: week, scale: scale, background: background),
      ),
    );
    if (!showLabel) {
      return Semantics(label: 'Baby is about the size of a ${week.fruit}', child: picture);
    }
    final c = labelColor ?? Theme.of(context).colorScheme.onSurface;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        picture,
        const SizedBox(height: 6),
        Text(week.shape == FruitShape.none ? 'Not yet' : '≈ ${week.fruit}',
            textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: c)),
        if (week.measurements.isNotEmpty)
          Text(week.measurements,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.withValues(alpha: 0.75))),
      ],
    );
  }

  /// 0.30 of the box at week 3 up to 0.92 at week 40.
  static double _scaleFor(int week) {
    if (week <= 4) return 0.30;
    return 0.30 + (week - 4) / 36 * 0.62;
  }
}

class _FruitPainter extends CustomPainter {
  _FruitPainter({required this.week, required this.scale, this.background});

  final PregnancyWeek week;
  final double scale;
  final Color? background;

  static const _leaf = Color(0xFF5E9E3A);
  static const _stem = Color(0xFF6B4A2E);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final box = size.shortestSide;

    if (background != null) {
      canvas.drawCircle(c, box / 2, Paint()..color = background!);
    }

    final r = box * 0.42 * scale; // base radius of the fruit
    final color = Color(week.color);
    final fill = Paint()..color = color;
    final dark = Paint()..color = _shade(color, -0.18);
    final light = Paint()..color = Colors.white.withValues(alpha: 0.35);
    final outline = Paint()
      ..color = _shade(color, -0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, box * 0.012);

    switch (week.shape) {
      case FruitShape.none:
        final p = Paint()
          ..color = const Color(0xFFB9A6D6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        const dashes = 24;
        for (var i = 0; i < dashes; i += 2) {
          canvas.drawArc(Rect.fromCircle(center: c, radius: box * 0.3), i * 2 * math.pi / dashes,
              2 * math.pi / dashes, false, p);
        }
        canvas.drawCircle(c, box * 0.04, Paint()..color = const Color(0xFFB9A6D6));
        break;

      case FruitShape.seed:
        final w = math.max(box * 0.05, r * 0.35);
        final path = Path()
          ..moveTo(c.dx, c.dy - w * 1.3)
          ..quadraticBezierTo(c.dx + w, c.dy, c.dx, c.dy + w * 1.1)
          ..quadraticBezierTo(c.dx - w, c.dy, c.dx, c.dy - w * 1.3);
        canvas.drawPath(path, fill);
        canvas.drawPath(path, outline);
        break;

      case FruitShape.round:
        canvas.drawCircle(c, r, fill);
        canvas.drawCircle(c, r, outline);
        canvas.drawCircle(c.translate(-r * 0.35, -r * 0.35), r * 0.22, light);
        _stemAndLeaf(canvas, c.translate(0, -r), r);
        break;

      case FruitShape.oval:
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(-0.35);
        final rect = Rect.fromCenter(center: Offset.zero, width: r * 1.5, height: r * 2);
        canvas.drawOval(rect, fill);
        canvas.drawOval(rect, outline);
        canvas.drawOval(Rect.fromCenter(center: Offset(-r * 0.3, -r * 0.45), width: r * 0.35, height: r * 0.6), light);
        _stemAndLeaf(canvas, Offset(0, -r), r);
        canvas.restore();
        break;

      case FruitShape.long:
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(-0.6);
        final rr = RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: r * 0.7, height: r * 2.2), Radius.circular(r * 0.35));
        canvas.drawRRect(rr, fill);
        canvas.drawRRect(rr, outline);
        canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(-r * 0.15, -r * 0.1), width: r * 0.12, height: r * 1.4),
                Radius.circular(r)),
            light);
        _stemAndLeaf(canvas, Offset(0, -r * 1.1), r * 0.8);
        canvas.restore();
        break;

      case FruitShape.corn:
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(-0.45);
        final cob = Rect.fromCenter(center: Offset.zero, width: r * 0.9, height: r * 2.1);
        canvas.drawOval(cob, fill);
        final kernel = Paint()..color = _shade(color, -0.12);
        for (var y = -r * 0.85; y < r * 0.85; y += r * 0.2) {
          for (var x = -r * 0.3; x <= r * 0.3; x += r * 0.2) {
            if ((x * x) / (r * r * 0.2) + (y * y) / (r * r * 1.1) < 1) {
              canvas.drawCircle(Offset(x, y), r * 0.06, kernel);
            }
          }
        }
        final husk = Paint()..color = _leaf;
        for (final side in [-1.0, 1.0]) {
          final p = Path()
            ..moveTo(0, r * 1.05)
            ..quadraticBezierTo(side * r * 0.9, r * 0.2, side * r * 0.35, -r * 0.6)
            ..quadraticBezierTo(side * r * 0.4, r * 0.3, 0, r * 1.05);
          canvas.drawPath(p, husk);
        }
        canvas.restore();
        break;

      case FruitShape.leafy:
        final leaf = Paint()..color = _leaf;
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * r * 0.55, r * 0.5, leaf);
        }
        canvas.drawCircle(c, r * 0.8, fill);
        canvas.drawCircle(c, r * 0.8, outline);
        for (var i = 0; i < 5; i++) {
          final a = i * 2 * math.pi / 5 + 0.3;
          canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * r * 0.38, r * 0.22, dark);
        }
        canvas.drawCircle(c, r * 0.22, dark);
        break;

      case FruitShape.pineapple:
        final body = Rect.fromCenter(center: c.translate(0, r * 0.25), width: r * 1.35, height: r * 1.7);
        final crown = Paint()..color = _leaf;
        for (final a in [-0.6, -0.25, 0.0, 0.25, 0.6]) {
          final tip = c.translate(math.sin(a) * r * 0.9, -r * 0.6 - math.cos(a) * r * 0.8);
          final base = c.translate(0, -r * 0.5);
          final p = Path()
            ..moveTo(base.dx - r * 0.12, base.dy)
            ..lineTo(tip.dx, tip.dy)
            ..lineTo(base.dx + r * 0.12, base.dy)
            ..close();
          canvas.drawPath(p, crown);
        }
        canvas.drawOval(body, fill);
        canvas.save();
        canvas.clipPath(Path()..addOval(body));
        final grid = Paint()
          ..color = _shade(color, -0.25)
          ..strokeWidth = math.max(1, r * 0.04);
        for (var d = -2 * r; d < 2 * r; d += r * 0.3) {
          canvas.drawLine(c.translate(d - r, -r), c.translate(d + r, r * 1.5), grid);
          canvas.drawLine(c.translate(d + r, -r), c.translate(d - r, r * 1.5), grid);
        }
        canvas.restore();
        canvas.drawOval(body, outline);
        break;

      case FruitShape.melon:
        canvas.drawCircle(c, r, fill);
        canvas.save();
        canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
        final stripe = Paint()
          ..color = _shade(color, -0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.12;
        for (var i = -2; i <= 2; i++) {
          canvas.drawOval(
              Rect.fromCenter(center: c, width: (r * 0.5 * i.abs()) + r * 0.15, height: r * 2.1), stripe);
        }
        canvas.restore();
        canvas.drawCircle(c, r, outline);
        canvas.drawCircle(c.translate(-r * 0.4, -r * 0.4), r * 0.18, light);
        _stemAndLeaf(canvas, c.translate(0, -r), r * 0.7);
        break;
    }
  }

  void _stemAndLeaf(Canvas canvas, Offset top, double r) {
    final stem = Paint()
      ..color = _stem
      ..strokeWidth = math.max(1.5, r * 0.08)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(top.translate(0, r * 0.05), top.translate(r * 0.05, -r * 0.25), stem);
    final leaf = Path()
      ..moveTo(top.dx + r * 0.04, top.dy - r * 0.18)
      ..quadraticBezierTo(top.dx + r * 0.35, top.dy - r * 0.45, top.dx + r * 0.55, top.dy - r * 0.2)
      ..quadraticBezierTo(top.dx + r * 0.3, top.dy - r * 0.05, top.dx + r * 0.04, top.dy - r * 0.18);
    canvas.drawPath(leaf, Paint()..color = _leaf);
  }

  static Color _shade(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  @override
  bool shouldRepaint(_FruitPainter old) => old.week.week != week.week || old.scale != scale;
}