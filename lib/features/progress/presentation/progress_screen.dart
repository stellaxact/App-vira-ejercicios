import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_system.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../workouts/data/workout_history_provider.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final xp = ref.watch(xpProvider);
    final streak = ref.watch(streakProvider);
    final sessions = ref.watch(workoutHistoryProvider);
    final level = (xp ~/ 100) + 1;
    final totalMinutes = sessions.fold<int>(
      0,
      (a, s) => a + (s.durationSeconds ~/ 60),
    );
    final totalSets = sessions.fold<int>(0, (a, s) => a + s.totalSets);
    final totalReps = sessions.fold<int>(0, (a, s) => a + s.totalReps);
    final totalVolume = sessions.fold<double>(0, (a, s) => a + s.totalVolume);
    final today = DateTime.now();
    final activityDays = List.generate(7, (index) {
      final date = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: 6 - index));
      final count = sessions.where((session) {
        final started = session.startedAt;
        return started.year == date.year &&
            started.month == date.month &&
            started.day == date.day;
      }).length;
      return (date: date, count: count);
    });
    final peakActivity = activityDays.fold<int>(
      0,
      (peak, day) => day.count > peak ? day.count : peak,
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Progreso',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: false,
      ),
      body: CustomScrollView(
        slivers: [
          // Nivel y XP
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                VyroDesign.spaceL,
                VyroDesign.spaceM,
                VyroDesign.spaceL,
                VyroDesign.spaceM,
              ),
              child: VyroCard(
                padding: const EdgeInsets.all(VyroDesign.spaceXxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(
                              VyroDesign.radiusLg,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: colors.primary.withValues(alpha: 0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.trending_up_rounded,
                            color: VyroDesign.vyroWhite,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: VyroDesign.spaceL),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nivel $level',
                                style: context.titleLarge.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: VyroDesign.spaceS),
                              Text(
                                '$xp XP total • Racha: $streak d•as',
                                style: context.bodyLarge.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: VyroDesign.spaceM,
                            vertical: VyroDesign.spaceS,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withValues(
                              alpha: 0.3,
                            ),
                            borderRadius: BorderRadius.circular(
                              VyroDesign.radiusFull,
                            ),
                          ),
                          child: Text(
                            '$level',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: VyroDesign.spaceL),
                    Text(
                      'Progreso al siguiente nivel',
                      style: context.caption.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: VyroDesign.spaceM),
                    VyroProgressBar(
                      progress: (xp % 100) / 100,
                      color: colors.primary,
                    ),
                    const SizedBox(height: VyroDesign.spaceS),
                    Text(
                      '${xp % 100}/100 XP',
                      style: context.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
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

          // M•tricas totales
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VyroDesign.spaceL,
              ),
              child: VyroSectionHeader(
                title: 'Tus m•tricas',
                subtitle: 'Todo tu historial acumulado',
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(top: VyroDesign.spaceM)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: VyroDesign.spaceL),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.95,
                crossAxisSpacing: VyroDesign.spaceM,
                mainAxisSpacing: VyroDesign.spaceM,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final items = [
                  VyroMetricPill(
                    label: 'Entrenamientos',
                    value: '${sessions.length}',
                    icon: Icons.fitness_center_rounded,
                    color: colors.primary,
                  ),
                  VyroMetricPill(
                    label: 'Minutos totales',
                    value: '$totalMinutes min',
                    icon: Icons.timer_rounded,
                    color: Colors.blue,
                  ),
                  VyroMetricPill(
                    label: 'Series completadas',
                    value: '$totalSets',
                    icon: Icons.check_circle_rounded,
                    color: Colors.green,
                  ),
                  VyroMetricPill(
                    label: 'Repeticiones',
                    value: '$totalReps',
                    icon: Icons.repeat_rounded,
                    color: Colors.amber,
                  ),
                  VyroMetricPill(
                    label: 'Volumen',
                    value: '${totalVolume.toStringAsFixed(0)} kg',
                    icon: Icons.monitor_weight_rounded,
                    color: Colors.pink,
                  ),
                  VyroMetricPill(
                    label: 'Racha actual',
                    value: '$streak d•as',
                    icon: Icons.local_fire_department_rounded,
                    color: Colors.orange,
                  ),
                ];
                return items[index];
              }, childCount: 6),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.only(bottom: VyroDesign.spaceXxl),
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
                      Text(
                        'Actividad · últimos 7 días',
                        style: context.titleMedium.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: VyroDesign.spaceL),
                      SizedBox(
                        height: 104,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final day in activityDays)
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${day.count}',
                                      style: TextStyle(
                                        color: day.count > 0
                                            ? colors.primary
                                            : colors.onSurfaceVariant,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: VyroDesign.spaceXs),
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(
                                        begin: 0,
                                        end: day.count == 0
                                            ? 8
                                            : 16 +
                                                  56 * day.count / peakActivity,
                                      ),
                                      duration: Duration(
                                        milliseconds:
                                            450 + day.date.weekday * 55,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      builder: (context, height, _) =>
                                          Container(
                                            width: 18,
                                            height: height,
                                            decoration: BoxDecoration(
                                              color: day.count == 0
                                                  ? colors
                                                        .surfaceContainerHighest
                                                  : colors.primary.withValues(
                                                      alpha:
                                                          day.date.day ==
                                                              today.day
                                                          ? 1
                                                          : 0.68,
                                                    ),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    VyroDesign.radiusFull,
                                                  ),
                                            ),
                                          ),
                                    ),
                                    const SizedBox(height: VyroDesign.spaceS),
                                    Text(
                                      const [
                                        'L',
                                        'M',
                                        'M',
                                        'J',
                                        'V',
                                        'S',
                                        'D',
                                      ][day.date.weekday - 1],
                                      style: context.caption.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.only(bottom: VyroDesign.spaceXxl),
          ),

          // Historial
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VyroDesign.spaceL,
              ),
              child: VyroSectionHeader(
                title: 'Entrenamientos recientes',
                actionLabel: 'Ver todo',
                onAction: () => context.go('/history'),
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(top: VyroDesign.spaceM)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: VyroDesign.spaceL),
            sliver: sessions.isEmpty
                ? SliverToBoxAdapter(
                    child: VyroEmptyState(
                      icon: Icons.history_rounded,
                      title: 'Sin entrenamientos registrados',
                      message:
                          'Completa tu primer entrenamiento para ver tu progreso aqu•.',
                      actionLabel: 'Entrenar ahora',
                      onAction: () => context.go('/train'),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final s = sessions[i];
                      return Card(
                        margin: const EdgeInsets.only(
                          bottom: VyroDesign.spaceM,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            VyroDesign.radiusLg,
                          ),
                          side: BorderSide(
                            color: colors.outlineVariant.withValues(alpha: 0.2),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(
                            VyroDesign.spaceM,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: colors.primaryContainer.withValues(
                              alpha: 0.4,
                            ),
                            child: Icon(
                              Icons.fitness_center_rounded,
                              color: colors.primary,
                            ),
                          ),
                          title: Text(
                            s.routineName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: VyroDesign.textLarge,
                            ),
                          ),
                          subtitle: Text(
                            '${formatDateShort(s.startedAt)} • ${(s.durationSeconds / 60).round()} min • ${s.totalSets} series',
                            style: context.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          trailing: Text(
                            '+${20 + s.totalSets * 2} XP',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      );
                    }, childCount: sessions.length),
                  ),
          ),
          const SliverPadding(
            padding: EdgeInsets.only(bottom: VyroDesign.spaceXxl),
          ),
        ],
      ),
    );
  }
}
