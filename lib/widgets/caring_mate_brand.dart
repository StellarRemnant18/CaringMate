import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/activity_session.dart';

class CaringMateLogoMark extends StatelessWidget {
  const CaringMateLogoMark({super.key, this.size = 36, this.darkSurface = false});

  final double size;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _CaringMateLogoPainter(darkSurface: darkSurface)),
    );
  }
}

class _CaringMateLogoPainter extends CustomPainter {
  const _CaringMateLogoPainter({required this.darkSurface});
  final bool darkSurface;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 64;
    canvas.save();
    canvas.scale(scale);
    final background = Paint()..color = darkSurface ? const Color(0xFF115E59) : brandBlue;
    final accent = Paint()
      ..color = darkSurface ? Colors.white : const Color(0xFF99F6E4)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final foreground = Paint()
      ..color = darkSurface ? const Color(0xFF5EEAD4) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 64, 64), const Radius.circular(18)),
      background,
    );
    accent.strokeWidth = 1.5;
    accent.color = accent.color.withValues(alpha: 0.28);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(2, 2, 60, 60), const Radius.circular(16)),
      accent,
    );
    accent.color = darkSurface ? Colors.white : const Color(0xFF99F6E4);
    final heart = Path()
      ..moveTo(32, 47.5)
      ..cubicTo(32, 47.5, 16.5, 37.4, 16.5, 25.6)
      ..cubicTo(16.5, 20.5, 20.4, 16.8, 25.1, 16.8)
      ..cubicTo(28.1, 16.8, 30.6, 18.3, 32, 20.6)
      ..cubicTo(33.4, 18.3, 35.9, 16.8, 38.9, 16.8)
      ..cubicTo(43.6, 16.8, 47.5, 20.5, 47.5, 25.6)
      ..cubicTo(47.5, 37.4, 32, 47.5, 32, 47.5);
    foreground.strokeWidth = 3;
    canvas.drawPath(heart, foreground);
    final pulse = Path()
      ..moveTo(21.5, 29.5)
      ..lineTo(26.5, 29.5)
      ..lineTo(29.2, 24.2)
      ..lineTo(33.2, 34.5)
      ..lineTo(36.1, 28.2)
      ..lineTo(42.5, 28.2);
    accent.strokeWidth = 2.6;
    canvas.drawPath(pulse, accent);
    final cradle = Path()
      ..moveTo(19, 49.5)
      ..cubicTo(23.2, 52.2, 27.5, 53.2, 32, 53.2)
      ..cubicTo(36.5, 53.2, 40.8, 52.2, 45, 49.5);
    accent.strokeWidth = 2.4;
    canvas.drawPath(cradle, accent);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CaringMateLogoPainter oldDelegate) =>
      darkSurface != oldDelegate.darkSurface;
}

class CaringMateWordmark extends StatelessWidget {
  const CaringMateWordmark({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final title = Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: compact ? 17 : 20,
          height: 1.1,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.onSurface,
          letterSpacing: -0.4,
        ),
        children: [
          const TextSpan(text: 'Caring'),
          TextSpan(text: 'Mate', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
        ],
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CaringMateLogoMark(size: compact ? 34 : 42, darkSurface: Theme.of(context).brightness == Brightness.dark),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            title,
            if (!compact)
              Text('Personal Health & Everyday Care', style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }
}

class ActivitySessionIllustration extends StatelessWidget {
  const ActivitySessionIllustration({
    super.key,
    required this.category,
    this.isRunning = false,
  });

  final ActivityCategory category;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    final palette = switch (category) {
      ActivityCategory.exercises => (const Color(0xFFF0FDF4), const Color(0xFF059669), const Color(0xFF34D399), const Color(0xFFA7F3D0)),
      ActivityCategory.yoga => (const Color(0xFFEEF2FF), const Color(0xFF4F46E5), const Color(0xFF818CF8), const Color(0xFFC7D2FE)),
      ActivityCategory.sports => (const Color(0xFFFFFBEB), const Color(0xFFD97706), const Color(0xFFFBBF24), const Color(0xFFFDE68A)),
    };
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: palette.$1,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.$4.withValues(alpha: 0.8)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(220, 140),
            painter: _ActivityIllustrationPainter(
              category: category,
              primary: palette.$2,
              secondary: palette.$3,
            ),
          ),
          if (isRunning)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(30)),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 8, color: Color(0xFF10B981)),
                    SizedBox(width: 6),
                    Text('Timer active', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActivityIllustrationPainter extends CustomPainter {
  const _ActivityIllustrationPainter({
    required this.category,
    required this.primary,
    required this.secondary,
  });

  final ActivityCategory category;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate((size.width - 220) / 2, (size.height - 140) / 2);
    final ring = Paint()
      ..color = primary.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(const Offset(110, 70), 54, ring);
    ring
      ..color = primary.withValues(alpha: 0.34)
      ..strokeWidth = 2;
    canvas.drawCircle(const Offset(110, 70), 38, ring);

    final solid = Paint()..color = primary;
    final mainStroke = Paint()
      ..color = primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final accentStroke = Paint()
      ..color = secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final baseline = Paint()
      ..color = primary.withValues(alpha: 0.35)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    switch (category) {
      case ActivityCategory.exercises:
        canvas.drawCircle(const Offset(114, 40), 7, solid);
        canvas.drawPath(_path([const Offset(96, 58), const Offset(110, 51), const Offset(124, 61), const Offset(132, 54)]), mainStroke);
        canvas.drawPath(_path([const Offset(110, 51), const Offset(105, 74), const Offset(92, 94)]), mainStroke);
        canvas.drawPath(_path([const Offset(105, 74), const Offset(121, 82), const Offset(128, 98)]), accentStroke);
        canvas.drawLine(const Offset(72, 106), const Offset(148, 106), baseline);
      case ActivityCategory.yoga:
        canvas.drawCircle(const Offset(110, 42), 7, solid);
        canvas.drawLine(const Offset(110, 52), const Offset(110, 78), mainStroke);
        canvas.drawPath(_path([const Offset(86, 68), const Offset(110, 56), const Offset(134, 68)]), accentStroke);
        final seat = Path()..moveTo(91, 92)..cubicTo(98, 83, 122, 83, 129, 92);
        canvas.drawPath(seat, mainStroke);
        canvas.drawLine(const Offset(82, 99), const Offset(138, 99), baseline);
      case ActivityCategory.sports:
        final arc = Path()..moveTo(72, 95)..cubicTo(88, 52, 128, 44, 148, 76);
        _drawDashed(canvas, arc, Paint()..color = secondary..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round);
        canvas.drawCircle(const Offset(112, 68), 18, Paint()..color = primary.withValues(alpha: 0.14));
        canvas.drawCircle(const Offset(112, 68), 18, Paint()..color = primary..style = PaintingStyle.stroke..strokeWidth = 3);
        canvas.drawPath(_path([const Offset(99, 58), const Offset(107, 64), const Offset(107, 72), const Offset(99, 78)]), Paint()..color = primary..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round);
        canvas.drawPath(_path([const Offset(125, 58), const Offset(117, 64), const Offset(117, 72), const Offset(125, 78)]), Paint()..color = primary..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round);
        canvas.drawCircle(const Offset(148, 76), 5, solid);
        canvas.drawLine(const Offset(76, 102), const Offset(144, 102), baseline);
    }
    canvas.restore();
  }

  Path _path(List<Offset> points) => Path()..addPolygon(points, false);

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 5).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ActivityIllustrationPainter oldDelegate) =>
      category != oldDelegate.category || primary != oldDelegate.primary || secondary != oldDelegate.secondary;
}
