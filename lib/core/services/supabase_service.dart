import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';

/// Servicio de Supabase. Se inicializa solo si existe configuración real en .env.
/// Si no hay credenciales, la app sigue funcionando en modo local (LocalStore).
class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  bool get isReady => AppConfig.hasSupabaseConfig;
  SupabaseClient get client => Supabase.instance.client;

  /// Inicializa Supabase de forma segura.
  Future<bool> init() async {
    if (!isReady) return false;
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    return true;
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // AUTH
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Registra usuario con email y contraseña.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? name,
  }) {
    return client.auth.signUp(
      email: email,
      password: password,
      data: name == null ? null : {'full_name': name},
    );
  }

  /// Inicia sesión con email y contraseña.
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return client.auth.signInWithPassword(email: email, password: password);
  }

  /// Cierra sesión.
  Future<void> signOut() => client.auth.signOut();

  /// Usuario autenticado actual.
  User? get currentUser => client.auth.currentUser;

  /// Stream de cambios de autenticación.
  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  /// Verifica si hay una sesión activa.
  bool get isAuthenticated => currentUser != null;

  /// Reenvía verificación de correo.
  Future<void> resendConfirmation(String email) async {
    await client.auth.resend(type: OtpType.signup, email: email);
  }

  /// Restablecimiento de contraseña.
  Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // PERFILES
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Future<PostgrestMap> getProfile(String userId) {
    return client.from('profiles').select().eq('id', userId).single();
  }

  Future<PostgrestMap> upsertProfile(Map<String, dynamic> data) {
    return client.from('profiles').upsert(data).select().single();
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // ENTRENAMIENTOS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Future<PostgrestList> getWorkoutSessions(String userId) {
    return client
        .from('workout_sessions')
        .select('*, workout_sets(*)')
        .eq('user_id', userId)
        .order('started_at', ascending: false);
  }

  Future<PostgrestMap> insertWorkoutSession(Map<String, dynamic> data) {
    return client.from('workout_sessions').insert(data).select().single();
  }

  Future<PostgrestList> insertWorkoutSets(List<Map<String, dynamic>> sets) {
    return client.from('workout_sets').insert(sets).select();
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // NUTRICIÓN
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Future<PostgrestList> getMealEntries(String userId, String date) {
    return client
        .from('meal_entries')
        .select()
        .eq('user_id', userId)
        .eq('date', date)
        .order('created_at', ascending: false);
  }

  Future<PostgrestMap> insertMealEntry(Map<String, dynamic> data) {
    return client.from('meal_entries').insert(data).select().single();
  }

  Future<PostgrestList> getWaterRecords(String userId, String date) {
    return client
        .from('water_records')
        .select()
        .eq('user_id', userId)
        .eq('date', date);
  }

  Future<PostgrestMap> insertWaterRecord(Map<String, dynamic> data) {
    return client.from('water_records').insert(data).select().single();
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // RUTINAS Y EJERCICIOS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Future<PostgrestList> getExercises() {
    return client.from('exercises').select().order('name');
  }

  Future<PostgrestList> getRoutines({String? userId}) {
    final query = client.from('routines').select('*, routine_exercises(*)');
    if (userId != null) {
      return query
          .eq('creator_id', userId)
          .order('created_at', ascending: false);
    }
    return query
        .eq('visibility', 'public')
        .order('created_at', ascending: false);
  }

  Future<PostgrestMap> insertRoutine(Map<String, dynamic> data) {
    return client.from('routines').insert(data).select().single();
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // COMUNIDAD
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Future<PostgrestList> getPosts({int limit = 20}) {
    return client
        .from('posts')
        .select('*, profiles(*), comments(*), interactions(*)')
        .eq('visibility', 'public')
        .order('created_at', ascending: false)
        .limit(limit);
  }

  Future<PostgrestMap> insertPost(Map<String, dynamic> data) {
    return client.from('posts').insert(data).select().single();
  }
}

final supabaseServiceProvider = Provider<SupabaseService>(
  (_) => SupabaseService.instance,
);
