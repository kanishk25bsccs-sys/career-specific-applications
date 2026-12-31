import 'package:flutter/material.dart';

class CareerLogo extends StatelessWidget {
  const CareerLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Career growth logo',
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: _CareerLogoPainter(),
        ),
      ),
    );
  }
}

class _CareerLogoPainter extends CustomPainter {
  static const _green = Color(0xFF167A4A);
  static const _deepGreen = Color(0xFF123D2A);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100);

    final background = Paint()..color = _green;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 100),
        const Radius.circular(28),
      ),
      background,
    );

    final white = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final book = Path()
      ..moveTo(16, 66)
      ..cubicTo(29, 61, 41, 63, 50, 70)
      ..cubicTo(59, 63, 71, 61, 84, 66)
      ..lineTo(84, 84)
      ..cubicTo(71, 80, 59, 82, 50, 89)
      ..cubicTo(41, 82, 29, 80, 16, 84)
      ..close();
    canvas.drawPath(book, white);

    final stem = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(50, 69), const Offset(50, 47), stem);

    final leaf = Path()
      ..moveTo(50, 52)
      ..cubicTo(50, 37, 61, 25, 80, 22)
      ..cubicTo(79, 39, 69, 51, 50, 56)
      ..close();
    canvas.drawPath(leaf, white);

    final vein = Paint()
      ..color = _deepGreen
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(54, 48), const Offset(72, 30), vein);
    canvas.drawLine(const Offset(50, 76), const Offset(50, 88), vein);
    canvas.drawLine(const Offset(23, 71), const Offset(23, 79), vein);
    canvas.drawLine(const Offset(77, 71), const Offset(77, 79), vein);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CareerLogoPainter oldDelegate) => false;
}
