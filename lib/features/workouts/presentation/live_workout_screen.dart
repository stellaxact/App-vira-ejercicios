import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/local_store.dart';
import '../../../core/services/local_store_provider.dart';
import '../../../core/services/voice_coach.dart';
import '../../../shared/models/exercise.dart';
import '../../../shared/models/workout.dart';
import '../../../shared/widgets/exercise_animation.dart';
import '../../exercises/data/exercise_seed.dart';
import '../data/workout_history_provider.dart';

/// Entrenamiento en vivo: muestra el ejercicio, las repeticiones o el tiempo,
/// cuenta los descansos y los dice en voz alta.
class LiveWorkoutScreen extends ConsumerStatefulWidget {
  const LiveWorkoutScreen({super.key, required this.routine});

  final WorkoutRoutine routine;

  @override
  ConsumerState<LiveWorkoutScreen> createState() => _LiveWorkoutScreenState();
}

class _Step {
  const _Step(
    this.item,
    this.exIndex,
    this.set, {
    this.rest = false,
    this.seconds,
  });

  final RoutineExercise item;
  final int exIndex;
  final int set; // empieza en 1; 0 = cuenta de preparación
  final bool rest;
  final int? seconds; // duración fija (preparación)
}

String _clock(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

class _LiveWorkoutScreenState extends ConsumerState<LiveWorkoutScreen> {
  final _voice = VoiceCoach();
  final _startedAt = DateTime.now();
  final _steps = <_Step>[];
  final _done = <String>{};
  Timer? _timer;
  int _i = 0;
  int _elapsed = 0;
  int _left = 0;
  int _total = 0;
  bool _paused = false;
  bool _saving = false;

  Exercise? _find(String id) {
    for (final e in kExerciseSeed) {
      if (e.id == id) return e;
    }
    return null;
  }

  String _name(RoutineExercise item) =>
      _find(item.exerciseId)?.name ?? item.exerciseId;

  @override
  void initState() {
    super.initState();
    final items = widget.routine.exercises;
    if (items.isNotEmpty) {
      _steps.add(_Step(items.first, 0, 0, rest: true, seconds: 5));
    }
    for (var e = 0; e < items.length; e++) {
      for (var s = 1; s <= items[e].sets; s++) {
        _steps.add(_Step(items[e], e, s));
        final last = e == items.length - 1 && s == items[e].sets;
        if (!last && items[e].restSeconds > 0) {
          _steps.add(_Step(items[e], e, s, rest: true));
        }
      }
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    if (_steps.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _enter(first: true));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _voice.stop();
    super.dispose();
  }

  void _enter({bool first = false}) {
    if (!mounted) return;
    final st = _steps[_i];
    setState(() {
      _total =
          st.seconds ??
          (st.rest ? st.item.restSeconds : (st.item.durationSeconds ?? 0));
      _left = _total;
    });
    HapticFeedback.mediumImpact();
    if (st.rest) {
      final next = _steps[_i + 1 < _steps.length ? _i + 1 : _i];
      _voice.say(
        st.set == 0
            ? 'Empezamos ${widget.routine.name}. Prepárate. '
                  'Primero, ${_name(next.item)}.'
            : 'Descanso, ${st.item.restSeconds} segundos. '
                  'Sigue ${_name(next.item)}.',
      );
      return;
    }
    final remaining = _steps.skip(_i).where((s) => !s.rest).length;
    final goal = _total > 0
        ? '$_total segundos'
        : '${st.item.reps} repeticiones';
    _voice.say(
      '${first ? 'Empezamos ${widget.routine.name}. ' : ''}'
      'Ahora, ${_name(st.item)}. Serie ${st.set} de ${st.item.sets}. $goal. '
      'Te faltan $remaining series.',
    );
  }

  void _tick() {
    if (_paused || _saving || !mounted || _steps.isEmpty) return;
    setState(() {
      _elapsed++;
      if (_total > 0) _left--;
    });
    if (_total == 0) return;
    if (_left == 10 && _total > 15) _voice.say('Diez segundos');
    if (_left > 0 && _left <= 3) _voice.say('$_left');
    if (_left <= 0) _next();
  }

  void _next() {
    final st = _steps[_i];
    if (!st.rest) _done.add('${st.exIndex}-${st.set}');
    if (_i >= _steps.length - 1) {
      _finish();
      return;
    }
    _i++;
    _enter();
  }

  void _skipExercise() {
    final st = _steps[_i];
    for (var j = _i + 1; j < _steps.length; j++) {
      if (!_steps[j].rest && _steps[j].exIndex != st.exIndex) {
        _i = j;
        _enter();
        return;
      }
    }
    _finish();
  }

  void _previous() {
    for (var j = _i - 1; j >= 0; j--) {
      if (!_steps[j].rest) {
        _done.remove('${_steps[j].exIndex}-${_steps[j].set}');
        _i = j;
        _enter();
        return;
      }
    }
  }

  Future<void> _finish() async {
    if (_saving) return;
    if (_done.isEmpty) {
      setState(() {
        _total = 0;
        _left = 0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa al menos una serie antes de guardar.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    _timer?.cancel();
    final items = widget.routine.exercises;
    final session = WorkoutSession(
      id: 's_${_startedAt.millisecondsSinceEpoch}',
      routineId: widget.routine.id,
      routineName: widget.routine.name,
      startedAt: _startedAt,
      finishedAt: DateTime.now(),
      durationSeconds: _elapsed,
      exercises: [
        for (var e = 0; e < items.length; e++)
          WorkoutExerciseLog(
            exerciseId: items[e].exerciseId,
            exerciseName: _name(items[e]),
            sets: [
              for (var s = 1; s <= items[e].sets; s++)
                WorkoutSetLog(
                  setNumber: s,
                  reps: items[e].reps,
                  weightKg: items[e].weightKg,
                  completed: _done.contains('$e-$s'),
                  durationSeconds: items[e].durationSeconds,
                ),
            ],
          ),
      ],
    );
    await ref.read(workoutHistoryProvider.notifier).addSession(session);
    await _award(session);
    _voice.say('Rutina terminada. Buen trabajo.');
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Entrenamiento completado',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(
          '${(_elapsed / 60).round()} min · ${_done.length} series completadas'
          '\n+${20 + session.totalSets * 2} XP',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _award(WorkoutSession session) async {
    final store = ref.read(localStoreProvider);
    final gained = 20 + session.totalSets * 2;
    await store.saveInt(LocalStore.kXP, store.readInt(LocalStore.kXP, 0) + gained);
    final today = DateTime.now();
    final todayKey = '${today.year}-${today.month}-${today.day}';
    final last = store.readString(LocalStore.kLastActiveDate);
    if (last != todayKey) {
      final y = today.subtract(const Duration(days: 1));
      final yKey = '${y.year}-${y.month}-${y.day}';
      final streak = last == yKey ? store.readInt(LocalStore.kStreak, 0) + 1 : 1;
      await store.saveInt(LocalStore.kStreak, streak);
      await store.saveString(LocalStore.kLastActiveDate, todayKey);
    }
    ref.invalidate(xpProvider);
    ref.invalidate(streakProvider);
  }

  Future<void> _confirmExit() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('\u00bfSalir del entrenamiento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop('seguir'),
            child: const Text('Seguir'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop('salir'),
            child: const Text('Salir sin guardar'),
          ),
          if (_done.isNotEmpty)
            FilledButton(
              onPressed: () => Navigator.of(c).pop('guardar'),
              child: const Text('Guardar y salir'),
            ),
        ],
      ),
    );
    if (choice == 'salir' && mounted) Navigator.of(context).pop();
    if (choice == 'guardar') _finish();
  }

  @override
  Widget build(BuildContext context) {
    if (_steps.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.routine.name)),
        body: const Center(child: Text('Esta rutina no tiene ejercicios.')),
      );
    }
    final colors = Theme.of(context).colorScheme;
    final st = _steps[_i];
    final shown = st.rest ? _steps[_i + 1 < _steps.length ? _i + 1 : _i] : st;
    final ex = _find(shown.item.exerciseId);
    final timed = !st.rest && _total > 0;
    final exercises = widget.routine.exercises.length;
    String? after;
    for (var j = _i + 1; j < _steps.length; j++) {
      if (_steps[j].rest) continue;
      after = _steps[j].exIndex == st.exIndex
          ? 'Serie ${_steps[j].set} de ${_steps[j].item.sets}'
          : _name(_steps[j].item);
      break;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.routine.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              tooltip: _voice.enabled ? 'Silenciar voz' : 'Activar voz',
              icon: Icon(
                _voice.enabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
              ),
              onPressed: () {
                setState(() => _voice.enabled = !_voice.enabled);
                if (!_voice.enabled) _voice.stop();
              },
            ),
            IconButton(
              tooltip: _paused ? 'Reanudar' : 'Pausar',
              icon: Icon(
                _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              ),
              onPressed: () => setState(() => _paused = !_paused),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(6),
            child: LinearProgressIndicator(
              value: _i / _steps.length,
              minHeight: 6,
            ),
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Text(
                  _paused
                      ? 'EN PAUSA'
                      : st.rest
                      ? (st.set == 0 ? 'PREPÁRATE' : 'DESCANSO')
                      : 'Ejercicio ${st.exIndex + 1} de $exercises'
                            ' \u00b7 Serie ${st.set} de ${st.item.sets}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: ColoredBox(
                    color: Colors.white,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 220),
                      child: ExerciseAnimation(
                        key: ValueKey(shown.item.exerciseId),
                        exerciseId: shown.item.exerciseId,
                        imageUrl: ex?.imageUrl,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _name(shown.item),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (ex != null)
                  Text(
                    ex.muscleGroup,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                if (!st.rest && after != null)
                  Text(
                    'Después: $after',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                const SizedBox(height: 16),
                if (st.rest || timed)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Center(
                    child: SizedBox(
                      width: 200,
                      height: 200,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: _total == 0
                                  ? 1.0
                                  : (_left / _total).clamp(0.0, 1.0),
                              strokeWidth: 12,
                              color: colors.onPrimary,
                              backgroundColor: colors.onPrimary.withValues(
                                alpha: 0.25,
                              ),
                            ),
                          ),
                          Text(
                            _clock(_left < 0 ? 0 : _left),
                            style: TextStyle(
                              color: colors.onPrimary,
                              fontSize: 46,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  )
                else
                  Text(
                    'x${st.item.reps}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 76,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                if (st.rest) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: OutlinedButton(
                      onPressed: () => setState(() {
                        _left += 10;
                        _total += 10;
                      }),
                      child: const Text('+10 s'),
                    ),
                  ),
                ],
                if (!st.rest && ex != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      title: const Text(
                        'C\u00f3mo hacerlo',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (ex.description.isNotEmpty) Text(ex.description),
                        for (var k = 0; k < ex.instructions.length; k++)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text('${k + 1}. ${ex.instructions[k]}'),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FilledButton.icon(
                      onPressed: _next,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(
                        st.rest
                            ? (st.set == 0 ? 'EMPEZAR YA' : 'SALTAR DESCANSO')
                            : 'LISTO',
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(60),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: _steps.take(_i).any((s) => !s.rest)
                              ? _previous
                              : null,
                          icon: const Icon(Icons.skip_previous_rounded),
                          label: const Text('Anterior'),
                        ),
                        TextButton(
                          onPressed: _finish,
                          child: const Text('Finalizar'),
                        ),
                        TextButton.icon(
                          onPressed: _skipExercise,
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
      ),
    );
  }
}
