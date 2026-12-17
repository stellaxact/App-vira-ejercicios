import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_system.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../../core/services/repositories/auth_repository.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    final auth = ref.read(authRepositoryProvider);
    final result = await auth.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result.success) {
      // Redirigir al home después del login exitoso
      if (mounted) context.go('/home');
    } else {
      setState(() => _errorMessage = result.error);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      setState(
        () => _errorMessage =
            'Escribe un correo válido para recuperar tu contraseña.',
      );
      return;
    }
    setState(() => _errorMessage = null);
    final result = await ref.read(authRepositoryProvider).resetPassword(email);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.success
              ? 'Revisa tu correo para restablecer la contraseña.'
              : result.error ?? 'No se pudo enviar el correo.',
        ),
      ),
    );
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
                      'Bienvenido de vuelta',
                      style: context.hero.copyWith(color: colors.onSurface),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: VyroDesign.spaceM),
                    Text(
                      'Inicia sesión para continuar con tu progreso.',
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
                        if ((v ?? '').isEmpty) return 'Ingresa tu contraseña.';
                        if ((v ?? '').length < 6) return 'Mínimo 6 caracteres.';
                        return null;
                      },
                    ),
                    const SizedBox(height: VyroDesign.spaceS),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _resetPassword,
                        child: const Text(
                          '¿Olvidaste tu contraseña?',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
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
                          : const Text('Iniciar sesión'),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '¿No tienes cuenta?',
                          style: context.bodySmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: VyroDesign.spaceS),
                        TextButton(
                          onPressed: () => context.push('/register'),
                          child: const Text(
                            'Crear cuenta',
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
}
