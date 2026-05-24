import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/theme.dart';

/// Inline logo widget — use anywhere in the app (AppBar, splash, about).
class FolioLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const FolioLogo({super.key, this.size = 36, this.showText = true});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon mark
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: kPrimary,
              borderRadius: BorderRadius.circular(size * 0.22),
            ),
            child: CustomPaint(painter: _BookPainter()),
          ),
          if (showText) ...[
            SizedBox(width: size * 0.25),
            Text(
              'Folio',
              style: GoogleFonts.playfairDisplay(
                fontSize: size * 0.65,
                fontWeight: FontWeight.w700,
                color: kInk,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ],
      );
}

/// Standalone square icon — handy for splash screens or settings pages.
class FolioIcon extends StatelessWidget {
  final double size;

  const FolioIcon({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: kPrimary,
          borderRadius: BorderRadius.circular(size * 0.22),
          boxShadow: [
            BoxShadow(
              color: kPrimary.withOpacity(0.35),
              blurRadius: size * 0.25,
              offset: Offset(0, size * 0.08),
            ),
          ],
        ),
        child: CustomPaint(painter: _BookPainter()),
      );
}

// ── Painter ──────────────────────────────────────────────────────────────────

class _BookPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = Colors.white.withOpacity(0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    final cx = w / 2;
    final top    = h * 0.18;
    final bottom = h * 0.82;
    final spineX = cx;
    final leftX  = w * 0.15;
    final rightX = w * 0.85;
    final topCurve = h * 0.24;

    // Left page fill
    final leftPath = Path()
      ..moveTo(spineX, top)
      ..quadraticBezierTo(cx - w * 0.1, topCurve, leftX, h * 0.28)
      ..lineTo(leftX, bottom)
      ..lineTo(spineX, bottom - h * 0.04)
      ..close();
    canvas.drawPath(leftPath, fillPaint);

    // Right page fill
    final rightPath = Path()
      ..moveTo(spineX, top)
      ..quadraticBezierTo(cx + w * 0.1, topCurve, rightX, h * 0.28)
      ..lineTo(rightX, bottom)
      ..lineTo(spineX, bottom - h * 0.04)
      ..close();
    canvas.drawPath(rightPath, fillPaint);

    // Left page outline
    final leftStroke = Path()
      ..moveTo(spineX, top)
      ..quadraticBezierTo(cx - w * 0.1, topCurve, leftX, h * 0.28)
      ..lineTo(leftX, bottom)
      ..lineTo(spineX, bottom - h * 0.04);
    canvas.drawPath(leftStroke, strokePaint);

    // Right page outline
    final rightStroke = Path()
      ..moveTo(spineX, top)
      ..quadraticBezierTo(cx + w * 0.1, topCurve, rightX, h * 0.28)
      ..lineTo(rightX, bottom)
      ..lineTo(spineX, bottom - h * 0.04);
    canvas.drawPath(rightStroke, strokePaint);

    // Spine
    canvas.drawLine(Offset(spineX, top), Offset(spineX, bottom - h * 0.04), strokePaint);

    // Lines on left page (text lines)
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.45)
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 3; i++) {
      final y = h * 0.44 + i * h * 0.12;
      canvas.drawLine(
        Offset(leftX + w * 0.06, y),
        Offset(spineX - w * 0.06, y),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
