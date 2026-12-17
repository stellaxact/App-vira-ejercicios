import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';

/// Repositorio de autenticación. Separa la lógica de negocio de la UI.
/// Usa Supabase Auth cuando está disponible; de lo contrario, devuelve estados
/// claros para que la UI pueda mostrar mensajes apropiados.
class AuthRepository {
  AuthRepository(this._service);
  final SupabaseService _service;

  /// Devuelve el usuario autenticado actual o null.
  User? get currentUser => _service.currentUser;
  bool get isAuthenticated => _service.isAuthenticated;
  Stream<AuthState> get authStateChanges => _service.authStateChanges;
  bool get isSupabaseReady => _service.isReady;

  /// Registra un nuevo usuario.
  Future<({bool success, String? error, User? user})> signUp({
    required String email,
    required String password,
    String? name,
  }) async {
    if (!_service.isReady) {
      return (
        success: false,
        error:
            'Supabase no configurado. Agrega SUPABASE_URL y SUPABASE_ANON_KEY en .env',
        user: null,
      );
    }
    try {
      final response = await _service.signUp(
        email: email,
        password: password,
        name: name,
      );
      // Supabase may create the user without opening a session when email
      // confirmation is enabled. The account was still created successfully.
      if (response.user != null) {
        return (success: true, error: null, user: response.user);
      }
      return (
        success: false,
        error: 'No se pudo completar el registro.',
        user: null,
      );
    } catch (e) {
      return (success: false, error: e.toString(), user: null);
    }
  }

  /// Inicia sesión.
  Future<({bool success, String? error, User? user})> signIn({
    required String email,
    required String password,
  }) async {
    if (!_service.isReady) {
      return (
        success: false,
        error:
            'Supabase no configurado. Agrega SUPABASE_URL y SUPABASE_ANON_KEY en .env',
        user: null,
      );
    }
    try {
      final response = await _service.signIn(email: email, password: password);
      if (response.user != null) {
        return (success: true, error: null, user: response.user);
      }
      return (
        success: false,
        error: 'No se pudo iniciar sesión con esos datos.',
        user: null,
      );
    } catch (e) {
      return (success: false, error: e.toString(), user: null);
    }
  }

  /// Cierra sesión.
  Future<void> signOut() async {
    await _service.signOut();
  }

  /// Reenvía verificación de correo.
  Future<({bool success, String? error})> resendConfirmation(
    String email,
  ) async {
    try {
      await _service.resendConfirmation(email);
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: e.toString());
    }
  }

  /// Restablecimiento de contraseña.
  Future<({bool success, String? error})> resetPassword(String email) async {
    if (!_service.isReady) {
      return (
        success: false,
        error: 'La recuperación requiere configurar Supabase.',
      );
    }
    try {
      await _service.resetPassword(email);
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: e.toString());
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseServiceProvider));
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  if (!repository.isSupabaseReady) return const Stream.empty();
  return repository.authStateChanges;
});
