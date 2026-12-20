import 'package:flutter/material.dart';
import '../../../shared/widgets/exercise_media.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_system.dart';
import '../../../shared/models/exercise.dart';
import '../../../shared/models/workout.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../../shared/widgets/routine_artwork.dart';
import '../../exercises/data/exercise_seed.dart';
import '../../exercises/presentation/exercise_detail_screen.dart';
import 'live_workout_screen.dart';

class RoutineDetailScreen extends ConsumerWidget {
  const RoutineDetailScreen({super.key, required this.routine});
  final WorkoutRoutine routine;

  Exercise? _find(String id) {
    try {
      return kExerciseSeed.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  int get _totalSets =>
      routine.exercises.fold(0, (a, e) => a + e.sets);

  int get _estimatedSeconds => routine.exercises.fold<int>(
        0,
        (total, e) =>
            total +
            e.sets *
                ((e.durationSeconds ?? e.reps * 3) + e.restSeconds),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          routine.name,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: false,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
          decoration: BoxDecoration(
            color: colors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .09),
                blurRadius: 18,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${routine.durationMinutes} min · ${routine.exercises.length} ejercicios · $_totalSets series',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LiveWorkoutScreen(routine: routine),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('INICIO EN VIVO'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(58),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          // Header grande de la rutina
          SliverAppBar(
            expandedHeight: 300,
            floating: false,
            pinned: false,
            automaticallyImplyLeading: false,
            leading: const SizedBox.shrink(),
            backgroundColor: colors.surface,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  RoutineArtwork(
                    routine: routine,
                    height: 300,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xCC101820)],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: VyroDesign.spaceL,
                    right: VyroDesign.spaceL,
                    bottom: VyroDesign.spaceL,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: VyroDesign.spaceM,
                                vertical: VyroDesign.spaceS,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(
                                  VyroDesign.radiusFull,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.access_time_rounded,
                                    size: 16,
                                    color: colors.onPrimary,
                                  ),
                                  const SizedBox(width: VyroDesign.spaceS),
                                  Text(
                                    '${routine.durationMinutes} min',
                                    style: const TextStyle(
                                      color: VyroDesign.vyroWhite,
                                      fontSize: VyroDesign.textCaption,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: VyroDesign.spaceM),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: VyroDesign.spaceM,
                                vertical: VyroDesign.spaceS,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(
                                  VyroDesign.radiusFull,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.fitness_center_rounded,
                                    size: 16,
                                    color: colors.onPrimary,
                                  ),
                                  const SizedBox(width: VyroDesign.spaceS),
                                  Text(
                                    routine.level,
                                    style: const TextStyle(
                                      color: VyroDesign.vyroWhite,
                                      fontSize: VyroDesign.textCaption,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: VyroDesign.spaceL),
                        Text(
                          'DÍA 1',
                          style: TextStyle(
                            color: colors.primary.withValues(alpha: .9),
                            fontSize: VyroDesign.textSmall,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.6,
                          ),
                        ),
                        const SizedBox(height: VyroDesign.spaceS),
                        Text(
                          routine.name.toUpperCase(),
                          style: const TextStyle(
                            fontSize: VyroDesign.textHeadline,
                            fontWeight: FontWeight.w900,
                            color: VyroDesign.vyroWhite,
                            height: 1.05,
                            letterSpacing: .4,
                          ),
                        ),
                        const SizedBox(height: VyroDesign.spaceS),
                        Text(
                          routine.description,
                          style: const TextStyle(
                            fontSize: VyroDesign.textBody,
                            color: VyroDesign.vyroWhite,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Información de la rutina
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              VyroDesign.spaceL,
              VyroDesign.spaceM,
              VyroDesign.spaceL,
              VyroDesign.spaceM,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: VyroDesign.spaceS),
                      Text(
                        '${routine.durationMinutes} min',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(width: VyroDesign.spaceL),
                      Icon(
                        Icons.fitness_center_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: VyroDesign.spaceS),
                      Text(
                        '${routine.exercises.length} ejercicios',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const Spacer(),
                      Text(
                        routine.goal.toUpperCase(),
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: VyroDesign.textSmall,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: VyroDesign.spaceL),
                  Text(
                    'Equipamiento necesario',
                    style: context.titleMedium.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: VyroDesign.spaceM),
                  Wrap(
                    spacing: VyroDesign.spaceM,
                    runSpacing: VyroDesign.spaceM,
                    children: [
                      for (final eq in routine.equipment)
                        VyroChip(
                          label: eq,
                          selected: false,
                          onSelected: (_) {},
                          icon: _equipmentIcon(eq),
                        ),
                    ],
                  ),
                  const SizedBox(height: VyroDesign.spaceXxl),
                ],
              ),
            ),
          ),

          // vista previa del primer ejercicio y del tiempo real de la sesión
          if (routine.exercises.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: VyroDesign.spaceL,
                ),
                child: _StartPreview(
                  exercise: _find(routine.exercises.first.exerciseId),
                  fallbackName: routine.exercises.first.exerciseId,
                  sets: _totalSets,
                  seconds: _estimatedSeconds,
                  exerciseCount: routine.exercises.length,
                ),
              ),
            ),
          const SliverPadding(padding: EdgeInsets.only(top: VyroDesign.spaceL)),

          // Lista de ejercicios con "Qué sigue"
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VyroDesign.spaceL,
              ),
              child: VyroSectionHeader(
                title: 'Ejercicios de la rutina',
                subtitle: '${routine.exercises.length} ejercicios en orden',
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(top: VyroDesign.spaceM)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: VyroDesign.spaceL),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, i) {
                final re = routine.exercises[i];
                final ex = _find(re.exerciseId);
                final isLast = i == routine.exercises.length - 1;
                return _RoutineExerciseTile(
                  index: i + 1,
                  exercise: re,
                  exerciseModel: ex,
                  isLast: isLast,
                  onTap: ex != null
                      ? () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ExerciseDetailScreen(exercise: ex),
                          ),
                        )
                      : null,
                );
              }, childCount: routine.exercises.length),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.only(bottom: VyroDesign.spaceXxl),
          ),
        ],
      ),
    );
  }

  IconData _equipmentIcon(String eq) {
    return switch (eq) {
      'Peso corporal' => Icons.self_improvement,
      'Mancuernas' => Icons.fitness_center,
      'Barra' => Icons.bar_chart,
      'Discos' => Icons.fitness_center,
      'Banco' => Icons.bed,
      'Bandas elásticas' => Icons.accessibility_new,
      'Barra de dominadas' => Icons.horizontal_rule,
      'Kettlebell' => Icons.sports_gymnastics,
      'Máquinas' => Icons.monitor,
      'Cuerda' => Icons.directions_run,
      _ => Icons.fitness_center,
    };
  }
}

/// Vista previa de cada movimiento antes de empezar.
class _RoutineExerciseTile extends StatelessWidget {
  const _RoutineExerciseTile({
    required this.index,
    required this.exercise,
    required this.exerciseModel,
    required this.isLast,
    this.onTap,
  });

  final int index;
  final RoutineExercise exercise;
  final Exercise? exerciseModel;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final model = exerciseModel;
    final target = exercise.durationSeconds != null
        ? '${exercise.durationSeconds} s'
        : '×${exercise.reps}';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  '$index',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 86,
                  height: 72,
                  child: model == null
                      ? Icon(
                          Icons.fitness_center_rounded,
                          color: colors.primary,
                        )
                      : Image.network(
                          exerciseImageUrl(model.id, model.imageUrl ?? ''),
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => ColoredBox(
                            color: colors.primaryContainer,
                            child: Icon(
                              Icons.fitness_center_rounded,
                              color: colors.primary,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      model?.name ?? exercise.exerciseId,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${exercise.sets} series · ${exercise.restSeconds} s descanso',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    target,
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${exercise.sets} series',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Resumen visual antes de empezar: qué verás primero y cuánto durará.
class _StartPreview extends StatelessWidget {
  const _StartPreview({
    required this.exercise,
    required this.fallbackName,
    required this.sets,
    required this.seconds,
    required this.exerciseCount,
  });

  final Exercise? exercise;
  final String fallbackName;
  final int sets;
  final int seconds;
  final int exerciseCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return VyroCard(
      padding: const EdgeInsets.all(VyroDesign.spaceL),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
            child: SizedBox(
              width: 76,
              height: 76,
              child: exercise == null
                  ? ColoredBox(
                      color: colors.primaryContainer,
                      child: Icon(
                        Icons.fitness_center_rounded,
                        color: colors.primary,
                      ),
                    )
                  : Image.network(
                      exerciseImageUrl(exercise!.id, exercise!.imageUrl ?? ''),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: colors.primaryContainer,
                        child: Icon(
                          Icons.fitness_center_rounded,
                          color: colors.primary,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: VyroDesign.spaceM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PRIMER EJERCICIO',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  exercise?.name ?? fallbackName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$exerciseCount ejercicios · $sets series · ${(seconds / 60).round()} min aprox.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.graphic_eq_rounded, color: colors.primary),
        ],
      ),
    );
  }
}
