import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class WidgetFloatingButton extends StatelessWidget {
  /// A reusable FloatingActionButton with sensible defaults
  /// that can be used across the app (e.g., add product, add user).
  ///
  /// - [onPressed]: action to perform when tapped (supports async callbacks)
  /// - [icon]: custom icon widget; defaults to a white plus icon
  /// - [backgroundColor]: FAB background color; defaults to orange
  /// - [tooltip]: optional tooltip text
  /// - [shape]: optional custom shape; defaults to fully rounded
  const WidgetFloatingButton({
    super.key,
    this.onPressed,
    this.icon,
    this.backgroundColor,
    this.tooltip,
    this.shape,
  });

  final Future<void> Function()? onPressed;
  final Widget? icon;
  final Color? backgroundColor;
  final String? tooltip;
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        // Allow async callbacks without forcing callers to manage return type
        onPressed?.call();
      },
      backgroundColor: backgroundColor ?? const Color(0xFFFF7900),
      tooltip: tooltip,
      shape: shape ??
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
      child: icon ??
          const Icon(
            PhosphorIconsRegular.plus,
            color: Colors.white,
            size: 28,
          ),
    );
  }
}
