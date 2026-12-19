import 'package:flutter/material.dart';
import '../../../shared/widgets/exercise_media.dart';
import '../../../shared/widgets/exercise_animation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_system.dart';
import '../../../shared/models/exercise.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../../shared/widgets/media_visual.dart';
import 'exercise_list_screen.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isFav = ref.watch(favoriteExercisesProvider).contains(exercise.id);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // Header con imagen/video
          SliverAppBar(
            expandedHeight: 320,
            floating: false,
            pinned: true,
            backgroundColor: colors.surface,
            foregroundColor: colors.onSurface,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  VyroNetworkImage(
                    url: exerciseImageUrl(
                      exercise.id,
                      exercise.imageUrl ??
                          _fallbackImageForMuscle(exercise.muscleGroup),
                    ),
                    fallbackIcon: Icons.fitness_center,
                    height: 320,
                    borderRadius: 0,
                    overlayGradient: true,
                  ),
                  Positioned(
                    left: VyroDesign.spaceM,
                    right: VyroDesign.spaceM,
                    bottom: VyroDesign.spaceL,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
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
                                Icons.fitness_center_rounded,
                                size: 16,
                                color: colors.onPrimary,
                              ),
                              const SizedBox(width: VyroDesign.spaceS),
                              Text(
                                exercise.muscleGroup,
                                style: const TextStyle(
                                  color: VyroDesign.vyroWhite,
                                  fontSize: VyroDesign.textCaption,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: VyroDesign.spaceM),
                        Text(
                          exercise.name,
                          style: const TextStyle(
                            fontSize: VyroDesign.textHero,
                            fontWeight: FontWeight.w900,
                            color: VyroDesign.vyroWhite,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: VyroDesign.spaceS),
                        Text(
                          '${exercise.equipment} • ${exercise.difficulty}',
                          style: const TextStyle(
                            fontSize: VyroDesign.textBody,
                            color: VyroDesign.vyroWhite,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: VyroDesign.spaceM,
                    top: VyroDesign.spaceM,
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.95),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: colors.onPrimary,
                          size: 24,
                        ),
                        onPressed: () => ref
                            .read(favoriteExercisesProvider.notifier)
                            .toggle(exercise.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              VyroIconButton(
                icon: Icons.play_circle_fill_rounded,
                onPressed: () async {
                  final opened = await openExerciseDemonstration(
                    exerciseName: exercise.name,
                    videoUrl: exercise.videoUrl,
                  );
                  if (!opened && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No se pudo abrir la demostración.'),
                      ),
                    );
                  }
                },
                tooltip: 'Ver demostración del ejercicio',
                size: 40,
              ),
              const SizedBox(width: VyroDesign.spaceS),
            ],
          ),

          // Contenido
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: kExerciseSlugs.containsKey(exercise.id)
                      ? ExerciseVideo(
                            slug: kExerciseSlugs[exercise.id]!,
                            posterUrl: exercise.imageUrl,
                          )
                      : ExerciseAnimation(
                            exerciseId: exercise.id,
                            imageUrl: exercise.imageUrl,
                          ),
                ),
                // Músculos secundarios
                VyroSectionHeader(
                  title: 'Músculos trabajados',
                  subtitle: exercise.secondaryMuscles.isEmpty
                      ? 'Ninguno'
                      : exercise.secondaryMuscles.join(', '),
                ),
                const SizedBox(height: VyroDesign.spaceM),
                Wrap(
                  spacing: VyroDesign.spaceM,
                  runSpacing: VyroDesign.spaceM,
                  children: [
                    VyroChip(
                      label: exercise.muscleGroup,
                      selected: true,
                      onSelected: (_) {},
                      icon: Icons.accessibility_new,
                    ),
                    for (final m in exercise.secondaryMuscles)
                      VyroChip(label: m, selected: false, onSelected: (_) {}),
                  ],
                ),
                const SizedBox(height: VyroDesign.spaceXxl),

                // Descripción
                VyroSectionHeader(title: 'Descripción'),
                const SizedBox(height: VyroDesign.spaceM),
                VyroCard(
                  padding: const EdgeInsets.all(VyroDesign.spaceL),
                  child: Text(
                    exercise.description,
                    style: context.body.copyWith(height: 1.6),
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceXxl),

                // Instrucciones
                VyroSectionHeader(title: 'Instrucciones'),
                const SizedBox(height: VyroDesign.spaceM),
                ...List.generate(exercise.instructions.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: VyroDesign.spaceM),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(
                              VyroDesign.radiusMd,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: VyroDesign.vyroWhite,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: VyroDesign.spaceM),
                        Expanded(
                          child: Text(
                            exercise.instructions[i],
                            style: context.body.copyWith(height: 1.6),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: VyroDesign.spaceXxl),

                // Errores comunes
                _buildSection(
                  context: context,
                  title: 'Errores frecuentes',
                  icon: Icons.close_rounded,
                  color: Colors.redAccent,
                  items: exercise.commonMistakes,
                ),
                const SizedBox(height: VyroDesign.spaceXxl),

                // Consejos técnicos
                _buildSection(
                  context: context,
                  title: 'Consejos técnicos',
                  icon: Icons.lightbulb_rounded,
                  color: Colors.amber,
                  items: exercise.tips,
                ),
                const SizedBox(height: VyroDesign.spaceXxl),

                // Respiración
                _buildSection(
                  context: context,
                  title: 'Respiración recomendada',
                  icon: Icons.air_rounded,
                  color: Colors.blue,
                  items: [exercise.breathing],
                ),
                const SizedBox(height: VyroDesign.spaceXxl),

                // Variaciones / alternativas
                VyroSectionHeader(title: 'Variaciones y alternativas'),
                const SizedBox(height: VyroDesign.spaceM),
                VyroEmptyState(
                  icon: Icons.sync_rounded,
                  title: 'Próximamente',
                  message:
                      'Las variaciones y alternativas se añadirán en la próxima actualización.',
                ),
                const SizedBox(height: VyroDesign.spaceXxl),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required List<String> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VyroSectionHeader(title: title),
        const SizedBox(height: VyroDesign.spaceM),
        VyroCard(
          padding: const EdgeInsets.all(VyroDesign.spaceL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: VyroDesign.spaceM),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 18, color: color),
                      const SizedBox(width: VyroDesign.spaceM),
                      Expanded(
                        child: Text(
                          item,
                          style: context.body.copyWith(height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static String _fallbackImageForMuscle(String muscle) {
    final q = switch (muscle) {
      'Pecho' => 'bench-press-gym',
      'Espalda' => 'pullup-back-workout',
      'Piernas' ||
      'Cuádriceps' ||
      'Isquiotibiales' ||
      'Glúteos' ||
      'Pantorrillas' => 'squat-leg-workout',
      'Hombros' => 'shoulder-workout-gym',
      'Bíceps' || 'Tríceps' => 'arm-workout-dumbbell',
      'Abdomen' || 'Oblicuos' => 'core-workout-fitness',
      'Cardio' => 'cardio-running-fitness',
      _ => 'fitness-training-gym',
    };
    return 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=1200&q=70&sig=$q';
  }
}
