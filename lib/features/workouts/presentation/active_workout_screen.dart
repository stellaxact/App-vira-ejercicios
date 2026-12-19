import 'dart:async';

import 'package:flutter/material.dart';
import '../../../core/services/voice_coach.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/design_system.dart';
import '../../../core/services/local_store.dart';
import '../../../core/services/local_store_provider.dart';
import '../../../shared/models/workout.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../../shared/widgets/exercise_media.dart';
import '../../exercises/data/exercise_seed.dart';
import '../data/workout_history_provider.dart';
import 'guided_workout_view.dart';

const _draftKey = LocalStore.kActiveWorkoutDraft;

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  const ActiveWorkoutScreen({super.key, required this.routine});
  final WorkoutRoutine routine;

  @override
  ConsumerState<ActiveWorkoutScreen> createState() =>
      _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen>
    with WidgetsBindingObserver {
  late DateTime _startedAt;
  late List<_ExerciseState> _items;
  int _restRemaining = 0;
  int _currentExerciseIndex = 0;
  Timer? _restTimer;
  Timer? _workTimer;
  int _workRemaining = 0;
  final _voice = VoiceCoach();
  Timer? _elapsedTimer;
  bool _finished = false;
  bool _finishing = false;
  bool _paused = false;
  DateTime? _pauseStartedAt;
  int _pausedSeconds = 0;
  late final LocalStore _store;
  bool _showIntro = true;
  bool _started = false;
  String _coachMessage = 'Pulsa comenzar y la voz te guiará paso a paso.';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _store = ref.read(localStoreProvider);
    _startedAt = DateTime.now();
    _items = _buildItemsFromRoutine();
    _restoreDraftIfAny();
    _startElapsedTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_started) return;
      if (!_paused && _restRemaining > 0) {
        _startRest(_restRemaining);
      } else if (!_paused && _workRemaining > 0) {
        _startTimedWork(resuming: true);
      }
      if (!_paused) {
        _say('Entrenamiento recuperado. Continúa donde lo dejaste.');
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused ||
            state == AppLifecycleState.detached) &&
        !_paused &&
        !_finished &&
        !_finishing) {
      unawaited(_togglePause());
    }
  }

  List<_ExerciseState> _buildItemsFromRoutine() {
    return widget.routine.exercises.map((re) {
      final ex = kExerciseSeed.where((e) => e.id == re.exerciseId).firstOrNull;
      return _ExerciseState(
        exerciseId: re.exerciseId,
        name: ex?.name ?? re.exerciseId,
        muscleGroup: ex?.muscleGroup ?? 'General',
        secondary: ex?.secondaryMuscles ?? const [],
        equipment: ex?.equipment ?? '',
        description: ex?.description ?? '',
        instructions: ex?.instructions ?? const [],
        tips: ex?.tips ?? const [],
        breathing: ex?.breathing ?? '',
        imageUrl:
            ex == null ? null : exerciseImageUrl(ex.id, ex.imageUrl ?? ''),
        videoUrl: ex?.videoUrl,
        targetSets: re.sets,
        targetReps: re.reps,
        durationSeconds: re.durationSeconds,
        restSeconds: re.restSeconds,
        sets: List.generate(
          re.sets,
          (i) => _SetState(
            setNumber: i + 1,
            reps: re.durationSeconds == null ? re.reps : 0,
            weightKg: re.weightKg,
          ),
        ),
      );
    }).toList();
  }

  void _startElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished || _paused) return;
      setState(() {});
    });
  }

  Future<void> _restoreDraftIfAny() async {
    final draft = _store.readJson(_draftKey);
    if (draft == null || draft['routineId'] != widget.routine.id) return;
    // Los borradores de versiones anteriores no traen descripción ni pasos.
    final saved = (draft['items'] as List?) ?? const [];
    if (!saved.every((e) => e is Map && e.containsKey('description'))) return;
    try {
      final started = DateTime.tryParse(draft['startedAt'] as String? ?? '');
      final items = ((draft['items'] as List?) ?? [])
          .whereType<Map>()
          .map((e) => _ExerciseState.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      if (started == null || items.isEmpty) return;
      if (!mounted) return;
      setState(() {
        _startedAt = started;
        _items = items;
        _showIntro = false;
        _started = true;
        _currentExerciseIndex =
            ((draft['currentExerciseIndex'] as num?)?.toInt() ?? 0).clamp(
              0,
              _items.length - 1,
            );
        _restRemaining = (draft['restRemaining'] as num?)?.toInt() ?? 0;
        _workRemaining = (draft['workRemaining'] as num?)?.toInt() ?? 0;
        _pausedSeconds = (draft['pausedSeconds'] as num?)?.toInt() ?? 0;
        _paused = draft['paused'] as bool? ?? false;
        _pauseStartedAt = DateTime.tryParse(
          draft['pauseStartedAt'] as String? ?? '',
        );
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Entrenamiento recuperado. Continúa donde lo dejaste.',
              ),
            ),
          );
        }
      });
    } catch (_) {}
  }

  Future<void> _saveDraft() async {
    await _store.saveJson(_draftKey, {
      'routineId': widget.routine.id,
      'routineName': widget.routine.name,
      'startedAt': _startedAt.toIso8601String(),
      'currentExerciseIndex': _currentExerciseIndex,
      'restRemaining': _restRemaining,
      'workRemaining': _workRemaining,
      'paused': _paused,
      'pausedSeconds': _pausedSeconds,
      'pauseStartedAt': _pauseStartedAt?.toIso8601String(),
      'items': _items.map((e) => e.toMap()).toList(),
    });
  }

  Future<void> _clearDraft() async {
    await _store.remove(_draftKey);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _restTimer?.cancel();
    _workTimer?.cancel();
    _elapsedTimer?.cancel();
    _voice.stop();
    if (_started && !_finished) {
      _store.saveJson(_draftKey, {
        'routineId': widget.routine.id,
        'routineName': widget.routine.name,
        'startedAt': _startedAt.toIso8601String(),
        'currentExerciseIndex': _currentExerciseIndex,
        'restRemaining': _restRemaining,
        'workRemaining': _workRemaining,
        'paused': _paused,
        'pausedSeconds': _pausedSeconds,
        'pauseStartedAt': _pauseStartedAt?.toIso8601String(),
        'items': _items.map((e) => e.toMap()).toList(),
      });
    }
    super.dispose();
  }

  int get _elapsedSeconds {
    final ongoingPause = _paused && _pauseStartedAt != null
        ? DateTime.now().difference(_pauseStartedAt!).inSeconds
        : 0;
    return (DateTime.now().difference(_startedAt).inSeconds -
            _pausedSeconds -
            ongoingPause)
        .clamp(0, 1 << 31);
  }

  int get _totalSets => _items.fold(0, (a, e) => a + e.sets.length);
  int get _doneSets =>
      _items.fold(0, (a, e) => a + e.sets.where((s) => s.done).length);

  int get _nextExerciseIndex => _currentExerciseIndex + 1;
  bool get hasNextExercise => _nextExerciseIndex < _items.length;

  int get _estimatedSeconds => _items.fold<int>(
        0,
        (total, e) =>
            total +
            e.sets.length *
                ((e.durationSeconds ?? e.targetReps * 3) + e.restSeconds),
      );

  /// Muestra el mensaje en pantalla y lo dice en voz alta.
  void _say(String message) {
    if (!mounted) return;
    setState(() => _coachMessage = message);
    _voice.say(message);
  }

  Future<void> _beginWorkout() async {
    if (_started) return;
    setState(() {
      _showIntro = false;
      _started = true;
    });
    _startElapsedTimer();
    _announceStart();
    await _saveDraft();
  }

  Future<void> _togglePause() async {
    if (_paused) {
      final pausedAt = _pauseStartedAt;
      if (pausedAt != null) {
        _pausedSeconds += DateTime.now().difference(pausedAt).inSeconds;
      }
      setState(() {
        _paused = false;
        _pauseStartedAt = null;
      });
      _startElapsedTimer();
      _say('Entrenamiento reanudado. Vamos con la siguiente serie.');
      if (_restRemaining > 0) _startRest(_restRemaining);
      if (_workRemaining > 0) _startTimedWork(resuming: true);
    } else {
      _restTimer?.cancel();
      _workTimer?.cancel();
      _say('Entrenamiento en pausa. Pulsa reanudar cuando estés listo.');
      setState(() {
        _paused = true;
        _pauseStartedAt = DateTime.now();
      });
    }
    await _saveDraft();
  }

  String _setText(_ExerciseState e, int i) =>
      'Serie ${i + 1} de ${e.sets.length}, ${e.sets[i].reps} repeticiones.';

  void _announceStart() {
    if (_items.isEmpty) return;
    final current = _items[_currentExerciseIndex];
    final index = current.sets.indexWhere((s) => !s.done).clamp(
      0,
      current.sets.length - 1,
    );
    _say(
      'Comienza ${widget.routine.name}. ${_items.length} ejercicios, $_totalSets series, '
      'unos ${(_estimatedSeconds / 60).round()} minutos. '
      'Ejercicio 1 de ${_items.length}: ${current.name}. ${_setText(current, index)} '
      'La voz te avisará de cada descanso y de lo que falta.',
    );
  }

  void _announceExercise(_ExerciseState e, {String prefix = ''}) {
    final instruction = e.durationSeconds != null
        ? 'Mantén el esfuerzo ${e.durationSeconds} segundos.'
        : 'Haz ${e.targetReps > 0 ? e.targetReps : e.sets.first.reps} repeticiones por serie.';
    final technique = e.instructions.isEmpty
        ? ''
        : ' ${e.instructions.first}';
    final position = _items.indexOf(e) + 1;
    final next = position < _items.length ? _items[position].name : null;
    _say(
      '${prefix}Ejercicio $position de ${_items.length}: ${e.name}. $instruction$technique'
      '${next == null ? '' : ' Después, $next.'} '
      'Te faltan ${_totalSets - _doneSets} ${_totalSets - _doneSets == 1 ? 'serie' : 'series'}.',
    );
  }

  void _startRest(int seconds) {
    if (_paused || seconds <= 0) return;
    _restTimer?.cancel();
    setState(() => _restRemaining = seconds);
    final nextName = hasNextExercise
        ? _items[_nextExerciseIndex].name
        : _items[_currentExerciseIndex].name;
    _say(
      'Descansa $seconds segundos. Siguiente: $nextName. '
      'Te faltan ${_totalSets - _doneSets} ${_totalSets - _doneSets == 1 ? 'serie' : 'series'}.',
    );
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_restRemaining <= 1) {
        t.cancel();
        setState(() => _restRemaining = 0);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Descanso terminado. Siguiente serie.'),
            duration: Duration(seconds: 2),
          ),
        );
        if (_doneSets < _totalSets) {
          _announceExercise(
            _items[_currentExerciseIndex.clamp(0, _items.length - 1)],
            prefix: 'Descanso terminado. ',
          );
        }
      } else {
        setState(() => _restRemaining--);
        if (_restRemaining == 30) _say('Quedan treinta segundos de descanso.');
        if (_restRemaining == 10) _say('Diez segundos. Preparate.');
        if (_restRemaining <= 3) _say('$_restRemaining');
      }
    });
  }

  void _startTimedWork({bool resuming = false}) {
    if (_paused || _items.isEmpty) return;
    final seconds = _items[_currentExerciseIndex].durationSeconds ?? 0;
    if (seconds <= 0) return;
    _workTimer?.cancel();
    if (!resuming) {
      setState(() => _workRemaining = seconds);
      _say(
        'Empieza. ${_items[_currentExerciseIndex].name}, $seconds segundos de trabajo. '
        'Cuenta contigo, vas muy bien.',
      );
    }
    _workTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _paused) {
        timer.cancel();
        return;
      }
      if (_workRemaining <= 1) {
        timer.cancel();
        final item = _items[_currentExerciseIndex];
        final index = item.sets.indexWhere((s) => !s.done);
        if (index >= 0) unawaited(_completeSet(_currentExerciseIndex, index));
      } else {
        setState(() => _workRemaining--);
        if (_workRemaining == 10) _say('Diez segundos. Último esfuerzo.');
        if (_workRemaining <= 3) _say('$_workRemaining');
      }
    });
    unawaited(_saveDraft());
  }

  void _skipRest() {
    _restTimer?.cancel();
    setState(() => _restRemaining = 0);
    if (_items.isNotEmpty) _announceExercise(_items[_currentExerciseIndex]);
    unawaited(_saveDraft());
  }

  Future<void> _completeSet(int ei, int si) async {
    if (_paused || _items[ei].sets[si].done) return;
    _workTimer?.cancel();
    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _items[ei].sets[si].done = true;
      _currentExerciseIndex = ei;
      _workRemaining = 0;
      if (_items[ei].sets.every((s) => s.done) && ei < _items.length - 1) {
        _currentExerciseIndex = ei + 1;
      }
    });
    final rest = _items[ei].restSeconds;
    final left = _totalSets - _doneSets;
    if (left == 0) {
      _say(
        '¡Rutina completada! Buen trabajo. Pulsa guardar entrenamiento para terminar.',
      );
    } else {
      _say(
        'Serie completada. ${rest > 0 ? 'Descansa $rest segundos. ' : ''}'
        'Te faltan $left ${left == 1 ? 'serie' : 'series'}.',
      );
    }
    if (left > 0 && rest > 0) _startRest(rest);
    await _saveDraft();
  }

  void _previousExercise() {
    if (_paused || _currentExerciseIndex == 0) return;
    _restTimer?.cancel();
    _workTimer?.cancel();
    setState(() {
      _currentExerciseIndex--;
      _restRemaining = 0;
      _workRemaining = 0;
    });
    _announceExercise(_items[_currentExerciseIndex]);
    _saveDraft();
  }

  Future<void> _skipToNextExercise() async {
    if (_paused) return;
    _workTimer?.cancel();
    setState(() {
      if (_currentExerciseIndex < _items.length - 1) {
        _currentExerciseIndex++;
      }
    });
    _restTimer?.cancel();
    setState(() {
      _restRemaining = 0;
      _workRemaining = 0;
    });
    _announceExercise(_items[_currentExerciseIndex]);
    await _saveDraft();
  }

  Future<void> _finish() async {
    if (_finishing || _finished) return;
    if (_items.isEmpty || _items.any((item) => item.sets.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Esta rutina no tiene ejercicios o series válidas.'),
        ),
      );
      return;
    }
    if (_doneSets == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa al menos una serie antes de guardar.'),
        ),
      );
      return;
    }
    setState(() => _finishing = true);
    try {
      final finishedAt = DateTime.now();
      final duration = _elapsedSeconds;
      final session = WorkoutSession(
        id: 's_${_startedAt.millisecondsSinceEpoch}',
        routineId: widget.routine.id,
        routineName: widget.routine.name,
        startedAt: _startedAt,
        finishedAt: finishedAt,
        durationSeconds: duration,
        exercises: _items
            .map(
              (e) => WorkoutExerciseLog(
                exerciseId: e.exerciseId,
                exerciseName: e.name,
                sets: e.sets
                    .map(
                      (s) => WorkoutSetLog(
                        setNumber: s.setNumber,
                        reps: s.reps,
                        weightKg: s.weightKg,
                        completed: s.done,
                        durationSeconds: e.durationSeconds,
                      ),
                    )
                    .toList(),
              ),
            )
            .toList(),
      );

      await ref.read(workoutHistoryProvider.notifier).addSession(session);
      await _awardXpAndStreak(session);
      await _clearDraft();
      _finished = true;
      _restTimer?.cancel();
      _workTimer?.cancel();
      _elapsedTimer?.cancel();

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VyroDesign.radiusXl),
          ),
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: const Text(
            'Entrenamiento completado',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VyroMetricPill(
                label: 'Duración',
                value: '${(duration / 60).round()} min',
                icon: Icons.timer_rounded,
              ),
              const SizedBox(height: VyroDesign.spaceM),
              VyroMetricPill(
                label: 'Series',
                value: '${session.totalSets}/$_totalSets',
                icon: Icons.check_circle_rounded,
              ),
              const SizedBox(height: VyroDesign.spaceM),
              VyroMetricPill(
                label: 'Repeticiones',
                value: '${session.totalReps}',
                icon: Icons.repeat_rounded,
              ),
              const SizedBox(height: VyroDesign.spaceM),
              VyroMetricPill(
                label: 'Volumen',
                value: '${session.totalVolume.toStringAsFixed(0)} kg',
                icon: Icons.monitor_weight_rounded,
              ),
              const SizedBox(height: VyroDesign.spaceM),
              VyroMetricPill(
                label: 'XP ganada',
                value: '+${20 + session.totalSets * 2}',
                icon: Icons.star_rounded,
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Listo'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _finishing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar el entrenamiento: $error')),
      );
    }
  }

  Future<void> _awardXpAndStreak(WorkoutSession session) async {
    final store = _store;
    final gained = 20 + session.totalSets * 2;
    final current = store.readInt(LocalStore.kXP, 0);
    await store.saveInt(LocalStore.kXP, current + gained);

    final today = DateTime.now();
    final todayKey = '${today.year}-${today.month}-${today.day}';
    final last = store.readString(LocalStore.kLastActiveDate);
    int streak = store.readInt(LocalStore.kStreak, 0);
    if (last != todayKey) {
      final yesterday = today.subtract(const Duration(days: 1));
      final yKey = '${yesterday.year}-${yesterday.month}-${yesterday.day}';
      streak = (last == yKey) ? streak + 1 : 1;
      await store.saveInt(LocalStore.kStreak, streak);
      await store.saveString(LocalStore.kLastActiveDate, todayKey);
    }
    ref.invalidate(xpProvider);
    ref.invalidate(streakProvider);
  }

  Future<void> _editSet(_SetState set, bool timed) async {
    var reps = set.reps;
    var weight = set.weightKg;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ajustar serie'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!timed)
              TextFormField(
                initialValue: reps.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Repeticiones'),
                onChanged: (value) => reps = int.tryParse(value) ?? 0,
              ),
            TextFormField(
              initialValue: weight?.toString() ?? '',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Peso en kg (opcional)',
              ),
              onChanged: (value) => weight = value.trim().isEmpty
                  ? null
                  : double.tryParse(value.replaceAll(',', '.')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (result != true ||
        !mounted ||
        (!timed && reps < 1) ||
        (weight != null && weight! < 0)) {
      return;
    }
    setState(() {
      if (!timed) set.reps = reps;
      set.weightKg = weight;
    });
    await _saveDraft();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty || _items.any((item) => item.sets.isEmpty)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Entrenamiento')),
        body: Center(
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Volver a rutinas'),
          ),
        ),
      );
    }
    if (_showIntro) {
      return _WorkoutIntro(
        routineName: widget.routine.name,
        exerciseCount: _items.length,
        totalSets: _totalSets,
        estimatedSeconds: _estimatedSeconds,
        firstExercise: _items.first.name,
        firstExerciseId: _items.first.exerciseId,
        firstImageUrl: _items.first.imageUrl,
        onStart: _beginWorkout,
      );
    }
    final current = _items[_currentExerciseIndex.clamp(0, _items.length - 1)];
    final nextSet =
        current.sets.where((s) => !s.done).firstOrNull ?? current.sets.last;
    final complete = current.sets.every((s) => s.done);
    final next = hasNextExercise ? _items[_nextExerciseIndex] : null;
    return GuidedWorkoutView(
      title: widget.routine.name,
      exerciseId: current.exerciseId,
      exerciseName: current.name,
      muscle: current.muscleGroup,
      imageUrl: current.imageUrl,
      description: current.description,
      instructions: current.instructions,
      tips: current.tips,
      breathing: current.breathing,
      equipment: current.equipment,
      restSeconds: current.restSeconds,
      setNumber: nextSet.setNumber,
      setCount: current.sets.length,
      reps: nextSet.reps,
      weight: nextSet.weightKg,
      durationSeconds: current.durationSeconds,
      workRemaining: _workRemaining,
      restRemaining: _restRemaining,
      elapsedSeconds: _elapsedSeconds,
      doneSets: _doneSets,
      totalSets: _totalSets,
      nextName: next?.name ?? '',
      coachMessage: _coachMessage,
      exercisePosition: _currentExerciseIndex + 1,
      exerciseCount: _items.length,
      paused: _paused,
      voiceEnabled: _voice.enabled,
      currentComplete: complete,
      canPrevious: _currentExerciseIndex > 0,
      canSkip: hasNextExercise,
      onComplete: () =>
          _completeSet(_currentExerciseIndex, nextSet.setNumber - 1),
      onStartTimed: _startTimedWork,
      onPause: _togglePause,
      onVoice: () {
        setState(() => _voice.enabled = !_voice.enabled);
        if (_voice.enabled) {
          _announceExercise(current);
        } else {
          _voice.stop();
        }
      },
      onPrevious: _previousExercise,
      onSkip: _skipToNextExercise,
      onFinish: _finish,
      onSkipRest: _skipRest,
      onEdit: () => _editSet(nextSet, current.durationSeconds != null),
    );
  }
}

class _ExerciseState {
  _ExerciseState({
    required this.exerciseId,
    required this.name,
    required this.muscleGroup,
    required this.secondary,
    required this.equipment,
    required this.description,
    required this.instructions,
    required this.tips,
    required this.breathing,
    required this.imageUrl,
    required this.videoUrl,
    required this.targetSets,
    required this.targetReps,
    this.durationSeconds,
    required this.restSeconds,
    required this.sets,
  });
  final String exerciseId;
  final String name;
  final String muscleGroup;
  final List<String> secondary;
  final String equipment;
  final String description;
  final List<String> instructions;
  final List<String> tips;
  final String breathing;
  final String? imageUrl;
  final String? videoUrl;
  final int targetSets;
  final int targetReps;
  final int? durationSeconds;
  final int restSeconds;
  final List<_SetState> sets;

  Map<String, dynamic> toMap() => {
    'exerciseId': exerciseId,
    'name': name,
    'muscleGroup': muscleGroup,
    'secondary': secondary,
    'equipment': equipment,
    'description': description,
    'instructions': instructions,
    'tips': tips,
    'breathing': breathing,
    'imageUrl': imageUrl,
    'videoUrl': videoUrl,
    'targetSets': targetSets,
    'targetReps': targetReps,
    'durationSeconds': durationSeconds,
    'restSeconds': restSeconds,
    'sets': sets.map((s) => s.toMap()).toList(),
  };

  factory _ExerciseState.fromMap(Map<String, dynamic> map) => _ExerciseState(
    exerciseId: map['exerciseId'] as String? ?? '',
    name: map['name'] as String? ?? '',
    muscleGroup: map['muscleGroup'] as String? ?? 'General',
    secondary: (map['secondary'] as List?)?.cast<String>() ?? const [],
    equipment: map['equipment'] as String? ?? '',
    description: map['description'] as String? ?? '',
    instructions:
        (map['instructions'] as List?)?.cast<String>() ?? const [],
    tips: (map['tips'] as List?)?.cast<String>() ?? const [],
    breathing: map['breathing'] as String? ?? '',
    imageUrl: map['imageUrl'] as String?,
    videoUrl: map['videoUrl'] as String?,
    targetSets: (map['targetSets'] as num?)?.toInt() ?? 3,
    targetReps: (map['targetReps'] as num?)?.toInt() ?? 10,
    durationSeconds: (map['durationSeconds'] as num?)?.toInt(),
    restSeconds: (map['restSeconds'] as num?)?.toInt() ?? 60,
    sets: ((map['sets'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => _SetState.fromMap(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

class _SetState {
  _SetState({
    required this.setNumber,
    required this.reps,
    this.weightKg,
    this.done = false,
  });
  final int setNumber;
  int reps;
  double? weightKg;
  bool done;

  Map<String, dynamic> toMap() => {
    'setNumber': setNumber,
    'reps': reps,
    'weightKg': weightKg,
    'done': done,
  };
  factory _SetState.fromMap(Map<String, dynamic> map) => _SetState(
    setNumber: (map['setNumber'] as num?)?.toInt() ?? 1,
    reps: (map['reps'] as num?)?.toInt() ?? 0,
    weightKg: (map['weightKg'] as num?)?.toDouble(),
    done: map['done'] as bool? ?? false,
  );
}

/// Pantalla previa al entrenamiento: explica qué pasará y arranca la voz.
class _WorkoutIntro extends StatelessWidget {
  const _WorkoutIntro({
    required this.routineName,
    required this.exerciseCount,
    required this.totalSets,
    required this.estimatedSeconds,
    required this.firstExercise,
    required this.firstExerciseId,
    required this.firstImageUrl,
    required this.onStart,
  });

  final String routineName;
  final int exerciseCount;
  final int totalSets;
  final int estimatedSeconds;
  final String firstExercise;
  final String firstExerciseId;
  final String? firstImageUrl;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Antes de empezar')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.graphic_eq_rounded,
                      size: 44,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'TU RUTINA EMPIEZA AQUÍ',
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    routineName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'La voz te dirá qué ejercicio hacer, cuánto falta y cuándo descansar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: VyroMetricPill(
                          label: 'Ejercicios',
                          value: '$exerciseCount',
                          icon: Icons.fitness_center_rounded,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: VyroMetricPill(
                          label: 'Series',
                          value: '$totalSets',
                          icon: Icons.repeat_rounded,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: VyroMetricPill(
                          label: 'Tiempo',
                          value: '${(estimatedSeconds / 60).round()} min',
                          icon: Icons.timer_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  VyroCard(
                    padding: const EdgeInsets.all(VyroDesign.spaceM),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            VyroDesign.radiusMd,
                          ),
                          child: SizedBox(
                            width: 64,
                            height: 64,
                            child: Image.network(
                              exerciseImageUrl(
                                firstExerciseId,
                                firstImageUrl ?? '',
                              ),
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PRIMERO',
                                style: TextStyle(
                                  color: colors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                firstExercise,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      _InfoChip(icon: Icons.volume_up_rounded, label: 'Voz activada'),
                      _InfoChip(
                        icon: Icons.self_improvement_rounded,
                        label: 'Descansos automáticos',
                      ),
                      _InfoChip(
                        icon: Icons.pause_circle_outline_rounded,
                        label: 'Pausa cuando quieras',
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  FilledButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow_rounded, size: 26),
                    label: const Text('COMENZAR RUTINA'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(64),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(VyroDesign.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: colors.primary),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
