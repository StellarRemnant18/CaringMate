
import 'package:flutter/material.dart';

class CaringMateSplash extends StatelessWidget {
  const CaringMateSplash({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF132226)
        : const Color(0xFFE8F8F2);

    final watermarkColor = isDark
        ? const Color(0xFF4C8F83)
        : const Color(0xFF78BDAA);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _HeartWatermarkPainter(
              color: watermarkColor.withValues(alpha: 0.10),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/branding/caringmate_logo.png',
                  width: 156,
                  height: 156,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 18),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Caring',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextSpan(
                        text: 'Mate',
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFF65C9AE)
                              : const Color(0xFF0F766E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeartWatermarkPainter extends CustomPainter {
  const _HeartWatermarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final heart = Path()
      ..moveTo(0, -70)
      ..cubicTo(-105, -155, -205, -40, 0, 105)
      ..cubicTo(205, -40, 105, -155, 0, -70);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(1.65);
    canvas.drawPath(heart, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant _HeartWatermarkPainter oldDelegate,
  ) {
    return oldDelegate.color != color;
  }
}
