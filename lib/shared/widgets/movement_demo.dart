import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Demostraciones esquemáticas locales de movimientos frecuentes.
class MovementDemo extends StatefulWidget {
  const MovementDemo({super.key, required this.exerciseId});
  final String exerciseId;

  static bool supports(String id) => _poses.containsKey(id);

  @override
  State<MovementDemo> createState() => _MovementDemoState();
}

class _MovementDemoState extends State<MovementDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Demostración ilustrada del movimiento',
    child: AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, _) => CustomPaint(
            painter: _MovementPainter(
              widget.exerciseId,
              Curves.easeInOut.transform(_controller.value),
            ),
          ),
        ),
      ),
    ),
  );
}

// Cabeza, hombro, cadera, rodilla, tobillo, codo y muñeca, en vista lateral.
const _poses = <String, (List<Offset>, List<Offset>)>{
  'squat': (
    [
      Offset(160, 26),
      Offset(156, 48),
      Offset(155, 94),
      Offset(160, 132),
      Offset(158, 166),
      Offset(176, 69),
      Offset(189, 55),
    ],
    [
      Offset(165, 59),
      Offset(153, 78),
      Offset(126, 113),
      Offset(160, 130),
      Offset(158, 166),
      Offset(178, 80),
      Offset(195, 67),
    ],
  ),
  'goblet_squat': (
    [
      Offset(160, 26),
      Offset(156, 48),
      Offset(155, 94),
      Offset(160, 132),
      Offset(158, 166),
      Offset(171, 65),
      Offset(168, 51),
    ],
    [
      Offset(165, 59),
      Offset(153, 78),
      Offset(126, 113),
      Offset(160, 130),
      Offset(158, 166),
      Offset(171, 89),
      Offset(165, 78),
    ],
  ),
  'pushup': (
    [
      Offset(237, 66),
      Offset(218, 81),
      Offset(143, 96),
      Offset(92, 108),
      Offset(44, 130),
      Offset(218, 111),
      Offset(224, 139),
    ],
    [
      Offset(238, 108),
      Offset(215, 116),
      Offset(140, 124),
      Offset(91, 133),
      Offset(44, 150),
      Offset(196, 135),
      Offset(224, 155),
    ],
  ),
  'incline_pushup': (
    [
      Offset(224, 43),
      Offset(207, 58),
      Offset(139, 95),
      Offset(94, 122),
      Offset(48, 157),
      Offset(211, 78),
      Offset(224, 96),
    ],
    [
      Offset(229, 67),
      Offset(208, 80),
      Offset(141, 110),
      Offset(94, 133),
      Offset(48, 157),
      Offset(193, 90),
      Offset(224, 96),
    ],
  ),
  'plank': (
    [
      Offset(237, 68),
      Offset(217, 83),
      Offset(143, 100),
      Offset(93, 112),
      Offset(44, 137),
      Offset(218, 119),
      Offset(247, 137),
    ],
    [
      Offset(237, 68),
      Offset(217, 83),
      Offset(143, 100),
      Offset(93, 112),
      Offset(44, 137),
      Offset(218, 119),
      Offset(247, 137),
    ],
  ),
  'glute_bridge': (
    [
      Offset(70, 126),
      Offset(91, 137),
      Offset(150, 149),
      Offset(198, 112),
      Offset(222, 151),
      Offset(113, 149),
      Offset(141, 152),
    ],
    [
      Offset(70, 126),
      Offset(91, 137),
      Offset(148, 109),
      Offset(195, 110),
      Offset(222, 151),
      Offset(113, 149),
      Offset(141, 152),
    ],
  ),
  'lunges': (
    [
      Offset(155, 25),
      Offset(153, 48),
      Offset(151, 94),
      Offset(156, 130),
      Offset(159, 166),
      Offset(165, 71),
      Offset(169, 91),
    ],
    [
      Offset(155, 47),
      Offset(153, 70),
      Offset(145, 111),
      Offset(186, 118),
      Offset(194, 166),
      Offset(165, 91),
      Offset(169, 110),
    ],
  ),
  'mountain_climbers': (
    [
      Offset(237, 66),
      Offset(218, 81),
      Offset(143, 96),
      Offset(92, 108),
      Offset(44, 130),
      Offset(218, 111),
      Offset(224, 139),
    ],
    [
      Offset(237, 66),
      Offset(218, 81),
      Offset(143, 96),
      Offset(164, 115),
      Offset(120, 139),
      Offset(218, 111),
      Offset(224, 139),
    ],
  ),
};

class _MovementPainter extends CustomPainter {
  _MovementPainter(this.id, this.t);
  final String id;
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF1F6FA),
    );
    canvas.save();
    canvas.scale(size.width / 320, size.height / 180);
    final floor = Paint()
      ..color = const Color(0xFFD7E5ED)
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(20, 166), const Offset(300, 166), floor);
    if (id == 'incline_pushup') {
      final bench = Paint()..color = const Color(0xFF8194A5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(216, 97, 40, 7),
          const Radius.circular(3),
        ),
        bench,
      );
      canvas.drawRect(const Rect.fromLTWH(230, 104, 8, 60), bench);
      canvas.drawRect(const Rect.fromLTWH(219, 160, 30, 5), bench);
    }
    final pose = _poses[id]!;
    final p = List.generate(7, (i) => Offset.lerp(pose.$1[i], pose.$2[i], t)!);
    final head = p[0],
        shoulder = p[1],
        hip = p[2],
        knee = p[3],
        ankle = p[4],
        elbow = p[5],
        wrist = p[6];
    final skin = Paint()
      ..color = const Color(0xFFE9AA83)
      ..strokeCap = StrokeCap.round;
    void segment(Offset a, Offset b, double width, Color color) =>
        canvas.drawLine(
          a,
          b,
          Paint()
            ..color = color
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round,
        );
    const skinColor = Color(0xFFE9AA83),
        shirt = Color(0xFF168FB6),
        shorts = Color(0xFF23394B);
    // Una segunda extremidad ligeramente desplazada da profundidad a la figura.
    const back = Offset(-5, -3);
    segment(hip + back, knee + back, 13, shorts);
    segment(knee + back, ankle + back, 9, const Color(0xFFCA8C70));
    segment(shoulder + back, elbow + back, 9, const Color(0xFFCA8C70));
    segment(elbow + back, wrist + back, 8, const Color(0xFFCA8C70));
    segment(hip, knee, 15, shorts);
    segment(knee, ankle, 10, skinColor);
    segment(ankle, ankle + const Offset(8, 1), 8, shorts);
    final delta = hip - shoulder;
    final length = math.max(delta.distance, 1.0);
    final normal = Offset(-delta.dy / length, delta.dx / length);
    final torso = Path()
      ..moveTo((shoulder + normal * 12).dx, (shoulder + normal * 12).dy)
      ..lineTo((hip + normal * 9).dx, (hip + normal * 9).dy)
      ..lineTo((hip - normal * 9).dx, (hip - normal * 9).dy)
      ..lineTo((shoulder - normal * 12).dx, (shoulder - normal * 12).dy)
      ..close();
    canvas.drawPath(torso, Paint()..color = shirt);
    segment(shoulder, elbow, 10, skinColor);
    segment(elbow, wrist, 8, skinColor);
    segment(shoulder, head, 8, skinColor);
    canvas.drawCircle(head, 12, skin);
    canvas.drawArc(
      Rect.fromCircle(center: head - const Offset(1, 3), radius: 12),
      math.pi,
      math.pi,
      true,
      Paint()..color = shorts,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MovementPainter oldDelegate) =>
      id != oldDelegate.id || t != oldDelegate.t;
}
