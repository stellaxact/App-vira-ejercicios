import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/supabase_service.dart';

/// Repositorio de comunidad (publicaciones, comentarios, interacciones).
class CommunityRepository {
  CommunityRepository(this._service);
  final SupabaseService _service;

  /// Obtiene publicaciones públicas.
  Future<List<Map<String, dynamic>>> getPosts({int limit = 20}) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    final data = await _service.getPosts(limit: limit);
    return List<Map<String, dynamic>>.from(data);
  }

  /// Crea una publicación.
  Future<Map<String, dynamic>> createPost(Map<String, dynamic> data) async {
    if (!_service.isReady) {
      throw Exception('Supabase no configurado');
    }
    return await _service.insertPost(data);
  }
}

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository(ref.watch(supabaseServiceProvider));
});
