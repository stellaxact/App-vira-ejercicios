import 'package:flutter/material.dart';

import '../../../shared/widgets/vyro_card.dart';
import '../../exercises/presentation/exercise_list_screen.dart';
import 'history_screen.dart';
import 'routine_builder_screen.dart';
import 'routines_screen.dart';

class TrainScreen extends StatelessWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Entrenar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          VyroCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tu entrenamiento, a tu manera',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Explora ejercicios, usa rutinas prediseñadas o crea la tuya.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Herramientas'),
          const SizedBox(height: 12),
          _ToolTile(
            icon: Icons.menu_book_rounded,
            title: 'Biblioteca de ejercicios',
            subtitle: 'Busca por músculo, equipo y dificultad',
            onTap: () => _go(context, const ExerciseListScreen()),
          ),
          _ToolTile(
            icon: Icons.auto_awesome_rounded,
            title: 'Rutinas recomendadas',
            subtitle: 'Rutinas listas por objetivo y nivel',
            onTap: () => _go(context, const RoutinesScreen()),
          ),
          _ToolTile(
            icon: Icons.build_rounded,
            title: 'Crear rutina',
            subtitle: 'Construye tu rutina personalizada',
            onTap: () => _go(context, const RoutineBuilderScreen()),
          ),
          _ToolTile(
            icon: Icons.history_rounded,
            title: 'Historial',
            subtitle: 'Revisa tus entrenamientos realizados',
            onTap: () => _go(context, const HistoryScreen()),
          ),
        ],
      ),
    );
  }

  static void _go(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: VyroCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: colors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
