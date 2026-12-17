import 'package:flutter/material.dart';

import '../../../core/theme/design_system.dart';
import '../../../shared/widgets/vyro_components.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Comunidad',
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
          VyroCard(
            padding: const EdgeInsets.all(VyroDesign.spaceL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Entrena acompañado',
                  style: context.titleLarge.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: VyroDesign.spaceM),
                Text(
                  'La comunidad de VYRO será un espacio para compartir progreso, rutinas y motivación con respeto y seguridad.',
                  style: context.body.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: VyroDesign.spaceL),
          VyroSectionHeader(title: 'Próximamente en comunidad'),
          const SizedBox(height: VyroDesign.spaceM),
          _communityTile(
            context,
            Icons.dynamic_feed_rounded,
            'Feed de publicaciones',
            'Fotos, logros y entrenamientos compartidos',
            colors.primary,
          ),
          const SizedBox(height: VyroDesign.spaceS),
          _communityTile(
            context,
            Icons.emoji_events_rounded,
            'Retos y desafíos',
            'Participa en desafíos comunitarios',
            Colors.amber,
          ),
          const SizedBox(height: VyroDesign.spaceS),
          _communityTile(
            context,
            Icons.group_rounded,
            'Amigos',
            'Sigue personas y crea tu círculo',
            Colors.blue,
          ),
          const SizedBox(height: VyroDesign.spaceS),
          _communityTile(
            context,
            Icons.shield_rounded,
            'Seguridad y reportes',
            'Herramientas para una comunidad sana',
            Colors.pink,
          ),
          const SizedBox(height: VyroDesign.spaceXxl),
          VyroCard(
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: colors.primary),
                const SizedBox(width: VyroDesign.spaceM),
                Expanded(
                  child: Text(
                    'No se muestran publicaciones ficticias. El feed se activará cuando el backend y la moderación estén listos.',
                    style: context.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _communityTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return VyroCard(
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
          const SizedBox.shrink(),
        ],
      ),
    );
  }
}
