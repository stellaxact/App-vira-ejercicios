import 'package:flutter/material.dart';

import '../models/workout.dart';

/// Ilustración vectorial local para que las rutinas tengan una portada fiable,
/// incluso cuando el dispositivo está sin conexión.
class RoutineArtwork extends StatelessWidget {
  const RoutineArtwork({
    super.key,
    required this.routine,
    this.width = double.infinity,
    this.height = 180,
    this.child,
  });

  final WorkoutRoutine routine;
  final double width;
  final double height;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(routine.goal);
    final compact = height < 140;
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(compact ? 18 : 26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Positioned(
              right: compact ? -18 : -34,
              top: compact ? -20 : -44,
              child: _orb(
                compact ? 94 : 190,
                Colors.white.withValues(alpha: .12),
              ),
            ),
            Positioned(
              right: compact ? 8 : 24,
              bottom: compact ? -34 : -70,
              child: _orb(
                compact ? 76 : 152,
                Colors.black.withValues(alpha: .08),
              ),
            ),
            Positioned(
              right: compact ? 9 : 38,
              top: compact ? 14 : 30,
              child: Icon(
                _icon(routine),
                size: compact ? 48 : 94,
                color: Colors.white.withValues(alpha: .92),
                shadows: const [
                  Shadow(
                    color: Colors.black26,
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
            ),
            if (child != null) Positioned.fill(child: child!),
          ],
        ),
      ),
    );
  }

  Widget _orb(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  IconData _icon(WorkoutRoutine routine) {
    final text = '${routine.goal} ${routine.name}'.toLowerCase();
    if (text.contains('pierna') ||
        text.contains('glúte') ||
        text.contains('glute')) {
      return Icons.directions_walk_rounded;
    }
    if (text.contains('cardio') ||
        text.contains('hiit') ||
        text.contains('resistencia')) {
      return Icons.bolt_rounded;
    }
    if (text.contains('core') || text.contains('abdomen')) {
      return Icons.self_improvement_rounded;
    }
    return Icons.fitness_center_rounded;
  }

  List<Color> _colors(String goal) {
    final text = goal.toLowerCase();
    if (text.contains('grasa') || text.contains('cardio')) {
      return const [Color(0xFFFF8A65), Color(0xFFEF476F)];
    }
    if (text.contains('hipertrofia') || text.contains('masa')) {
      return const [Color(0xFF4F7DF3), Color(0xFF6650C8)];
    }
    if (text.contains('fuerza')) {
      return const [Color(0xFF08A88A), Color(0xFF087F8C)];
    }
    return const [Color(0xFF3289F5), Color(0xFF36B7D8)];
  }
}
