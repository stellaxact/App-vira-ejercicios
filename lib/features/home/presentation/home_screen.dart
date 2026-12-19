import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_system.dart';
import '../../../shared/models/user_profile.dart';
import '../../../shared/models/workout.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../workouts/data/routine_seed.dart';
import '../../workouts/presentation/active_workout_screen.dart';
import '../../nutrition/data/nutrition_provider.dart';
import '../../profile/data/profile_provider.dart';
import '../../workouts/data/workout_history_provider.dart';
import 'plan_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final xp = ref.watch(xpProvider);
    final streak = ref.watch(streakProvider);
    final water = ref.watch(waterProvider);
    final sessions = ref.watch(workoutHistoryProvider);
    final profile = ref.watch(userProfileProvider);
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final workoutsThisWeek = sessions
        .where(
          (s) => s.startedAt.isAfter(
            DateTime(weekStart.year, weekStart.month, weekStart.day),
          ),
        )
        .length;
    final level = (xp ~/ 100) + 1;
    final firstName = profile.name.trim().isEmpty
        ? ''
        : profile.name.trim().split(' ').first;
    final weeklyGoal = profile.daysPerWeek.clamp(1, 7);
    final weeklyProgress = (workoutsThisWeek / weeklyGoal)
        .clamp(0.0, 1.0)
        .toDouble();
    final remainingWorkouts = (weeklyGoal - workoutsThisWeek).clamp(
      0,
      weeklyGoal,
    );
    final recommendedRoutine = _recommendRoutine(profile);
    final weekDates = List.generate(
      7,
      (index) => DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day,
      ).add(Duration(days: index)),
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: CustomScrollView(
              slivers: [
                // Header personalizado
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      VyroDesign.spaceL,
                      VyroDesign.spaceL,
                      VyroDesign.spaceL,
                      VyroDesign.spaceM,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(
                                  VyroDesign.radiusMd,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.primary.withValues(
                                      alpha: 0.35,
                                    ),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'V',
                                style: TextStyle(
                                  color: VyroDesign.vyroWhite,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: VyroDesign.spaceM),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hola${firstName.isEmpty ? '' : ' $firstName'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.displayLarge.copyWith(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    profile.goal == 'General'
                                        ? 'Tu progreso, tu entrenamiento, tu evolución.'
                                        : 'Objetivo: ${profile.goal} • Nivel $level',
                                    style: context.bodyLarge.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: VyroDesign.spaceXxl),
                      ],
                    ),
                  ),
                ),

                // Resumen rápido (métricas)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VyroDesign.spaceL,
                  ),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final desktop = constraints.crossAxisExtent >= 700;
                      return SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: desktop ? 4 : 2,
                          childAspectRatio: desktop ? 1.45 : 2.35,
                          mainAxisExtent: desktop ? null : 88,
                          crossAxisSpacing: VyroDesign.spaceM,
                          mainAxisSpacing: VyroDesign.spaceM,
                        ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final items = [
                            VyroMetricPill(
                              label: 'Nivel',
                              value: '$level',
                              icon: Icons.bolt_rounded,
                              color: colors.primary,
                            ),
                            VyroMetricPill(
                              label: 'XP',
                              value: '$xp',
                              icon: Icons.star_rounded,
                              color: colors.secondary,
                            ),
                            VyroMetricPill(
                              label: 'Racha',
                              value: '$streak días',
                              icon: Icons.local_fire_department_rounded,
                              color: colors.tertiary,
                            ),
                            VyroMetricPill(
                              label: 'Esta semana',
                              value: '$workoutsThisWeek',
                              icon: Icons.fitness_center_rounded,
                              color: colors.primary,
                            ),
                          ];
                          return TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: Duration(milliseconds: 360 + index * 75),
                            curve: Curves.easeOutCubic,
                            child: items[index],
                            builder: (context, progress, child) => Opacity(
                              opacity: progress,
                              child: Transform.translate(
                                offset: Offset(0, 12 * (1 - progress)),
                                child: child,
                              ),
                            ),
                          );
                        }, childCount: 4),
                      );
                    },
                  ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.only(bottom: VyroDesign.spaceXl),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: VyroDesign.spaceL,
                    ),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(VyroDesign.spaceL),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Objetivo de esta semana',
                                    style: context.titleMedium.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$workoutsThisWeek/$weeklyGoal sesiones',
                                  style: context.bodySmall.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: VyroDesign.spaceM),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                VyroDesign.radiusFull,
                              ),
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: weeklyProgress),
                                duration: const Duration(milliseconds: 700),
                                curve: Curves.easeOutCubic,
                                builder: (context, progress, _) =>
                                    LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 8,
                                    ),
                              ),
                            ),
                            const SizedBox(height: VyroDesign.spaceM),
                            Row(
                              children: [
                                for (var i = 0; i < weekDates.length; i++)
                                  Expanded(
                                    child: _WeekdayProgress(
                                      date: weekDates[i],
                                      label: const [
                                        'L',
                                        'M',
                                        'X',
                                        'J',
                                        'V',
                                        'S',
                                        'D',
                                      ][i],
                                      isToday:
                                          weekDates[i].year == now.year &&
                                          weekDates[i].month == now.month &&
                                          weekDates[i].day == now.day,
                                      isComplete: sessions.any((session) {
                                        final date = session.startedAt;
                                        return date.year == weekDates[i].year &&
                                            date.month == weekDates[i].month &&
                                            date.day == weekDates[i].day;
                                      }),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: VyroDesign.spaceS),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    remainingWorkouts == 0
                                        ? '¡Objetivo semanal cumplido!'
                                        : 'Te faltan $remainingWorkouts ${remainingWorkouts == 1 ? 'entreno' : 'entrenos'}',
                                    style: context.bodySmall.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => context.go('/train'),
                                  child: const Text('Planificar'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.only(bottom: VyroDesign.spaceXl),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    child: Column(
                      children: [
                        TodayCard(routine: recommendedRoutine),
                        const SizedBox(height: 24),
                        WeekPlanSection(
                          sessions: sessions,
                          perWeek: weeklyGoal.toInt(),
                          first: recommendedRoutine,
                        ),
                        const SizedBox(height: 24),
                        const TargetZoneSection(),
                      ],
                    ),
                  ),
                ),

                // Agua (destacada)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: VyroDesign.spaceL,
                    ),
                    child: VyroCard(
                      padding: EdgeInsets.zero,
                      child: Stack(
                        children: [
                          Positioned(
                            top: -20,
                            right: -20,
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: colors.primaryContainer.withValues(
                                  alpha: 0.25,
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(VyroDesign.spaceL),
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    borderRadius: BorderRadius.circular(
                                      VyroDesign.radiusMd,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.water_drop_rounded,
                                    color: VyroDesign.vyroWhite,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: VyroDesign.spaceL),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Hidratación hoy',
                                        style: context.titleMedium.copyWith(
                                          color: colors.onSurface,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: VyroDesign.spaceXs,
                                      ),
                                      Text(
                                        '$water ml',
                                        style: context.displayLarge.copyWith(
                                          color: colors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                VyroButton(
                                  style: VyroButtonStyle.outline,
                                  width: 120,
                                  child: const Text('+ Vaso'),
                                  onPressed: () =>
                                      ref.read(waterProvider.notifier).add(250),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.only(bottom: VyroDesign.spaceXl),
                ),

                // Entrenamiento destacado
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: VyroDesign.spaceL,
                    ),
                    child: VyroSectionHeader(
                      title: 'Entrenamiento recomendado',
                      subtitle: 'Basado en tu perfil y disponibilidad',
                      actionLabel: 'Ver todas',
                      onAction: () => context.go('/train'),
                    ),
                  ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.only(top: VyroDesign.spaceM),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: VyroDesign.spaceL,
                    ),
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          VyroDesign.radiusXl,
                        ),
                      ),
                      color: colors.primary,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                          VyroDesign.radiusXl,
                        ),
                        onTap: () => context.go('/train'),
                        child: Padding(
                          padding: const EdgeInsets.all(VyroDesign.spaceXxl),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      recommendedRoutine.name,
                                      style: context.titleLarge.copyWith(
                                        color: colors.onPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: VyroDesign.spaceXs),
                                    Text(
                                      '${recommendedRoutine.durationMinutes} min • ${recommendedRoutine.exercises.length} ejercicios • ${recommendedRoutine.level}',
                                      style: context.bodySmall.copyWith(
                                        color: colors.onPrimary.withValues(
                                          alpha: 0.82,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: VyroDesign.spaceL),
                                    FilledButton.icon(
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size.fromHeight(56),
                                        backgroundColor: Colors.white,
                                        foregroundColor: colors.primary,
                                        shape: const StadiumBorder(),
                                        textStyle: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 17,
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.play_arrow_rounded,
                                      ),
                                      label: const Text('Iniciar rutina'),
                                      onPressed: () =>
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  ActiveWorkoutScreen(
                                                    routine: recommendedRoutine,
                                                  ),
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: VyroDesign.spaceM),
                              Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(
                                    VyroDesign.radiusLg,
                                  ),
                                ),
                                child: Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: colors.onPrimary,
                                  size: 48,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.only(bottom: VyroDesign.spaceXxl),
                ),

                // Accesos rápidos
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: VyroDesign.spaceL,
                    ),
                    child: VyroSectionHeader(
                      title: 'Accesos rápidos',
                      subtitle: 'Ve directo a lo que necesitas',
                    ),
                  ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.only(top: VyroDesign.spaceM),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VyroDesign.spaceL,
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 190,
                          crossAxisSpacing: VyroDesign.spaceM,
                          mainAxisSpacing: VyroDesign.spaceM,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final items = [
                        {
                          'title': 'Biblioteca',
                          'subtitle': 'Ejercicios y técnica',
                          'icon': Icons.menu_book_rounded,
                          'color': colors.primary,
                          'route': '/train',
                        },
                        {
                          'title': 'Nutrición',
                          'subtitle': 'Comidas, macros y agua',
                          'icon': Icons.restaurant_rounded,
                          'color': Colors.orange,
                          'route': '/nutrition',
                        },
                        {
                          'title': 'Progreso',
                          'subtitle': 'Estadísticas y evolución',
                          'icon': Icons.insights_rounded,
                          'color': Colors.blue,
                          'route': '/progress',
                        },
                        {
                          'title': 'Comunidad',
                          'subtitle': 'Próximamente',
                          'icon': Icons.groups_rounded,
                          'color': Colors.pink,
                          'route': '/community',
                        },
                      ];
                      final item = items[index];
                      return VyroCard(
                        onTap: () => context.go(item['route'] as String),
                        padding: const EdgeInsets.all(VyroDesign.spaceL),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: (item['color'] as Color).withValues(
                                  alpha: 0.15,
                                ),
                                borderRadius: BorderRadius.circular(
                                  VyroDesign.radiusMd,
                                ),
                              ),
                              child: Icon(
                                item['icon'] as IconData,
                                color: item['color'] as Color,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              item['title'] as String,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.titleMedium.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: VyroDesign.spaceXs),
                            Text(
                              item['subtitle'] as String,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.bodySmall.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    }, childCount: 4),
                  ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.only(bottom: VyroDesign.spaceXxl),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

WorkoutRoutine _recommendRoutine(UserProfile profile) {
  WorkoutRoutine best = kRoutineSeed.first;
  var bestScore = -1000000;
  final goal = profile.goal.toLowerCase();
  for (final routine in kRoutineSeed) {
    final routineGoal = routine.goal.toLowerCase();
    final goalMatch = switch (goal) {
      final value when value.contains('masa') =>
        routineGoal.contains('hipertrofia') || routineGoal.contains('fuerza'),
      final value when value.contains('grasa') || value.contains('peso') =>
        routineGoal.contains('grasa') || routineGoal.contains('pérdida'),
      final value when value.contains('fuerza') =>
        routineGoal.contains('fuerza') || routineGoal.contains('hipertrofia'),
      final value when value.contains('resistencia') =>
        routineGoal.contains('cardio') ||
            routine.name.toLowerCase().contains('hiit'),
      final value
          when value.contains('mantener') ||
              value.contains('condición') ||
              value.contains('condicion') =>
        routineGoal == 'general' ||
            routine.name.toLowerCase().contains('full body'),
      _ => routineGoal == 'general',
    };
    final equipmentMatch = routine.equipment.every(
      (item) => item == 'Peso corporal' || profile.equipment.contains(item),
    );
    final levelMatch =
        routine.level.toLowerCase() == profile.level.toLowerCase();
    final durationMatch = routine.durationMinutes <= profile.minutesPerSession;
    final score =
        (goalMatch ? 5 : 0) +
        (equipmentMatch ? 4 : -3) +
        (levelMatch ? 2 : 0) +
        (durationMatch ? 1 : 0);
    if (score > bestScore) {
      best = routine;
      bestScore = score;
    }
  }
  return best;
}

class _WeekdayProgress extends StatelessWidget {
  const _WeekdayProgress({
    required this.date,
    required this.label,
    required this.isToday,
    required this.isComplete,
  });

  final DateTime date;
  final String label;
  final bool isToday;
  final bool isComplete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: VyroDesign.spaceXs),
        AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isComplete
                ? colors.primary
                : colors.surfaceContainerHighest.withValues(alpha: 0.65),
            border: isToday
                ? Border.all(color: colors.primary, width: 1.5)
                : null,
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: isComplete
                ? Icon(
                    Icons.check_rounded,
                    key: const ValueKey('complete'),
                    color: colors.onPrimary,
                    size: 18,
                  )
                : Text(
                    '${date.day}',
                    key: ValueKey('day-${date.day}'),
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
