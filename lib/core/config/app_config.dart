import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuración central de la app.
/// Los valores reales se cargan desde .env (que no se sube al repositorio).
class AppConfig {
  AppConfig._();

  /// dotenv.env lanza si no se cargó (por ejemplo en pruebas). La app debe
  /// seguir funcionando en modo local sin credenciales.
  static Map<String, String> get _env {
    try {
      return dotenv.env;
    } catch (_) {
      return const <String, String>{};
    }
  }

  static String get supabaseUrl => _env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => _env['SUPABASE_ANON_KEY'] ?? '';
  static String get appEnv => _env['APP_ENV'] ?? 'development';

  static bool get hasSupabaseConfig {
    final url = supabaseUrl;
    final key = supabaseAnonKey;
    return url.isNotEmpty &&
        key.isNotEmpty &&
        !url.contains('YOUR_PROJECT') &&
        !key.contains('YOUR_SUPABASE_ANON_KEY');
  }

  static bool get isDev => appEnv == 'development';
}
