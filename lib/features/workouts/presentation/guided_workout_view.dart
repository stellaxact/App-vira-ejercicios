import 'package:flutter/material.dart';

import '../../../shared/widgets/exercise_animation.dart';

/// Vista de la sesión. El estado y la persistencia pertenecen a la pantalla.
class GuidedWorkoutView extends StatelessWidget {
  const GuidedWorkoutView({
    super.key,
    required this.title,
    required this.exerciseId,
    required this.exerciseName,
    required this.muscle,
    required this.imageUrl,
    required this.description,
    required this.instructions,
    required this.tips,
    required this.breathing,
    required this.equipment,
    required this.restSeconds,
    required this.setNumber,
    required this.setCount,
    required this.reps,
    required this.weight,
    required this.durationSeconds,
    required this.workRemaining,
    required this.restRemaining,
    required this.coachMessage,
    required this.exercisePosition,
    required this.exerciseCount,
    required this.elapsedSeconds,
    required this.doneSets,
    required this.totalSets,
    required this.nextName,
    required this.paused,
    required this.voiceEnabled,
    required this.canPrevious,
    required this.canSkip,
    required this.currentComplete,
    required this.onComplete,
    required this.onStartTimed,
    required this.onPause,
    required this.onVoice,
    required this.onPrevious,
    required this.onSkip,
    required this.onFinish,
    required this.onSkipRest,
    required this.onEdit,
  });

  final String title, exerciseId, exerciseName, muscle, nextName;
  final String? imageUrl;
  final String description, breathing, equipment;
  final List<String> instructions, tips;
  final int restSeconds;
  final int setNumber, setCount, reps, workRemaining, restRemaining;
  final int elapsedSeconds, doneSets, totalSets;
  final int exercisePosition, exerciseCount;
  final String coachMessage;
  final int? durationSeconds;
  final double? weight;
  final bool paused, voiceEnabled, canPrevious, canSkip, currentComplete;
  final VoidCallback onComplete, onStartTimed, onPause, onVoice;
  final VoidCallback onPrevious, onSkip, onFinish, onSkipRest, onEdit;

  static String clock(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final finished = totalSets > 0 && doneSets == totalSets;
    final resting = restRemaining > 0 && !finished;
    final timed = durationSeconds != null && durationSeconds! > 0;
    final progress = totalSets == 0
        ? 0.0
        : (doneSets / totalSets).clamp(0.0, 1.0);
    debugPrint(
      'GUIDED ex=$exerciseId nombre=$exerciseName reps=$reps timed=$timed '
      'finished=$finished resting=$resting pantalla=${MediaQuery.sizeOf(context)}',
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: voiceEnabled ? 'Silenciar voz' : 'Activar voz',
            onPressed: onVoice,
            icon: Icon(
              voiceEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            ),
          ),
          IconButton(
            tooltip: paused ? 'Reanudar entrenamiento' : 'Pausar entrenamiento',
            onPressed: onPause,
            icon: Icon(
              paused ? Icons.play_circle_outline : Icons.pause_circle_outline,
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$doneSets de $totalSets series',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.timer_outlined,
                            size: 17,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            clock(elapsedSeconds),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Container(
                      key: ValueKey(coachMessage),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(alpha: .55),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.graphic_eq_rounded,
                            size: 18,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              coachMessage,
                              style: TextStyle(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                      child: finished
                          ? _message(
                              context,
                              Icons.emoji_events_rounded,
                              'Sesión completada',
                              'Guardala para ver tu progreso en el historial.',
                            )
                          : resting
                          ? _message(
                              context,
                              Icons.self_improvement_rounded,
                              'Descanso',
                              nextName.isEmpty
                                  ? 'Siguiente serie al terminar. La voz te avisará.'
                                  : 'Siguiente: $nextName. La voz te avisará.',
                              clock(restRemaining),
                            )
                          : Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: ColoredBox(
                                    color: Colors.white,
                                    child: ExerciseAnimation(
                                      exerciseId: exerciseId,
                                      imageUrl: imageUrl,
                                    ),
                                  ),
                                ),
                                Text(
                                  muscle.toUpperCase(),
                                  style: TextStyle(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  exerciseName,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Ejercicio $exercisePosition de $exerciseCount · Serie $setNumber de $setCount',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (timed)
                                  Center(
                                    child: SizedBox(
                                      width: 190,
                                      height: 190,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          SizedBox.expand(
                                            child: CircularProgressIndicator(
                                              value: workRemaining > 0
                                                  ? workRemaining /
                                                        durationSeconds!
                                                  : 1,
                                              strokeWidth: 12,
                                              backgroundColor: colors.primary
                                                  .withValues(alpha: .15),
                                            ),
                                          ),
                                          Text(
                                            clock(
                                              workRemaining > 0
                                                  ? workRemaining
                                                  : durationSeconds!,
                                            ),
                                            style: TextStyle(
                                              color: colors.primary,
                                              fontSize: 44,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  Text(
                                    'x$reps',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: colors.primary,
                                      fontSize: 72,
                                      fontWeight: FontWeight.w900,
                                      height: 1.1,
                                    ),
                                  ),
                                const SizedBox(height: 12),
                                Card(
                                  color: colors.primaryContainer.withValues(
                                    alpha: .45,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.flag_rounded,
                                              size: 18,
                                              color: colors.primary,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                timed
                                                    ? 'Mantén $durationSeconds segundos'
                                                    : 'Haz $reps repeticiones',
                                                style: TextStyle(
                                                  color: colors.primary,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 18,
                                                ),
                                              ),
                                            ),
                                            if (timed)
                                              Text(
                                                clock(
                                                  workRemaining > 0
                                                      ? workRemaining
                                                      : durationSeconds!,
                                                ),
                                                style: TextStyle(
                                                  color: colors.primary,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 20,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${equipment.isEmpty ? muscle : '$muscle · $equipment'}'
                                          ' · Serie $setNumber de $setCount'
                                          '${restSeconds > 0 ? ' · descansa $restSeconds s' : ''}',
                                          style: TextStyle(
                                            color: colors.onSurfaceVariant,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (description.isNotEmpty) ...[
                                          const SizedBox(height: 10),
                                          Text(
                                            description,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                        if (instructions.isNotEmpty) ...[
                                          const SizedBox(height: 10),
                                          Text(
                                            'CÓMO HACERLO',
                                            style: TextStyle(
                                              color: colors.primary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          for (var i = 0;
                                              i < instructions.length;
                                              i++)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 3,
                                              ),
                                              child: Text(
                                                '${i + 1}. ${instructions[i]}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  height: 1.3,
                                                ),
                                              ),
                                            ),
                                        ],
                                        if (tips.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            'Consejo: ${tips.first}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: colors.onSurfaceVariant,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                        if (breathing.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            'Respiración: $breathing',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: colors.onSurfaceVariant,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: onEdit,
                                  icon: const Icon(
                                    Icons.tune_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    weight == null
                                        ? 'Ajustar serie'
                                        : 'Ajustar · $weight kg',
                                  ),
                                ),
                                if (nextName.isNotEmpty)
                                  Text(
                                    'Después: $nextName',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: colors.onSurfaceVariant,
                                      fontSize: 13,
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
      bottomNavigationBar: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (paused)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Entrenamiento en pausa',
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: paused
                          ? onPause
                          : finished
                          ? onFinish
                          : resting
                          ? onSkipRest
                          : currentComplete
                          ? (canSkip ? onSkip : onFinish)
                          : timed && workRemaining == 0
                          ? onStartTimed
                          : onComplete,
                      icon: Icon(
                        paused ||
                                (timed &&
                                    workRemaining == 0 &&
                                    !resting &&
                                    !finished)
                            ? Icons.play_arrow_rounded
                            : Icons.check_rounded,
                      ),
                      label: Text(
                        paused
                            ? 'Reanudar'
                            : finished
                            ? 'Guardar entrenamiento'
                            : resting
                            ? 'Saltar descanso'
                            : currentComplete
                            ? (canSkip
                                  ? 'SIGUIENTE'
                                  : 'Guardar entrenamiento')
                            : timed && workRemaining == 0
                            ? 'Iniciar serie cronometrada'
                            : 'LISTO',
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                    ),
                  ),
                  if (!finished && !resting)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: canPrevious && !paused ? onPrevious : null,
                          icon: const Icon(Icons.skip_previous_rounded),
                          label: const Text('Anterior'),
                        ),
                        TextButton(
                          onPressed: doneSets > 0 && !paused ? onFinish : null,
                          child: const Text('Finalizar'),
                        ),
                        TextButton.icon(
                          onPressed: canSkip && !paused ? onSkip : null,
                          icon: const Icon(Icons.skip_next_rounded),
                          label: const Text('Omitir'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _message(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle, [
    String? time,
  ]) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 44, color: colors.primary),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          if (time != null)
            Text(
              time,
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w900,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
