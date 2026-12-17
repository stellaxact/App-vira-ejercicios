import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/supabase_service.dart';

/// Repositorio de nutrición (comidas, agua, macros).
class NutritionRepository {
  NutritionRepository(this._service);
  final SupabaseService _service;

  /// Registra una comida.
  Future<Map<String, dynamic>> addMeal(Map<String, dynamic> data) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    return await _service.insertMealEntry(data);
  }

  /// Obtiene comidas de un usuario en una fecha.
  Future<List<Map<String, dynamic>>> getMeals(
    String userId,
    String date,
  ) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    final data = await _service.getMealEntries(userId, date);
    return List<Map<String, dynamic>>.from(data);
  }

  /// Registra consumo de agua.
  Future<Map<String, dynamic>> addWater(Map<String, dynamic> data) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    return await _service.insertWaterRecord(data);
  }

  /// Obtiene registros de agua de un usuario en una fecha.
  Future<List<Map<String, dynamic>>> getWater(
    String userId,
    String date,
  ) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    final data = await _service.getWaterRecords(userId, date);
    return List<Map<String, dynamic>>.from(data);
  }
}

final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  return NutritionRepository(ref.watch(supabaseServiceProvider));
});
