import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/supabase_service.dart';

/// Repositorio de entrenamientos y rutinas.
class WorkoutRepository {
  WorkoutRepository(this._service);
  final SupabaseService _service;

  /// Guarda una sesión de entrenamiento completa en Supabase.
  Future<void> saveSession({
    required String userId,
    required String routineId,
    required String routineName,
    required DateTime startedAt,
    required DateTime finishedAt,
    required int durationSeconds,
    required List<Map<String, dynamic>> exercises,
  }) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }

    final sessionData = {
      'user_id': userId,
      'routine_id': routineId,
      'routine_name': routineName,
      'started_at': startedAt.toIso8601String(),
      'finished_at': finishedAt.toIso8601String(),
      'duration_seconds': durationSeconds,
      'total_sets': exercises.fold(0, (a, e) => a + (e['sets'] as List).length),
      'total_reps': exercises.fold<int>(
        0,
        (a, e) =>
            a +
            (e['sets'] as List).fold<int>(
              0,
              (b, s) => b + (s['reps'] as int? ?? 0),
            ),
      ),
      'total_volume': exercises.fold<double>(
        0.0,
        (a, e) =>
            a +
            (e['sets'] as List).fold<double>(0.0, (b, s) {
              final reps = s['reps'] as int? ?? 0;
              final weight = s['weight_kg'] as num? ?? 0;
              return b + (weight * reps);
            }),
      ),
    };

    final session = await _service.insertWorkoutSession(sessionData);

    final setsData = exercises.expand((e) {
      final exerciseId = e['exerciseId'] as String?;
      final exerciseName = e['exerciseName'] as String?;
      return (e['sets'] as List).asMap().entries.map((entry) {
        final i = entry.key;
        final s = entry.value as Map<String, dynamic>;
        return {
          'session_id': session['id'],
          'exercise_id': exerciseId,
          'exercise_name': exerciseName,
          'set_number': s['setNumber'] as int? ?? i + 1,
          'reps': s['reps'] as int?,
          'weight_kg': s['weightKg'] as num?,
          'completed': s['done'] as bool? ?? false,
        };
      });
    }).toList();

    if (setsData.isNotEmpty) {
      await _service.insertWorkoutSets(setsData);
    }
  }

  /// Obtiene el historial de entrenamientos de un usuario.
  Future<List<Map<String, dynamic>>> getHistory(String userId) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    final data = await _service.getWorkoutSessions(userId);
    return List<Map<String, dynamic>>.from(data);
  }

  /// Obtiene las rutinas del usuario (o públicas si no hay usuario).
  Future<List<Map<String, dynamic>>> getRoutines({String? userId}) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    final data = await _service.getRoutines(userId: userId);
    return List<Map<String, dynamic>>.from(data);
  }

  /// Crea una rutina personalizada.
  Future<Map<String, dynamic>> createRoutine(Map<String, dynamic> data) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    return await _service.insertRoutine(data);
  }
}

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  return WorkoutRepository(ref.watch(supabaseServiceProvider));
});
