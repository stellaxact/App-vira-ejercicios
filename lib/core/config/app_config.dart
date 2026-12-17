import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuración central de la app.
/// Los valores reales se cargan desde .env (que no se sube al repositorio).
class AppConfig {
  AppConfig._();

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static String get appEnv => dotenv.env['APP_ENV'] ?? 'development';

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
