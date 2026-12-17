import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_system.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/services/local_store_provider.dart';
import '../../../shared/widgets/vyro_components.dart';
import '../../exercises/presentation/exercise_list_screen.dart';
import '../../nutrition/data/nutrition_provider.dart';
import '../../workouts/data/custom_routines_provider.dart';
import '../../workouts/data/workout_history_provider.dart';
import '../data/profile_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final themeMode = ref.watch(themeModeProvider);
    final accent = ref.watch(accentColorProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Ajustes',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          VyroDesign.spaceL,
          VyroDesign.spaceM,
          VyroDesign.spaceL,
          VyroDesign.spaceXxl,
        ),
        children: [
          Text(
            'Apariencia',
            style: context.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: VyroDesign.spaceM),
          VyroCard(
            padding: const EdgeInsets.all(VyroDesign.spaceL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tema',
                  style: context.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceS),
                Text(
                  'Elige cómo quieres ver VYRO.',
                  style: context.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceL),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('Sistema'),
                      icon: Icon(Icons.phone_android_rounded),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Claro'),
                      icon: Icon(Icons.light_mode_rounded),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Oscuro'),
                      icon: Icon(Icons.dark_mode_rounded),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(selection.first);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: VyroDesign.spaceL),
          VyroCard(
            padding: const EdgeInsets.all(VyroDesign.spaceL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Color de acento',
                            style: context.bodyLarge.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: VyroDesign.spaceS),
                          Text(
                            'Personaliza el color principal de la app.',
                            style: context.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(accentColorProvider.notifier).reset(),
                      child: const Text('Restablecer'),
                    ),
                  ],
                ),
                const SizedBox(height: VyroDesign.spaceL),
                Wrap(
                  spacing: VyroDesign.spaceL,
                  runSpacing: VyroDesign.spaceL,
                  children: [
                    for (final color in kAccentChoices)
                      _ColorDot(
                        color: color,
                        selected: accent.toARGB32() == color.toARGB32(),
                        onTap: () => ref
                            .read(accentColorProvider.notifier)
                            .setAccent(color),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: VyroDesign.spaceXxl),

          Text(
            'Cuenta',
            style: context.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: VyroDesign.spaceM),
          VyroCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Notificaciones'),
                  subtitle: const Text('Se configurarán al activar el módulo'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showInfo(
                    context,
                    'Notificaciones',
                    'Podrás activar/desactivar recordatorios de entrenamiento, agua, rachas y actividad de amigos.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacidad y datos'),
                  subtitle: const Text('Tus datos son privados por defecto'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showInfo(
                    context,
                    'Privacidad y datos',
                    'Tus datos de perfil, nutrición y entrenamiento quedan en el almacenamiento local del dispositivo. La cuenta y el correo se administran con Supabase si activaste el inicio de sesión. Esta app no sincroniza todavía el progreso con la nube. Cerrar sesión no borra los datos locales; usa “Borrar mis datos locales” en Ajustes para quitarlos. Esa acción no elimina la cuenta.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: VyroDesign.spaceL),
          VyroCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.delete_forever_outlined),
              title: const Text('Borrar mis datos locales'),
              subtitle: const Text(
                'Elimina perfil, rutinas, comidas e historial de este dispositivo',
              ),
              onTap: () => _clearLocalData(context, ref),
            ),
          ),
          const SizedBox(height: VyroDesign.spaceXxl),

          Text(
            'Acerca de',
            style: context.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: VyroDesign.spaceM),
          VyroCard(
            padding: const EdgeInsets.all(VyroDesign.spaceL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VYRO',
                  style: context.titleLarge.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceS),
                Text(
                  'Train. Progress. Evolve.',
                  style: context.bodyLarge.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceL),
                Text(
                  'Versión 1.0.0 (Fase 1 - Fundación)\nPlataforma: Android (Flutter)\nIdioma: Español',
                  style: context.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _clearLocalData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Borrar datos de este dispositivo'),
        content: const Text(
          'Se eliminarán el perfil, las rutinas, comidas, favoritos y el historial local. Esta acción no se puede deshacer y no elimina tu cuenta Supabase.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Borrar datos'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(localStoreProvider).clearPersonalData();
    ref.invalidate(userProfileProvider);
    ref.invalidate(workoutHistoryProvider);
    ref.invalidate(customRoutinesProvider);
    ref.invalidate(waterProvider);
    ref.invalidate(mealLogProvider);
    ref.invalidate(favoriteExercisesProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Datos locales eliminados de este dispositivo.'),
      ),
    );
  }

  void _showInfo(BuildContext context, String title, String message) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(VyroDesign.radiusXl),
        ),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          VyroDesign.spaceL,
          VyroDesign.spaceM,
          VyroDesign.spaceL,
          VyroDesign.spaceL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: context.titleLarge.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: VyroDesign.spaceM),
            Text(message, style: context.body.copyWith(height: 1.5)),
            const SizedBox(height: VyroDesign.spaceL),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Entendido'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? colors.onSurface : Colors.transparent,
            width: 2.5,
          ),
        ),
        child: selected
            ? Icon(Icons.check, size: 20, color: _contrast(color))
            : null,
      ),
    );
  }

  Color _contrast(Color c) =>
      c.computeLuminance() > 0.45 ? Colors.black : Colors.white;
}
