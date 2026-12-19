import 'package:flutter/material.dart';

import '../../../shared/models/exercise.dart';
import '../../../shared/models/workout.dart';
import '../../exercises/data/exercise_seed.dart';
import '../../exercises/presentation/exercise_list_screen.dart';
import '../../workouts/data/routine_seed.dart';
import '../../workouts/presentation/active_workout_screen.dart';

void _open(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

const _title = TextStyle(fontSize: 22, fontWeight: FontWeight.w900);

// Fotos de free-exercise-db (dominio público).
const _db =
    'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises';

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
                    onPressed: () =>
                        _open(context, ActiveWorkoutScreen(routine: routine)),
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

/// Plan orientativo de tres semanas, con actividad registrada por fecha.
class WeekPlanSection extends StatelessWidget {
  const WeekPlanSection({
    super.key,
    required this.sessions,
    required this.perWeek,
    required this.first,
  });

  final List<WorkoutSession> sessions;
  final int perWeek;
  final WorkoutRoutine first;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final frequency = perWeek.clamp(1, 7);
    final pool = kRoutineSeed.where((r) => r.level == first.level).toList();
    final start = pool.indexWhere((r) => r.id == first.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Tu plan personalizado', style: _title),
        const SizedBox(height: 4),
        Text(
          'Plan orientativo según tu nivel y frecuencia',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        for (var week = 0; week < 3; week++) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    week == 0 ? 'Esta semana' : 'Semana siguiente +$week',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var slot = 0; slot < frequency; slot++)
                          _day(
                            context,
                            monday.add(
                              Duration(
                                days: week * 7 + (slot * 7 ~/ frequency),
                              ),
                            ),
                            pool[(start + week * frequency + slot) %
                                pool.length],
                            today,
                          ),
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

  Widget _day(
    BuildContext context,
    DateTime date,
    WorkoutRoutine routine,
    DateTime today,
  ) {
    final colors = Theme.of(context).colorScheme;
    final complete = sessions.any(
      (s) =>
          s.startedAt.year == date.year &&
          s.startedAt.month == date.month &&
          s.startedAt.day == date.day,
    );
    final isToday = date == today;
    final radius = BorderRadius.circular(14);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: colors.primary.withValues(alpha: isToday ? .18 : .07),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: isToday ? colors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () => _open(context, ActiveWorkoutScreen(routine: routine)),
          child: SizedBox(
            width: 92,
            height: 106,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  const [
                    'Lun',
                    'Mar',
                    'Mié',
                    'Jue',
                    'Vie',
                    'Sáb',
                    'Dom',
                  ][date.weekday - 1],
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '${date.day}/${date.month}',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 5),
                if (complete)
                  Icon(Icons.check_circle_rounded, color: colors.primary)
                else
                  Text(
                    '${routine.durationMinutes} min',
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Accesos a la biblioteca por zona muscular.
class TargetZoneSection extends StatelessWidget {
  const TargetZoneSection({super.key});

  static const _zones = [
    ('Abdomen', Color(0xFF31D6B1), Icons.grid_3x3_rounded),
    ('Pecho', Color(0xFF58A5FF), Icons.fitness_center_rounded),
    ('Espalda', Color(0xFF9A83FF), Icons.accessibility_new_rounded),
    ('Brazos', Color(0xFFFFA65D), Icons.front_hand_rounded),
    ('Piernas', Color(0xFFFF7892), Icons.directions_run_rounded),
    ('Glúteos', Color(0xFFDE7CED), Icons.self_improvement_rounded),
  ];

  bool _matches(String zone, String group) => switch (zone) {
    'Brazos' => const ['Bíceps', 'Tríceps', 'Antebrazos'].contains(group),
    'Piernas' => const [
      'Piernas',
      'Cuádriceps',
      'Isquiotibiales',
      'Pantorrillas',
    ].contains(group),
    _ => group == zone,
  };

  Iterable<Exercise> _exercisesIn(String zone) =>
      kExerciseSeed.where((e) => _matches(zone, e.muscleGroup));

  int _count(String zone) => _exercisesIn(zone).length;

  /// Nivel mayoritario real del catálogo para esa zona.
  String _level(String zone) {
    final counts = <String, int>{};
    for (final exercise in _exercisesIn(zone)) {
      final level = exercise.difficulty;
      counts[level] = (counts[level] ?? 0) + 1;
    }
    if (counts.isEmpty) return 'TODOS LOS NIVELES';
    final best = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return best.key.toUpperCase();
  }

  /// Foto real del catálogo (Unsplash) representativa de la zona.
  String _photo(String zone) {
    final id = switch (zone) {
      'Abdomen' => 'crunch',
      'Pecho' => 'pushup',
      'Espalda' => 'dumbbell_row',
      'Brazos' => 'bicep_curl',
      'Piernas' => 'squat',
      'Glúteos' => 'glute_bridge',
      _ => 'pushup',
    };
    return kExerciseSeed.firstWhere((e) => e.id == id).imageUrl ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Elige tu zona objetivo', style: _title),
        const SizedBox(height: 4),
        Text(
          'Explora movimientos por grupo muscular',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 640 ? 3 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _zones.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
              ),
              itemBuilder: (context, i) {
                final (name, accent, icon) = _zones[i];
                return _zoneTile(context, name, accent, icon);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _zoneTile(
    BuildContext context,
    String name,
    Color accent,
    IconData icon,
  ) {
    final count = _count(name);
    return Semantics(
      button: true,
      label: 'Explorar $count ejercicios de $name',
      child: Material(
        color: const Color(0xFF15273B),
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context, ExerciseListScreen(initialMuscle: name)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                _photo(name),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(color: accent.withValues(alpha: .35)),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x66000000), Color(0xEE000000)],
                  ),
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: .25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 19),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .7,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$count ejercicios · ${_level(name)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
