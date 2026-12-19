import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/design_system.dart';

class _PressScale extends StatefulWidget {
  const _PressScale({required this.child});

  final Widget child;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _pressed ? 0.965 : 1,
          duration: const Duration(milliseconds: 115),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

//
// COMPONENTES BASE REUTILIZABLES
//

/// Tarjeta principal de VYRO con sombra sutil y borde opcional.
class VyroCard extends StatelessWidget {
  const VyroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(VyroDesign.spaceL),
    this.onTap,
    this.border,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final BoxBorder? border;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final decoration = BoxDecoration(
      color: gradient != null
          ? null
          : (dark ? VyroDesign.vyroCardDark : VyroDesign.vyroWhite),
      gradient: gradient,
      borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
      border:
          border ??
          Border.all(
            color: colors.outlineVariant.withValues(alpha: dark ? 0.3 : 0.12),
          ),
      boxShadow: onTap != null
          ? VyroDesign.shadowMd(context)
          : VyroDesign.shadowSm(context),
    );

    final widget = ClipRRect(
      borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: decoration,
        child: Padding(padding: padding, child: child),
      ),
    );

    if (onTap == null) return widget;
    return _PressScale(
      child: InkWell(
        borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
        onTap: onTap,
        child: widget,
      ),
    );
  }
}

/// Botn principal (filled) de VYRO.
class VyroButton extends StatelessWidget {
  const VyroButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.width = double.infinity,
    this.height = 56,
    this.style = VyroButtonStyle.primary,
    this.icon,
    this.iconPosition = VyroIconPosition.left,
  });

  final Widget child;
  final VoidCallback onPressed;
  final double width;
  final double height;
  final VyroButtonStyle style;
  final Widget? icon;
  final VyroIconPosition iconPosition;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    Color bgColor, fgColor, borderColor;
    switch (style) {
      case VyroButtonStyle.primary:
        bgColor = colors.primary;
        fgColor = colors.onPrimary;
        borderColor = Colors.transparent;
        break;
      case VyroButtonStyle.secondary:
        bgColor = colors.secondaryContainer;
        fgColor = colors.onSecondaryContainer;
        borderColor = Colors.transparent;
        break;
      case VyroButtonStyle.outline:
        bgColor = Colors.transparent;
        fgColor = colors.primary;
        borderColor = colors.primary;
        break;
      case VyroButtonStyle.ghost:
        bgColor = Colors.transparent;
        fgColor = colors.onSurfaceVariant;
        borderColor = Colors.transparent;
        break;
    }

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null && iconPosition == VyroIconPosition.left) ...[
          icon!,
          const SizedBox(width: VyroDesign.spaceM),
        ],
        Flexible(child: child),
        if (icon != null && iconPosition == VyroIconPosition.right) ...[
          const SizedBox(width: VyroDesign.spaceM),
          icon!,
        ],
      ],
    );

    return SizedBox(
      width: width,
      height: height,
      child: _PressScale(
        child: FilledButton.tonal(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: bgColor,
            foregroundColor: fgColor,
            side: BorderSide(color: borderColor),
            shape: const StadiumBorder(),
            elevation: style == VyroButtonStyle.primary ? 1 : 0,
            shadowColor: colors.primary.withValues(alpha: 0.28),
            overlayColor: fgColor.withValues(alpha: 0.1),
          ),
          child: content,
        ),
      ),
    );
  }
}

enum VyroButtonStyle { primary, secondary, outline, ghost }

enum VyroIconPosition { left, right }

/// Botn con cono circular.
class VyroIconButton extends StatelessWidget {
  const VyroIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 44,
    this.color,
    this.backgroundColor,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final double size;
  final Color? color;
  final Color? backgroundColor;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip ?? '',
      child: _PressScale(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color:
                backgroundColor ??
                colors.surfaceContainerHighest.withValues(alpha: 0.4),
            shape: BoxShape.circle,
            boxShadow: VyroDesign.shadowSm(context),
          ),
          child: IconButton(
            onPressed: onPressed,
            icon: Icon(icon, color: color ?? colors.primary, size: 22),
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
            tooltip: tooltip,
            style: IconButton.styleFrom(
              overlayColor: (color ?? colors.primary).withValues(alpha: 0.12),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chip tctil grande para filtros y seleccin.
class VyroChip extends StatelessWidget {
  const VyroChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.color,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final IconData? icon;
  final Color? color;

  static IconData? _iconFor(String l) => switch (l.toLowerCase()) {
    'pecho' => Icons.fitness_center_rounded,
    'espalda' => Icons.rowing_rounded,
    'piernas' => Icons.directions_run_rounded,
    'hombros' => Icons.accessibility_new_rounded,
    'brazos' || 'bíceps' || 'tríceps' => Icons.sports_gymnastics_rounded,
    'abdomen' || 'core' => Icons.self_improvement_rounded,
    'glúteos' => Icons.airline_seat_legroom_extra_rounded,
    'cardio' => Icons.favorite_rounded,
    'todos' => Icons.apps_rounded,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final active = color ?? colors.primary;
    return FilterChip(
      showCheckmark: false,
      selected: selected,
      onSelected: onSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if ((icon ?? _iconFor(label)) != null) ...[
            Icon(
              icon ?? _iconFor(label),
              size: 20,
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
            const SizedBox(width: VyroDesign.spaceS),
          ],
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ],
      ),
      selectedColor: active,
      checkmarkColor: colors.onPrimary,
      backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.4),
      labelStyle: TextStyle(
        color: selected ? colors.onPrimary : colors.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: selected ? active : colors.outlineVariant.withValues(alpha: 0.5),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VyroDesign.radiusFull),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: VyroDesign.spaceL,
        vertical: VyroDesign.spaceM,
      ),
    );
  }
}

/// Pill con etiqueta + valor (mtricas rpidas).
class VyroMetricPill extends StatelessWidget {
  const VyroMetricPill({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accentColor = color ?? colors.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(
        horizontal: VyroDesign.spaceM,
        vertical: VyroDesign.spaceM,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              if (icon != null) ...[
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 15, color: accentColor),
                ),
                const SizedBox(width: VyroDesign.spaceS),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: VyroDesign.textCaption,
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: VyroDesign.spaceS),
          Text(
            value,
            style: const TextStyle(
              fontSize: VyroDesign.textTitle,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Encabezado de seccin con ttulo y accin opcional.
class VyroSectionHeader extends StatelessWidget {
  const VyroSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: VyroDesign.spaceL),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.titleMedium.copyWith(color: colors.onSurface),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: VyroDesign.spaceXs),
                  Text(
                    subtitle!,
                    style: context.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// Imagen de red con fallback visual sofisticado.
class VyroNetworkImage extends StatelessWidget {
  const VyroNetworkImage({
    super.key,
    required this.url,
    required this.fallbackIcon,
    this.height,
    this.borderRadius = VyroDesign.radiusMd,
    this.fit = BoxFit.cover,
    this.overlayGradient = true,
  });

  final String url;
  final IconData fallbackIcon;
  final double? height;
  final double borderRadius;
  final BoxFit fit;
  final bool overlayGradient;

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
              fit: fit,
              errorBuilder: (_, _, _) => Container(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                alignment: Alignment.center,
                child: Icon(
                  fallbackIcon,
                  size: 48,
                  color: colors.onSurfaceVariant,
                ),
              ),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.4),
                  alignment: Alignment.center,
                  child: const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                );
              },
            ),
            if (overlayGradient)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.5),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Barra de progreso estilizada de VYRO.
class VyroProgressBar extends StatelessWidget {
  const VyroProgressBar({
    super.key,
    required this.progress,
    this.height = 8,
    this.color,
    this.backgroundColor,
  });

  final double progress;
  final double height;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(VyroDesign.radiusFull),
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor:
            backgroundColor ??
            colors.surfaceContainerHighest.withValues(alpha: 0.4),
        color: color ?? colors.primary,
      ),
    );
  }
}

/// Separador de seccin con texto opcional.
class VyroDivider extends StatelessWidget {
  const VyroDivider({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (label == null) {
      return Divider(
        color: colors.outlineVariant.withValues(alpha: 0.3),
        height: 1,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: VyroDesign.spaceL),
      child: Row(
        children: [
          Expanded(
            child: Divider(color: colors.outlineVariant.withValues(alpha: 0.3)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: VyroDesign.spaceM),
            child: Text(
              label!,
              style: context.caption.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Divider(color: colors.outlineVariant.withValues(alpha: 0.3)),
          ),
        ],
      ),
    );
  }
}

/// Estado vaco (empty state) con ilustracin opcional.
class VyroEmptyState extends StatelessWidget {
  const VyroEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: colors.primary),
          ),
          const SizedBox(height: VyroDesign.spaceL),
          Text(
            title,
            style: context.titleMedium.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: VyroDesign.spaceS),
          Text(
            message,
            style: context.body.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: VyroDesign.spaceL),
            VyroButton(
              onPressed: onAction!,
              width: 220,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Formateador de tiempo para cronmetros.
String formatChrono(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  if (h > 0) {
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

/// Formateador de fecha corta en espaol.
String formatDateShort(DateTime date) {
  final now = DateTime.now();
  final diff = now.difference(date).inDays;
  if (diff == 0) return 'Hoy';
  if (diff == 1) return 'Ayer';
  if (diff < 7) return DateFormat('EEEE', 'es').format(date);
  return DateFormat('dd/MM/yyyy', 'es').format(date);
}
