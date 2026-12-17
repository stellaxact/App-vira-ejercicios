import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_system.dart';
import '../../../shared/models/exercise.dart';
import '../../../shared/models/workout.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../../shared/widgets/routine_artwork.dart';
import '../../exercises/data/exercise_seed.dart';
import '../../exercises/presentation/exercise_detail_screen.dart';
import 'active_workout_screen.dart';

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
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¿Listo para empezar?',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${routine.exercises.length} ejercicios · ${routine.durationMinutes} min',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ActiveWorkoutScreen(routine: routine),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Empezar'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(150, 54),
                  textStyle: const TextStyle(fontWeight: FontWeight.w900),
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
                          routine.name,
                          style: const TextStyle(
                            fontSize: VyroDesign.textHero,
                            fontWeight: FontWeight.w900,
                            color: VyroDesign.vyroWhite,
                            height: 1.05,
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
                  Text(
                    'Acerca de esta rutina',
                    style: context.titleMedium.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: VyroDesign.spaceM),
                  VyroCard(
                    padding: const EdgeInsets.all(VyroDesign.spaceL),
                    child: Row(
                      children: [
                        Expanded(
                          child: VyroMetricPill(
                            label: 'Ejercicios',
                            value: '${routine.exercises.length}',
                            icon: Icons.fitness_center_rounded,
                          ),
                        ),
                        const SizedBox(width: VyroDesign.spaceM),
                        Expanded(
                          child: VyroMetricPill(
                            label: 'Duración',
                            value: '${routine.durationMinutes} min',
                            icon: Icons.timer_rounded,
                          ),
                        ),
                        const SizedBox(width: VyroDesign.spaceM),
                        Expanded(
                          child: VyroMetricPill(
                            label: 'Objetivo',
                            value: routine.goal,
                            icon: Icons.flag_rounded,
                          ),
                        ),
                      ],
                    ),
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

/// Tarjeta de ejercicio dentro de la rutina con "qué sigue"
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: VyroDesign.spaceM),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(VyroDesign.spaceL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
                    ),
                    child: Center(
                      child: Text(
                        '$index',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: Colors.black87,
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
                          exerciseModel?.name ?? exercise.exerciseId,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: VyroDesign.textLarge,
                          ),
                        ),
                        const SizedBox(height: VyroDesign.spaceXs),
                        Text(
                          '${exercise.sets} series x ${exercise.reps > 0 ? '${exercise.reps} reps' : '${exercise.durationSeconds ?? 30}s'}',
                          style: context.bodySmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VyroDesign.spaceM,
                        vertical: VyroDesign.spaceS,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                          VyroDesign.radiusFull,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 12,
                            color: Colors.black87,
                          ),
                          SizedBox(width: VyroDesign.spaceS),
                          Text(
                            'Siguiente',
                            style: TextStyle(
                              fontSize: VyroDesign.textCaption,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: VyroDesign.spaceM),
              Row(
                children: [
                  Expanded(
                    child: VyroMetricPill(
                      label: 'Descanso',
                      value: '${exercise.restSeconds}s',
                      icon: Icons.timer_rounded,
                    ),
                  ),
                  const SizedBox(width: VyroDesign.spaceM),
                  Expanded(
                    child: VyroMetricPill(
                      label: 'Peso',
                      value: exercise.weightKg != null
                          ? '${exercise.weightKg} kg'
                          : 'Sin peso',
                      icon: Icons.monitor_weight_rounded,
                    ),
                  ),
                ],
              ),
              if (exerciseModel != null) ...[
                const SizedBox(height: VyroDesign.spaceM),
                Container(
                  width: double.infinity,
                  height: 110,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(
                      alpha: 0.3,
                    ),
                    borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        VyroNetworkImage(
                          url: exerciseModel!.imageUrl ?? '',
                          fallbackIcon: Icons.fitness_center,
                          height: 110,
                          borderRadius: 0,
                        ),
                        Positioned(
                          left: VyroDesign.spaceM,
                          bottom: VyroDesign.spaceM,
                          child: Text(
                            exerciseModel!.muscleGroup,
                            style: const TextStyle(
                              color: VyroDesign.vyroWhite,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
