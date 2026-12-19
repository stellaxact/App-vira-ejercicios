import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_system.dart';
import '../../../core/services/repositories/auth_repository.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../progress/presentation/progress_screen.dart';
import '../../workouts/data/workout_history_provider.dart';
import '../data/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final xp = ref.watch(xpProvider);
    final streak = ref.watch(streakProvider);
    final profile = ref.watch(userProfileProvider);
    ref.watch(authStateProvider);
    final auth = ref.watch(authRepositoryProvider);
    final isSignedIn = auth.isSupabaseReady && auth.currentUser != null;
    final level = (xp ~/ 100) + 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // Header de perfil
          SliverAppBar(
            expandedHeight: 260,
            floating: false,
            pinned: true,
            backgroundColor: colors.surface,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colors.primary,
                      colors.primary.withValues(alpha: 0.6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    VyroDesign.spaceL,
                    VyroDesign.spaceL,
                    VyroDesign.spaceL,
                    VyroDesign.spaceXxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: VyroDesign.vyroWhite.withValues(
                                alpha: 0.2,
                              ),
                              borderRadius: BorderRadius.circular(
                                VyroDesign.radiusXl,
                              ),
                              border: Border.all(
                                color: VyroDesign.vyroWhite,
                                width: 3,
                              ),
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              color: VyroDesign.vyroWhite,
                              size: 36,
                            ),
                          ),
                          const SizedBox(width: VyroDesign.spaceL),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  profile.name.trim().isEmpty
                                      ? 'Mi perfil VYRO'
                                      : profile.name.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: VyroDesign.textHeadline,
                                    fontWeight: FontWeight.w900,
                                    color: VyroDesign.vyroWhite,
                                  ),
                                ),
                                const SizedBox(height: VyroDesign.spaceS),
                                Text(
                                  '${profile.goal} • ${profile.level} • ${profile.daysPerWeek} días/sem',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: VyroDesign.textBody,
                                    color: VyroDesign.vyroWhite,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: VyroDesign.spaceM,
                                  vertical: VyroDesign.spaceS,
                                ),
                                decoration: BoxDecoration(
                                  color: VyroDesign.vyroWhite.withValues(
                                    alpha: 0.2,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    VyroDesign.radiusFull,
                                  ),
                                ),
                                child: Text(
                                  'Nivel $level',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: VyroDesign.vyroWhite,
                                  ),
                                ),
                              ),
                              const SizedBox(height: VyroDesign.spaceS),
                              Text(
                                '$xp XP',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: VyroDesign.vyroWhite,
                                ),
                              ),
                              const SizedBox(height: VyroDesign.spaceS),
                              Text(
                                '$streak días racha',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: VyroDesign.vyroWhite,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Contenido del perfil
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              VyroDesign.spaceL,
              VyroDesign.spaceM,
              VyroDesign.spaceL,
              VyroDesign.spaceXxl,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _profileTile(
                  context: context,
                  icon: Icons.tune_rounded,
                  title: 'Datos físicos y objetivo',
                  subtitle: 'Editar tu perfil y equipamiento',
                  onTap: () => context.push('/onboarding'),
                  color: colors.primary,
                ),
                const SizedBox(height: VyroDesign.spaceS),
                _profileTile(
                  context: context,
                  icon: Icons.insights_rounded,
                  title: 'Estadísticas y evolución',
                  subtitle: 'Historial, XP y totales',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProgressScreen(),
                    ),
                  ),
                  color: Colors.blue,
                ),
                const SizedBox(height: VyroDesign.spaceS),
                _profileTile(
                  context: context,
                  icon: Icons.emoji_events_outlined,
                  title: 'Logros y rachas',
                  subtitle: 'Se desbloquean con tu actividad real',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProgressScreen(),
                    ),
                  ),
                  color: Colors.amber,
                ),
                const SizedBox(height: VyroDesign.spaceS),
                _profileTile(
                  context: context,
                  icon: Icons.lock_outline_rounded,
                  title: 'Privacidad y datos',
                  subtitle: 'Tus datos son privados por defecto',
                  onTap: () => _openModule(
                    context,
                    'Privacidad y datos',
                    Icons.lock_outline_rounded,
                    'Tus datos se guardan localmente en este dispositivo por ahora.',
                    const [
                      'Datos locales en dispositivo.',
                      'Sin secretos en el repo.',
                    ],
                  ),
                  color: Colors.pink,
                ),
                const SizedBox(height: VyroDesign.spaceXxl),

                // Cuenta
                VyroSectionHeader(title: 'Cuenta'),
                const SizedBox(height: VyroDesign.spaceM),
                _profileTile(
                  context: context,
                  icon: isSignedIn ? Icons.logout_rounded : Icons.login_rounded,
                  title: isSignedIn ? 'Cerrar sesión' : 'Iniciar sesión',
                  subtitle: isSignedIn
                      ? auth.currentUser?.email ?? 'Sesión activa'
                      : 'Tus datos de entrenamiento permanecen en este dispositivo.',
                  onTap: isSignedIn
                      ? () async {
                          try {
                            await auth.signOut();
                            ref.invalidate(authRepositoryProvider);
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('No se pudo cerrar la sesión.'),
                                ),
                              );
                            }
                          }
                        }
                      : () => context.push('/login'),
                  color: colors.primary,
                ),
                const SizedBox(height: VyroDesign.spaceS),
                _profileTile(
                  context: context,
                  icon: Icons.settings_outlined,
                  title: 'Ajustes',
                  subtitle: 'Tema, color y preferencias',
                  onTap: () => context.push('/settings'),
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: VyroDesign.spaceXxl),

                // Versión
                Center(
                  child: Column(
                    children: [
                      Text(
                        'VYRO v1.0.0',
                        style: context.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: VyroDesign.spaceXs),
                      Text(
                        'Train. Progress. Evolve.',
                        style: context.caption.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceL),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return VyroCard(
      onTap: onTap,
      padding: const EdgeInsets.all(VyroDesign.spaceM),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: VyroDesign.spaceL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: VyroDesign.textBody,
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceXs),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: VyroDesign.textSmall,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  void _openModule(
    BuildContext context,
    String title,
    IconData icon,
    String description,
    List<String> highlights,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ModulePage(
          title: title,
          icon: icon,
          description: description,
          highlights: highlights,
        ),
      ),
    );
  }
}

class _ModulePage extends StatelessWidget {
  const _ModulePage({
    required this.title,
    required this.icon,
    required this.description,
    required this.highlights,
  });
  final String title;
  final IconData icon;
  final String description;
  final List<String> highlights;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(VyroDesign.spaceL),
        children: [
          Container(
            padding: const EdgeInsets.all(VyroDesign.spaceL),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(VyroDesign.radiusXl),
              border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
                  ),
                  child: Icon(icon, color: colors.onPrimary),
                ),
                const SizedBox(width: VyroDesign.spaceL),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Módulo en construcción',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: VyroDesign.spaceS),
                      Text(
                        description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: VyroDesign.spaceL),
          if (highlights.isNotEmpty) ...[
            Text(
              'Qué incluirá',
              style: context.titleMedium.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: VyroDesign.spaceM),
            ...highlights.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: VyroDesign.spaceM),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: colors.primary,
                    ),
                    const SizedBox(width: VyroDesign.spaceM),
                    Expanded(
                      child: Text(
                        item,
                        style: context.body.copyWith(height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
