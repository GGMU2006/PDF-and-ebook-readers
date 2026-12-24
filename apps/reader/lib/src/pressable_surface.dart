import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// A quiet card surface that answers a touch immediately.
///
/// The scale is small (less than 2%) and the ink highlight lives on the
/// Material itself, so the press is visible on touch-down without waiting for
/// the tap to complete. The scale is skipped when the platform asks for
/// reduced motion; the colour feedback remains.
class PressableSurface extends StatefulWidget {
  const PressableSurface({
    super.key,
    required this.onTap,
    required this.child,
    this.borderRadius = 22,
    this.color,
    this.padding = EdgeInsets.zero,
    this.showShadow = true,
  });

  final VoidCallback? onTap;
  final Widget child;
  final double borderRadius;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final bool showShadow;

  @override
  State<PressableSurface> createState() => _PressableSurfaceState();
}

class _PressableSurfaceState extends State<PressableSurface> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(widget.borderRadius);
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.72)),
    );

    final surface = Material(
      color: widget.color ?? scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: shape,
        onTap: widget.onTap,
        onHighlightChanged: widget.onTap == null ? null : _setPressed,
        splashColor: scheme.primary.withValues(alpha: 0.075),
        highlightColor: scheme.primary.withValues(alpha: 0.035),
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );

    final shadowed = widget.showShadow
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.055),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: surface,
          )
        : surface;

    return AnimatedScale(
      scale: _pressed ? 0.985 : 1,
      duration: AppMotion.scaled(context, AppMotion.press),
      curve: AppMotion.easeOut,
      child: shadowed,
    );
  }
}
