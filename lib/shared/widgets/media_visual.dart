import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre el video asociado o una búsqueda de demostraciones para ese ejercicio.
Future<bool> openExerciseDemonstration({
  required String exerciseName,
  String? videoUrl,
}) async {
  final directUri = Uri.tryParse(videoUrl ?? '');
  final uri =
      directUri != null &&
          directUri.hasScheme &&
          (directUri.scheme == 'https' || directUri.scheme == 'http')
      ? directUri
      : Uri.https('www.youtube.com', '/results', {
          'search_query': '$exerciseName técnica correcta ejercicio',
        });
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Imagen de red con fallback visual (para mantener diseño rico sin assets locales).
class NetworkCoverImage extends StatelessWidget {
  const NetworkCoverImage({
    super.key,
    required this.url,
    required this.fallbackIcon,
    this.height = 160,
    this.borderRadius = 16,
    this.overlay,
  });

  final String url;
  final IconData fallbackIcon;
  final double height;
  final double borderRadius;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: colors.primaryContainer.withValues(alpha: 0.45),
                alignment: Alignment.center,
                child: Icon(fallbackIcon, size: 48, color: colors.primary),
              ),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                  alignment: Alignment.center,
                  child: const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
            ?overlay,
          ],
        ),
      ),
    );
  }
}
