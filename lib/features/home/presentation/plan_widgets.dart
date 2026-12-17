import 'package:flutter/material.dart';

import '../../../shared/models/workout.dart';
import '../../exercises/presentation/exercise_list_screen.dart';
import '../../workouts/data/routine_seed.dart';
import '../../workouts/presentation/active_workout_screen.dart';

void _open(BuildContext context, Widget screen) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => screen));

const _title = TextStyle(fontSize: 22, fontWeight: FontWeight.w900);

// Fotos de free-exercise-db (dominio público).
const _db =
    'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises';
const _zonePhotos = {
  'abdomen': 'Crunches/1',
  'pecho': 'Pushups/0',
  'espalda': 'Pullups/1',
  'gluteos': 'Butt_Lift_Bridge/1',
};

/// Entrenamiento del día: foto grande y un botón para empezar.
class TodayCard extends StatelessWidget {
  const TodayCard({super.key, required this.routine});

  final WorkoutRoutine routine;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 250,
        color: const Color(0xFF272E46),
        child: Stack(
          fit: StackFit.expand,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 1.15, end: 1),
              duration: const Duration(milliseconds: 1400),
              curve: Curves.easeOutCubic,
              builder: (_, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Image.network(
                '$_db/Mountain_Climbers/0.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xE6000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    routine.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _title.copyWith(color: Colors.white),
                  ),
                  Text(
                    '${routine.durationMinutes} min, nivel ${routine.level.toLowerCase()}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _open(
                      context,
                      ActiveWorkoutScreen(routine: routine),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Empezar ahora'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Plan por semanas: cada entrenamiento completado marca un día.
class WeekPlanSection extends StatelessWidget {
  const WeekPlanSection({
    super.key,
    required this.done,
    required this.perWeek,
    required this.first,
  });

  final int done;
  final int perWeek;
  final WorkoutRoutine first;

  @override
  Widget build(BuildContext context) {
    final block = done ~/ (perWeek * 3) * perWeek * 3;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Tu plan personalizado', style: _title),
        for (var week = 0; week < 3; week++) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Semana ${block ~/ perWeek + week + 1}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var d = 0; d < perWeek; d++)
                          _day(context, block + week * perWeek + d),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _day(BuildContext context, int i) {
    final colors = Theme.of(context).colorScheme;
    final pool = kRoutineSeed.where((r) => r.level == first.level).toList();
    final start = pool.indexWhere((r) => r.id == first.id);
    final routine = pool[(start + i) % pool.length];
    final isNext = i == done;
    final radius = BorderRadius.circular(12);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: colors.primary.withValues(alpha: isNext ? 0.22 : 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: isNext ? colors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: isNext
              ? () => _open(context, ActiveWorkoutScreen(routine: routine))
              : null,
          child: SizedBox(
            width: 80,
            height: 100,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${i + 1}', style: _title.copyWith(color: colors.primary)),
                Text(
                  routine.muscleGroups.isEmpty
                      ? 'Rutina'
                      : routine.muscleGroups.first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
                const SizedBox(height: 4),
                if (i < done)
                  Icon(Icons.check_circle, size: 20, color: colors.primary)
                else
                  Text(
                    '${routine.durationMinutes} min',
                    style: const TextStyle(fontSize: 11),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjetas por zona. Si existe assets/images/zona_X.jpg se usa como foto.
class TargetZoneSection extends StatelessWidget {
  const TargetZoneSection({super.key});

  static const _zones = [
    ('Abdomen', 'abdomen', Icons.accessibility_new_rounded, Color(0xFF0E8F7E)),
    ('Pecho', 'pecho', Icons.fitness_center_rounded, Color(0xFF3D6BE5)),
    ('Espalda', 'espalda', Icons.rowing_rounded, Color(0xFF7A55D9)),
    ('Glúteos', 'gluteos', Icons.directions_run_rounded, Color(0xFFC64A6E)),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Elige tu zona objetivo', style: _title),
        for (final (name, file, icon, color) in _zones)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                height: 150,
                color: color,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/zona_$file.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Image.network(
                        '$_db/${_zonePhotos[file]}.jpg',
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.3),
                        errorBuilder: (_, _, _) => Align(
                          alignment: const Alignment(-0.8, 0),
                          child: Icon(icon, size: 72, color: Colors.white70),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(20),
                          ),
                        ),
                        child: Text(
                          name,
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: () => _open(
                          context,
                          ExerciseListScreen(initialMuscle: name),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
