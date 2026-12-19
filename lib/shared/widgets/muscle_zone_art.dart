import 'package:flutter/material.dart';

/// Ilustración vectorial de una figura humana con la zona objetivo resaltada.
class MuscleZoneArt extends StatelessWidget {
  const MuscleZoneArt({super.key, required this.zone, required this.accent});
  final String zone;
  final Color accent;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _MusclePainter(zone, accent),
    size: const Size(160, 200),
  );
}

class _MusclePainter extends CustomPainter {
  _MusclePainter(this.zone, this.accent);
  final String zone;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 160, size.height / 200);
    final body = Path()
      ..moveTo(68, 32)
      ..lineTo(65, 40)
      ..cubicTo(51, 39, 41, 44, 36, 53)
      ..lineTo(25, 82)
      ..lineTo(17, 106)
      ..quadraticBezierTo(15, 114, 20, 117)
      ..lineTo(25, 114)
      ..lineTo(40, 91)
      ..lineTo(50, 70)
      ..quadraticBezierTo(52, 82, 55, 96)
      ..lineTo(52, 113)
      ..quadraticBezierTo(48, 123, 51, 136)
      ..lineTo(57, 166)
      ..lineTo(55, 188)
      ..quadraticBezierTo(54, 195, 62, 196)
      ..lineTo(70, 195)
      ..lineTo(72, 185)
      ..lineTo(75, 157)
      ..lineTo(80, 133)
      ..lineTo(85, 157)
      ..lineTo(88, 185)
      ..lineTo(90, 195)
      ..lineTo(98, 196)
      ..quadraticBezierTo(106, 195, 105, 188)
      ..lineTo(103, 166)
      ..lineTo(109, 136)
      ..quadraticBezierTo(112, 123, 108, 113)
      ..lineTo(105, 96)
      ..quadraticBezierTo(108, 82, 110, 70)
      ..lineTo(120, 91)
      ..lineTo(135, 114)
      ..lineTo(140, 117)
      ..quadraticBezierTo(145, 114, 143, 106)
      ..lineTo(135, 82)
      ..lineTo(124, 53)
      ..cubicTo(119, 44, 109, 39, 95, 40)
      ..lineTo(92, 32)
      ..close();
    final silhouette = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF8397AA), Color(0xFF43586E), Color(0xFF263B50)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(const Rect.fromLTWH(15, 32, 130, 164));
    canvas.drawPath(body, silhouette);
    canvas.drawOval(
      const Rect.fromLTWH(67, 5, 26, 32),
      Paint()..color = const Color(0xFF8295A7),
    );
    final detail = Paint()
      ..color = const Color(0xFF22374B).withValues(alpha: .55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    void line(List<Offset> points) {
      final p = Path()..moveTo(points.first.dx, points.first.dy);
      for (final v in points.skip(1)) {
        p.lineTo(v.dx, v.dy);
      }
      canvas.drawPath(p, detail);
    }

    line(const [Offset(80, 43), Offset(80, 107)]);
    line(const [Offset(52, 61), Offset(65, 65), Offset(79, 60)]);
    line(const [Offset(108, 61), Offset(95, 65), Offset(81, 60)]);
    line(const [
      Offset(57, 111),
      Offset(69, 119),
      Offset(80, 130),
      Offset(91, 119),
      Offset(103, 111),
    ]);
    line(const [Offset(62, 137), Offset(67, 155), Offset(64, 177)]);
    line(const [Offset(98, 137), Offset(93, 155), Offset(96, 177)]);
    final glow = Paint()..color = accent.withValues(alpha: .82);
    void mark(double x, double y, double w, double h) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(w / 2),
      ),
      glow,
    );
    switch (zone) {
      case 'Pecho':
        mark(54, 47, 24, 15);
        mark(82, 47, 24, 15);
      case 'Abdomen':
        for (var y = 68.0; y < 101; y += 12) {
          mark(68, y, 10, 9);
          mark(82, y, 10, 9);
        }
      case 'Espalda':
        mark(54, 47, 22, 38);
        mark(84, 47, 22, 38);
      case 'Brazos':
        mark(34, 55, 11, 24);
        mark(115, 55, 11, 24);
      case 'Piernas':
        mark(55, 124, 17, 32);
        mark(88, 124, 17, 32);
      case 'Glúteos':
        mark(54, 106, 24, 20);
        mark(82, 106, 24, 20);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MusclePainter oldDelegate) =>
      zone != oldDelegate.zone || accent != oldDelegate.accent;
}
