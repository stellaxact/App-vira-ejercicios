import 'dart:async';

import 'package:flutter/material.dart';
import '../../../shared/widgets/exercise_animation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/design_system.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/local_store.dart';
import '../../../core/services/local_store_provider.dart';
import '../../../shared/models/workout.dart';
import '../../../shared/widgets/media_visual.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../exercises/data/exercise_seed.dart';
import '../data/workout_history_provider.dart';

const _draftKey = LocalStore.kActiveWorkoutDraft;

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  const ActiveWorkoutScreen({super.key, required this.routine});
  final WorkoutRoutine routine;

  @override
  ConsumerState<ActiveWorkoutScreen> createState() =>
      _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen>
    with TickerProviderStateMixin {
  late DateTime _startedAt;
  late List<_ExerciseState> _items;
  int _restRemaining = 0;
  int _currentExerciseIndex = 0;
  Timer? _restTimer;
  Timer? _elapsedTimer;
  bool _finished = false;
  bool _finishing = false;
  bool _paused = false;
  DateTime? _pauseStartedAt;
  int _pausedSeconds = 0;
  AnimationController? _pulseController;
  late final LocalStore _store;

  @override
  void initState() {
    super.initState();
    _store = ref.read(localStoreProvider);
    _startedAt = DateTime.now();
    _items = _buildItemsFromRoutine();
    _restoreDraftIfAny();
    _startElapsedTimer();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _pulseController?.repeat(reverse: true);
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
        imageUrl: ex?.imageUrl,
        videoUrl: ex?.videoUrl,
        targetSets: re.sets,
        targetReps: re.reps,
        restSeconds: re.restSeconds,
        sets: List.generate(
          re.sets,
          (i) =>
              _SetState(setNumber: i + 1, reps: re.reps, weightKg: re.weightKg),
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
        _currentExerciseIndex =
            ((draft['currentExerciseIndex'] as num?)?.toInt() ?? 0).clamp(
              0,
              _items.length - 1,
            );
        _restRemaining = (draft['restRemaining'] as num?)?.toInt() ?? 0;
        _pausedSeconds = (draft['pausedSeconds'] as num?)?.toInt() ?? 0;
        _paused = draft['paused'] as bool? ?? false;
        _pauseStartedAt = DateTime.tryParse(
          draft['pauseStartedAt'] as String? ?? '',
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Entrenamiento recuperado. Continua donde lo dejaste.',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (_) {}
  }

  Future<void> _saveDraft() async {
    await _store.saveJson(_draftKey, {
      'routineId': widget.routine.id,
      'routineName': widget.routine.name,
      'startedAt': _startedAt.toIso8601String(),
      'currentExerciseIndex': _currentExerciseIndex,
      'restRemaining': _restRemaining,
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
    _restTimer?.cancel();
    _elapsedTimer?.cancel();
    _pulseController?.dispose();
    if (!_finished) {
      _store.saveJson(_draftKey, {
        'routineId': widget.routine.id,
        'routineName': widget.routine.name,
        'startedAt': _startedAt.toIso8601String(),
        'currentExerciseIndex': _currentExerciseIndex,
        'restRemaining': _restRemaining,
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
  double get _progress => _totalSets == 0 ? 0.0 : _doneSets / _totalSets;

  int get _nextExerciseIndex => _currentExerciseIndex + 1;
  bool get hasNextExercise => _nextExerciseIndex < _items.length;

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
      if (_restRemaining > 0) _startRest(_restRemaining);
    } else {
      _restTimer?.cancel();
      setState(() {
        _paused = true;
        _pauseStartedAt = DateTime.now();
      });
    }
    await _saveDraft();
  }

  void _startRest(int seconds) {
    if (_paused || seconds <= 0) return;
    _restTimer?.cancel();
    setState(() => _restRemaining = seconds);
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_restRemaining <= 1) {
        t.cancel();
        setState(() => _restRemaining = 0);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Descanso terminado. Siguiente serie.'),
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        setState(() => _restRemaining--);
      }
    });
  }

  Future<void> _completeSet(int ei, int si) async {
    if (_paused) return;
    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _items[ei].sets[si].done = true;
      _currentExerciseIndex = ei;
    });
    await _saveDraft();
    final rest = _items[ei].restSeconds;
    if (rest > 0) _startRest(rest);
    if (_items[ei].sets.every((s) => s.done) && ei < _items.length - 1) {
      setState(() => _currentExerciseIndex = ei + 1);
    }
  }

  Future<void> _skipToNextExercise() async {
    if (_paused) return;
    setState(() {
      if (_currentExerciseIndex < _items.length - 1) {
        _currentExerciseIndex++;
      }
    });
    _restTimer?.cancel();
    setState(() => _restRemaining = 0);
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
      final duration = finishedAt.difference(_startedAt).inSeconds;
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

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.dark(Theme.of(context).colorScheme.primary);
    final colorScheme = theme.colorScheme;
    if (_items.isEmpty || _items.any((item) => item.sets.isEmpty)) {
      return Theme(
        data: theme,
        child: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Entrenamiento')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Esta rutina no tiene ejercicios válidos.'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Volver'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    final current = _items[_currentExerciseIndex.clamp(0, _items.length - 1)];
    final nextSet =
        current.sets.where((s) => !s.done).firstOrNull ?? current.sets.last;
    final nextExercise = hasNextExercise ? _items[_nextExerciseIndex] : null;

    return Theme(
      data: theme,
      child: Builder(
        builder: (context) => PopScope(
          canPop: true,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop && !_finished) await _saveDraft();
          },
          child: Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              title: Text(
                widget.routine.name,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              centerTitle: false,
              actions: [
                TextButton(
                  onPressed: _finishing ? null : _finish,
                  child: Text(
                    _finishing ? 'Guardando…' : 'Finalizar',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(VyroDesign.spaceL),
              children: [
                // 1. Cronómetro y progreso en la parte superior
                _buildTimerSection(context, colorScheme),
                const SizedBox(height: VyroDesign.spaceM),
                if (_paused) ...[
                  Container(
                    padding: const EdgeInsets.all(VyroDesign.spaceM),
                    decoration: BoxDecoration(
                      color: colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.pause_circle_outline_rounded),
                        SizedBox(width: VyroDesign.spaceM),
                        Expanded(
                          child: Text(
                            'Entrenamiento en pausa. El cronómetro está detenido.',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: VyroDesign.spaceM),
                ],

                // 2. Descanso activo (si aplica)
                if (_restRemaining > 0) ...[
                  _buildRestBanner(context, colorScheme),
                  const SizedBox(height: VyroDesign.spaceM),
                ],

                // 3. Ejercicio actual grande con video/imagen
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.04),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(current.exerciseId),
                    child: Column(
                      children: [
                        ExerciseAnimation(exerciseId: current.exerciseId),
                        _buildCurrentExerciseCard(
                          context,
                          colorScheme,
                          current,
                          nextSet,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceM),

                // 4. Qué sigue
                if (nextExercise != null) ...[
                  _buildNextExercisePreview(context, colorScheme, nextExercise),
                  const SizedBox(height: VyroDesign.spaceM),
                ],

                // 5. Métricas y controles de serie actuales
                _buildSetControlsSection(
                  context,
                  colorScheme,
                  current,
                  nextSet,
                ),
                const SizedBox(height: VyroDesign.spaceM),

                // 6. Botones de acción grandes en la parte inferior
                _buildBottomActionBar(context, colorScheme, current),
                const SizedBox(height: VyroDesign.spaceL),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SECCIÓN: Cronómetro y progreso
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _buildTimerSection(BuildContext context, ColorScheme colorScheme) {
    return VyroCard(
      padding: const EdgeInsets.all(VyroDesign.spaceL),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TIEMPO TRANSCURRIDO',
                style: context.caption.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                formatChrono(_elapsedSeconds),
                style: const TextStyle(
                  fontSize: VyroDesign.textDisplay,
                  fontWeight: FontWeight.w900,
                  fontFamily: VyroDesign.fontDisplay,
                ),
              ),
            ],
          ),
          const SizedBox(height: VyroDesign.spaceM),
          ClipRRect(
            borderRadius: BorderRadius.circular(VyroDesign.radiusFull),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: _progress),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, progress, _) => LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.4,
                ),
                color: colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: VyroDesign.spaceM),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SizeTransition(sizeFactor: animation, child: child),
            ),
            child: Text(
              '$_doneSets de $_totalSets series completadas',
              key: ValueKey(_doneSets),
              style: context.body.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: VyroDesign.spaceM),
          OutlinedButton.icon(
            onPressed: _togglePause,
            icon: Icon(
              _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            ),
            label: Text(
              _paused ? 'Reanudar entrenamiento' : 'Pausar entrenamiento',
            ),
          ),
        ],
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SECCIÓN: Descanso activo (banner)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _buildRestBanner(BuildContext context, ColorScheme colorScheme) {
    final pulseValue = _pulseController?.value ?? 0.0;
    return AnimatedBuilder(
      animation: _pulseController!,
      builder: (_, child) {
        return Container(
          padding: const EdgeInsets.all(VyroDesign.spaceL),
          decoration: BoxDecoration(
            color: colorScheme.errorContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
            border: Border.all(color: colorScheme.error.withValues(alpha: 0.4)),
            boxShadow: [
              BoxShadow(
                color: colorScheme.error.withValues(
                  alpha: 0.2 + 0.1 * pulseValue,
                ),
                blurRadius: 12 * (1 + pulseValue),
                spreadRadius: 2 * pulseValue,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colorScheme.error,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.error.withValues(alpha: 0.5),
                      blurRadius: 12 * pulseValue,
                      spreadRadius: 2 * pulseValue,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.timer_rounded,
                  color: VyroDesign.vyroWhite,
                  size: 24,
                ),
              ),
              const SizedBox(width: VyroDesign.spaceL),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DESCANSO ACTIVO',
                      style: context.caption.copyWith(
                        color: colorScheme.error,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: VyroDesign.spaceXs),
                    Text(
                      formatChrono(_restRemaining),
                      style: const TextStyle(
                        fontSize: VyroDesign.textHeadline,
                        fontWeight: FontWeight.w900,
                        fontFamily: VyroDesign.fontDisplay,
                      ),
                    ),
                  ],
                ),
              ),
              VyroButton(
                style: VyroButtonStyle.ghost,
                width: 100,
                child: const Text('Saltar'),
                onPressed: () {
                  _restTimer?.cancel();
                  setState(() => _restRemaining = 0);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SECCIÓN: Ejercicio actual grande (imagen/video + info)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _buildCurrentExerciseCard(
    BuildContext context,
    ColorScheme colorScheme,
    _ExerciseState ex,
    _SetState nextSet,
  ) {
    final imageUrl = ex.imageUrl ?? _fallbackImageForMuscle(ex.muscleGroup);
    final videoUrl = ex.videoUrl;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VyroDesign.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Media grande (video placeholder o imagen)
          Stack(
            children: [
              VyroNetworkImage(
                url: imageUrl,
                fallbackIcon: Icons.fitness_center,
                height: 240,
                borderRadius: 0,
              ),
              Positioned(
                right: VyroDesign.spaceM,
                top: VyroDesign.spaceM,
                child: Material(
                  color: Colors.black.withValues(alpha: 0.72),
                  shape: const StadiumBorder(),
                  child: TextButton.icon(
                    onPressed: () async {
                      final opened = await openExerciseDemonstration(
                        exerciseName: ex.name,
                        videoUrl: videoUrl,
                      );
                      if (!opened && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No se pudo abrir la demostración.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.play_circle_fill_rounded),
                    label: Text(videoUrl == null ? 'Buscar guía' : 'Ver video'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VyroDesign.spaceM,
                        vertical: VyroDesign.spaceS,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.95),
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
                            color: colorScheme.onPrimary,
                          ),
                          const SizedBox(width: VyroDesign.spaceS),
                          Text(
                            'Ejercicio actual',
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
                      ex.name,
                      style: const TextStyle(
                        fontSize: VyroDesign.textHeadline,
                        fontWeight: FontWeight.w900,
                        color: VyroDesign.vyroWhite,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: VyroDesign.spaceS),
                    Text(
                      '${ex.muscleGroup}${ex.secondary.isNotEmpty ? ' · ${ex.secondary.join(' · ')}' : ''}',
                      style: const TextStyle(
                        fontSize: VyroDesign.textBody,
                        color: VyroDesign.vyroWhite,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(VyroDesign.spaceL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: VyroMetricPill(
                        label: 'Serie actual',
                        value: '${nextSet.setNumber} de ${ex.sets.length}',
                        icon: Icons.format_list_numbered_rounded,
                      ),
                    ),
                    const SizedBox(width: VyroDesign.spaceM),
                    Expanded(
                      child: VyroMetricPill(
                        label: 'Repeticiones',
                        value: '${nextSet.reps}',
                        icon: Icons.repeat_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: VyroDesign.spaceM),
                Row(
                  children: [
                    Expanded(
                      child: VyroMetricPill(
                        label: 'Peso',
                        value: nextSet.weightKg != null
                            ? '${nextSet.weightKg} kg'
                            : 'Sin peso',
                        icon: Icons.monitor_weight_rounded,
                      ),
                    ),
                    const SizedBox(width: VyroDesign.spaceM),
                    Expanded(
                      child: VyroMetricPill(
                        label: 'Descanso',
                        value: '${ex.restSeconds}s',
                        icon: Icons.timer_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: VyroDesign.spaceM),
                Text(
                  'Al completar la serie se guarda el peso y las repeticiones, y se activa el temporizador de descanso.',
                  style: context.bodySmall.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SECCIÓN: Qué sigue (preview del siguiente ejercicio)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _buildNextExercisePreview(
    BuildContext context,
    ColorScheme colorScheme,
    _ExerciseState ex,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(VyroDesign.spaceL),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.black87,
                size: 18,
              ),
            ),
            const SizedBox(width: VyroDesign.spaceL),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Qué sigue',
                    style: context.caption.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: VyroDesign.spaceXs),
                  Text(
                    ex.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: VyroDesign.textLarge,
                    ),
                  ),
                  const SizedBox(height: VyroDesign.spaceXs),
                  Text(
                    '${ex.muscleGroup} • ${ex.targetSets} series x ${ex.targetReps}',
                    style: context.bodySmall.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            VyroButton(
              style: VyroButtonStyle.outline,
              width: 72,
              onPressed: _skipToNextExercise,
              child: Semantics(
                label: 'Saltar al siguiente ejercicio',
                child: const Icon(Icons.skip_next_rounded, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SECCIÓN: Controles de serie actuales (reps, peso, completar)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _buildSetControlsSection(
    BuildContext context,
    ColorScheme colorScheme,
    _ExerciseState ex,
    _SetState nextSet,
  ) {
    final exerciseComplete = ex.sets.every((set) => set.done);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(VyroDesign.spaceL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Serie ${nextSet.setNumber} de ${ex.sets.length}',
              style: context.titleMedium.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: VyroDesign.spaceM),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: nextSet.reps.toString(),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Repeticiones',
                      labelStyle: TextStyle(fontSize: 13),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    onChanged: (v) {
                      final reps = int.tryParse(v);
                      if (reps != null && reps > 0) nextSet.reps = reps;
                      _saveDraft();
                    },
                  ),
                ),
                const SizedBox(width: VyroDesign.spaceM),
                Expanded(
                  child: TextFormField(
                    initialValue: nextSet.weightKg?.toString() ?? '',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Peso (kg)',
                      labelStyle: TextStyle(fontSize: 13),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    onChanged: (v) {
                      if (v.trim().isEmpty) {
                        nextSet.weightKg = null;
                      } else {
                        final weight = double.tryParse(v.replaceAll(',', '.'));
                        if (weight != null && weight >= 0) {
                          nextSet.weightKg = weight;
                        }
                      }
                      _saveDraft();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: VyroDesign.spaceM),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: exerciseComplete
                        ? null
                        : () => _completeSet(
                            _currentExerciseIndex,
                            nextSet.setNumber - 1,
                          ),
                    icon: const Icon(Icons.check_circle_rounded, size: 20),
                    label: Text(
                      exerciseComplete
                          ? 'Ejercicio completado'
                          : 'Completar serie',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          VyroDesign.radiusMd,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SECCIÓN: Botones de acción grandes abajo
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _buildBottomActionBar(
    BuildContext context,
    ColorScheme colorScheme,
    _ExerciseState ex,
  ) {
    return Row(
      children: [
        Expanded(
          child: VyroButton(
            style: VyroButtonStyle.outline,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 20),
                SizedBox(width: VyroDesign.spaceS),
                Text('Agregar serie'),
              ],
            ),
            onPressed: () {
              setState(
                () => ex.sets.add(
                  _SetState(setNumber: ex.sets.length + 1, reps: ex.targetReps),
                ),
              );
              _saveDraft();
            },
          ),
        ),
        const SizedBox(width: VyroDesign.spaceM),
        Expanded(
          child: VyroButton(
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.timer, size: 20),
                SizedBox(width: VyroDesign.spaceS),
                Text('Descanso'),
              ],
            ),
            onPressed: () => _startRest(ex.restSeconds),
          ),
        ),
      ],
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // HELPERS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  String formatChrono(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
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

class _ExerciseState {
  _ExerciseState({
    required this.exerciseId,
    required this.name,
    required this.muscleGroup,
    required this.secondary,
    required this.equipment,
    required this.imageUrl,
    required this.videoUrl,
    required this.targetSets,
    required this.targetReps,
    required this.restSeconds,
    required this.sets,
  });
  final String exerciseId;
  final String name;
  final String muscleGroup;
  final List<String> secondary;
  final String equipment;
  final String? imageUrl;
  final String? videoUrl;
  final int targetSets;
  final int targetReps;
  final int restSeconds;
  final List<_SetState> sets;

  Map<String, dynamic> toMap() => {
    'exerciseId': exerciseId,
    'name': name,
    'muscleGroup': muscleGroup,
    'secondary': secondary,
    'equipment': equipment,
    'imageUrl': imageUrl,
    'videoUrl': videoUrl,
    'targetSets': targetSets,
    'targetReps': targetReps,
    'restSeconds': restSeconds,
    'sets': sets.map((s) => s.toMap()).toList(),
  };

  factory _ExerciseState.fromMap(Map<String, dynamic> map) => _ExerciseState(
    exerciseId: map['exerciseId'] as String? ?? '',
    name: map['name'] as String? ?? '',
    muscleGroup: map['muscleGroup'] as String? ?? 'General',
    secondary: (map['secondary'] as List?)?.cast<String>() ?? const [],
    equipment: map['equipment'] as String? ?? '',
    imageUrl: map['imageUrl'] as String?,
    videoUrl: map['videoUrl'] as String?,
    targetSets: (map['targetSets'] as num?)?.toInt() ?? 3,
    targetReps: (map['targetReps'] as num?)?.toInt() ?? 10,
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
