// P-0.2 · [PASTEL ARKA PLAN DESENİ] — Zarif pastel renk geçişi ve ince geometrik arka plan motifi.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// Ekranlara derinlik kazandıran, düşük kontrastlı zarif pastel arka plan.
/// Yumuşak krem–pudra pembe geçiş, hafif pastel haleler ve ince kemer/yıldız deseni çizer.
class PastelBackdrop extends StatelessWidget {
  const PastelBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _PastelPatternPainter(),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _PastelPatternPainter extends CustomPainter {
  const _PastelPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Sıcak inci krem -> pudra gül -> şampanya geçişli yumuşak zemin
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFFCF9),
          Color(0xFFFDF2F4),
          Color(0xFFFAF3EE),
          Color(0xFFFBF0F4),
        ],
        stops: [0.0, 0.38, 0.72, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // 2. Köşelerde yumuşak pastel suluboya haleleri (düz görüntüyü kırar)
    _drawSoftOrb(
      canvas,
      center: Offset(size.width * 0.92, size.height * 0.14),
      radius: size.width * 0.56,
      color: const Color(0xFFF7CBD6),
      opacity: 0.32,
    );
    _drawSoftOrb(
      canvas,
      center: Offset(size.width * 0.08, size.height * 0.48),
      radius: size.width * 0.52,
      color: const Color(0xFFF6E2D6),
      opacity: 0.30,
    );
    _drawSoftOrb(
      canvas,
      center: Offset(size.width * 0.85, size.height * 0.82),
      radius: size.width * 0.54,
      color: const Color(0xFFE9DEF4),
      opacity: 0.28,
    );
    _drawSoftOrb(
      canvas,
      center: Offset(size.width * 0.18, size.height * 0.92),
      radius: size.width * 0.40,
      color: const Color(0xFFF9D5DF),
      opacity: 0.24,
    );

    // 3. Zarif butik kemer/yelpaze (art-deco scallop) çizgi motifi
    const cellW = 76.0;
    const cellH = 44.0;
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..color = AppColors.brandForest.withValues(alpha: 0.10);

    final fineArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65
      ..color = AppColors.brandSand.withValues(alpha: 0.16);

    final dotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = AppColors.brandForest.withValues(alpha: 0.11);

    final sparklePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = AppColors.actionIndigo.withValues(alpha: 0.11);

    final rows = (size.height / cellH).ceil() + 2;
    final cols = (size.width / cellW).ceil() + 2;

    for (var r = -1; r < rows; r++) {
      final offsetX = r.isOdd ? cellW / 2 : 0.0;
      final cy = r * cellH;
      for (var c = -1; c < cols; c++) {
        final cx = c * cellW + offsetX;
        final archRect = Rect.fromCenter(
          center: Offset(cx, cy),
          width: cellW * 0.88,
          height: cellW * 0.88,
        );
        canvas.drawArc(archRect, math.pi, math.pi, false, arcPaint);

        // İç içe ince ikinci kemer
        final innerRect = Rect.fromCenter(
          center: Offset(cx, cy),
          width: cellW * 0.56,
          height: cellW * 0.56,
        );
        canvas.drawArc(innerRect, math.pi, math.pi, false, fineArcPaint);

        // Kesişimlerde küçük zarif inci nokta veya 4 köşeli yıldız
        if ((r + c) % 3 == 0) {
          _drawFourPointSparkle(
            canvas,
            Offset(cx, cy - cellW * 0.44),
            3.2,
            sparklePaint,
          );
        } else {
          canvas.drawCircle(
            Offset(cx, cy - cellW * 0.44),
            1.25,
            dotPaint,
          );
        }
      }
    }
  }

  void _drawSoftOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
    required double opacity,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: opacity),
          color.withValues(alpha: opacity * 0.35),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  void _drawFourPointSparkle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final inner = radius * 0.28;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + inner, center.dy - inner)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx + inner, center.dy + inner)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - inner, center.dy + inner)
      ..lineTo(center.dx - radius, center.dy)
      ..lineTo(center.dx - inner, center.dy - inner)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
