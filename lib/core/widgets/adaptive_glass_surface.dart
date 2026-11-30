import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/theme_studio_controller.dart';
import 'finora_modal_scope.dart';

/// Neutral card surfaces follow the shared opacity/blur controls. Brand fills,
/// gradients and fully transparent layout containers retain their appearance.
class AdaptiveGlassSurface extends StatelessWidget {
  final Widget? child;
  final AlignmentGeometry? alignment;
  final EdgeInsetsGeometry? padding, margin;
  final Decoration? decoration, foregroundDecoration;
  final Color? color;
  final double? width, height;
  final BoxConstraints? constraints;
  final Matrix4? transform;
  final AlignmentGeometry? transformAlignment;
  final Clip clipBehavior;
  const AdaptiveGlassSurface(
      {super.key,
      this.child,
      this.alignment,
      this.padding,
      this.margin,
      this.decoration,
      this.foregroundDecoration,
      this.color,
      this.width,
      this.height,
      this.constraints,
      this.transform,
      this.transformAlignment,
      this.clipBehavior = Clip.none});

  @override
  Widget build(BuildContext context) {
    final glassState = context.select<ThemeStudioController?, (bool, double, double, bool)>(
      (s) => s == null
          ? (false, 0.94, 0.0, false)
          : (true, s.glassOpacity, s.glassBlur, s.cardBackdropBlur),
    );
    final hasStudio = glassState.$1;
    final glassOpacity = glassState.$2;
    final glassBlur = glassState.$3;
    final cardBackdropBlur = glassState.$4;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final insideModal = FinoraModalScope.isInsideModal(context);
    final box =
        decoration is BoxDecoration ? decoration as BoxDecoration : null;
    final base = box?.color ?? color;
    final neutral = base != null &&
        base.a > 0.01 &&
        box?.gradient == null &&
        ((base.r >= .90 && base.g >= .90 && base.b >= .90) ||
            (base.r < .30 && base.g < .30 && base.b < .30));
    final fill = hasStudio && neutral
        ? (dark ? const Color(0xFF142238) : Colors.white)
            .withValues(alpha: insideModal ? 1.0 : glassOpacity)
        : base;
    final effective = box != null && neutral && hasStudio
        ? box.copyWith(color: fill)
        : decoration;
    Widget body = Container(
        alignment: alignment,
        padding: padding,
        decoration: effective,
        color: effective == null ? fill : null,
        foregroundDecoration: foregroundDecoration,
        width: width,
        height: height,
        constraints: constraints,
        clipBehavior: clipBehavior,
        child: child);
    final blur = insideModal ? 0.0 : glassBlur.clamp(0.0, 10.0);
    // Performance-first glass: skip expensive per-card GPU BackdropFilter during
    // scrolling unless the user explicitly enabled cardBackdropBlur with translucent fill.
    final wantsRealBlur = !insideModal &&
        hasStudio &&
        ((cardBackdropBlur && glassOpacity < 1.0) ||
            (glassOpacity > 0.0 && glassOpacity < 0.75));
    if (neutral && blur > 0.1 && wantsRealBlur) {
      final radius = box?.borderRadius?.resolve(Directionality.of(context)) ??
          BorderRadius.zero;
      final filtered = BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur), child: body);
      body = box?.shape == BoxShape.circle
          ? ClipOval(child: filtered)
          : ClipRRect(borderRadius: radius, child: filtered);
    }
    return Container(
        margin: margin,
        transform: transform,
        transformAlignment: transformAlignment,
        child: body);
  }
}
