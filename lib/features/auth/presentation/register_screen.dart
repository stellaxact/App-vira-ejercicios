import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_system.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../../core/services/repositories/auth_repository.dart';
import '../../../shared/models/user_profile.dart';
import '../../profile/data/profile_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _acceptedTerms = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController.text = ref.read(userProfileProvider).name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    if (!_acceptedTerms) {
      setState(
        () =>
            _errorMessage = 'Acepta los términos y la política de privacidad.',
      );
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    final auth = ref.read(authRepositoryProvider);
    final result = await auth.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result.success) {
      await ref
          .read(userProfileProvider.notifier)
          .save(UserProfile(name: _nameController.text.trim()));
      if (!mounted) return;
      // Con confirmación de correo activada Supabase no abre una sesión aún.
      if (auth.isAuthenticated) {
        context.go('/onboarding');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cuenta creada. Confirma tu correo e inicia sesión.'),
          ),
        );
        context.go('/login');
      }
    } else {
      setState(() => _errorMessage = result.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = ref.watch(authRepositoryProvider);

    return Scaffold(
      backgroundColor: isDark ? VyroDesign.vyroBlack : const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(VyroDesign.spaceL),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: VyroDesign.spaceL),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(
                          VyroDesign.radiusMd,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colors.primary.withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'V',
                        style: TextStyle(
                          color: VyroDesign.vyroWhite,
                          fontWeight: FontWeight.w900,
                          fontSize: 26,
                        ),
                      ),
                    ),
                    const SizedBox(height: VyroDesign.spaceXxl),
                    Text(
                      'Crea tu cuenta',
                      style: context.hero.copyWith(color: colors.onSurface),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: VyroDesign.spaceM),
                    Text(
                      'Empieza a construir tu progreso con VYRO.',
                      style: context.bodyLarge.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: VyroDesign.spaceXxl),

                    // Error message
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(VyroDesign.spaceM),
                        decoration: BoxDecoration(
                          color: colors.errorContainer.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(
                            VyroDesign.radiusMd,
                          ),
                          border: Border.all(
                            color: colors.error.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: colors.error,
                              size: 20,
                            ),
                            const SizedBox(width: VyroDesign.spaceM),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: context.bodySmall.copyWith(
                                  color: colors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: VyroDesign.spaceM),
                    ],

                    // Supabase not configured warning
                    if (!auth.isSupabaseReady) ...[
                      Container(
                        padding: const EdgeInsets.all(VyroDesign.spaceM),
                        decoration: BoxDecoration(
                          color: VyroDesign.vyroWarning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(
                            VyroDesign.radiusMd,
                          ),
                          border: Border.all(
                            color: VyroDesign.vyroWarning.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: VyroDesign.vyroWarning,
                              size: 20,
                            ),
                            const SizedBox(width: VyroDesign.spaceM),
                            Expanded(
                              child: Text(
                                'Supabase no configurado. Agrega SUPABASE_URL y SUPABASE_ANON_KEY en .env para habilitar cuentas reales.',
                                style: context.bodySmall.copyWith(
                                  color: VyroDesign.vyroWarning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: VyroDesign.spaceM),
                    ],

                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: 'Nombre completo',
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
                          size: 20,
                        ),
                        filled: true,
                      ),
                      validator: (v) {
                        final value = (v ?? '').trim();
                        if (value.isEmpty) return 'Ingresa tu nombre.';
                        if (value.length < 2) return 'El nombre es muy corto.';
                        return null;
                      },
                    ),
                    const SizedBox(height: VyroDesign.spaceM),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: const Icon(Icons.email_outlined, size: 20),
                        filled: true,
                      ),
                      validator: (v) {
                        final value = (v ?? '').trim();
                        if (value.isEmpty) return 'Ingresa tu correo.';
                        if (!value.contains('@') || !value.contains('.')) {
                          return 'Ingresa un correo válido.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: VyroDesign.spaceM),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscure,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(
                          Icons.lock_outline_rounded,
                          size: 20,
                        ),
                        suffixIcon: IconButton(
                          tooltip: _obscure ? 'Mostrar' : 'Ocultar',
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                          ),
                        ),
                        filled: true,
                      ),
                      validator: (v) {
                        final value = v ?? '';
                        if (value.isEmpty) return 'Crea una contraseña.';
                        if (value.length < 8) return 'Mínimo 8 caracteres.';
                        return null;
                      },
                    ),
                    const SizedBox(height: VyroDesign.spaceM),
                    TextFormField(
                      controller: _confirmController,
                      obscureText: _obscure,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: 'Confirmar contraseña',
                        prefixIcon: const Icon(
                          Icons.lock_reset_rounded,
                          size: 20,
                        ),
                        filled: true,
                      ),
                      validator: (v) {
                        if ((v ?? '').isEmpty) return 'Confirma tu contraseña.';
                        if (v != _passwordController.text) {
                          return 'Las contraseñas no coinciden.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: VyroDesign.spaceM),
                    CheckboxListTile(
                      value: _acceptedTerms,
                      onChanged: (v) =>
                          setState(() => _acceptedTerms = v ?? false),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      title: RichText(
                        text: TextSpan(
                          style: context.bodySmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          children: [
                            const TextSpan(text: 'Acepto los '),
                            TextSpan(
                              text: 'Términos de Uso',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.blue,
                              ),
                            ),
                            const TextSpan(text: ' y la '),
                            TextSpan(
                              text: 'Política de Privacidad',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: VyroDesign.spaceS,
                        children: [
                          TextButton(
                            onPressed: () => _showLegalDocument(
                              'Términos de uso',
                              'VYRO ofrece herramientas de entrenamiento y seguimiento con fines informativos y de organización personal; no sustituye la valoración, diagnóstico ni tratamiento de profesionales de salud.\n\nElige ejercicios y cargas adecuados a tu condición. Detente si sientes dolor, mareo o malestar y consulta a un profesional cuando tengas dudas o una condición de salud.\n\nLas demostraciones pueden abrir servicios externos. La comunidad no está disponible en esta versión. Al crear una cuenta, usa un correo propio y protege tu contraseña.',
                            ),
                            child: const Text('Leer términos'),
                          ),
                          TextButton(
                            onPressed: () => _showLegalDocument(
                              'Política de privacidad',
                              'Si activas una cuenta, Supabase Auth procesa el correo y la credencial de acceso para crear la cuenta y mantener la sesión. VYRO no guarda contraseñas en tablas propias.\n\nEn el dispositivo se guardan el perfil y objetivos de entrenamiento, rutinas, favoritos, historial de sesiones, alimentación, agua y preferencias. En esta versión esos datos no se sincronizan a la nube. Cerrar sesión no los elimina. Puedes borrar los datos locales desde Ajustes; esta opción no elimina una cuenta Supabase.\n\nLas imágenes y demostraciones usan servicios externos y pueden enviar solicitudes de red cuando se consultan. Antes de publicar VYRO, el responsable debe completar y publicar sus datos de contacto y el procedimiento para solicitar la eliminación de una cuenta.',
                            ),
                            child: const Text('Leer privacidad'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: VyroDesign.spaceL),
                    VyroButton(
                      child: _loading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: VyroDesign.vyroWhite,
                              ),
                            )
                          : const Text('Crear cuenta'),
                      onPressed: () {
                        if (!_loading) _submit();
                      },
                    ),
                    const SizedBox(height: VyroDesign.spaceL),
                    VyroButton(
                      style: VyroButtonStyle.outline,
                      child: const Text('Continuar como invitado'),
                      onPressed: () => context.go('/home'),
                    ),
                    const SizedBox(height: VyroDesign.spaceL),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          '¿Ya tienes cuenta?',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextButton(
                          onPressed: () => context.push('/login'),
                          child: const Text(
                            'Inicia sesión',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: VyroDesign.spaceL),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showLegalDocument(String title, String content) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(content)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
