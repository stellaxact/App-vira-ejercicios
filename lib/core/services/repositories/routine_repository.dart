import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/supabase_service.dart';

/// Repositorio de rutinas y ejercicios.
class RoutineRepository {
  RoutineRepository(this._service);
  final SupabaseService _service;

  /// Obtiene todos los ejercicios.
  Future<List<Map<String, dynamic>>> getExercises() async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    final data = await _service.getExercises();
    return List<Map<String, dynamic>>.from(data);
  }

  /// Obtiene rutinas (públicas o de un usuario específico).
  Future<List<Map<String, dynamic>>> getRoutines({String? userId}) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    final data = await _service.getRoutines(userId: userId);
    return List<Map<String, dynamic>>.from(data);
  }

  /// Crea una rutina.
  Future<Map<String, dynamic>> createRoutine(Map<String, dynamic> data) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    return await _service.insertRoutine(data);
  }
}

final routineRepositoryProvider = Provider<RoutineRepository>((ref) {
  return RoutineRepository(ref.watch(supabaseServiceProvider));
});
