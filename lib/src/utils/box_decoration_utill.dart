import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:flutter/widgets.dart';

/// A utility class that builds [BoxDecoration] for toast widgets.
///
/// This class handles the logic for creating appropriate decorations
/// based on the toast's state and style preferences.
class ToastBoxDecorationBuilder {
  static const double _defaultExpandedBorderRadius = 38.0;

  static const double _defaultCollapsedBorderRadius = 100.0;

  static const Color _defaultShadowColor = Color(0x42000000);

  /// Default background color for the toast when not expanded
  static const Color _defaultInitialColor = Color(0xFF448AFF);

  /// Default background color for the toast when expanded
  static const Color _defaultFinalColor = Color(0xFFFFFFFF);

  /// Default shadow configuration for the toast
  static final List<BoxShadow> _defaultBoxShadow = [
    const BoxShadow(
      color: _defaultShadowColor,
      spreadRadius: 0,
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  /// Whether an expanded toast with this [style] shows the default white
  /// background.
  static bool usesDefaultBackground(AnimatedToastBoxDecoration? style) {
    return style?.color == null &&
        style?.finalBackgroundColor == null &&
        style?.gradient == null &&
        style?.image == null;
  }

  /// Builds a [BoxDecoration] based on the toast's state and style.
  ///
  /// [isExpanded] determines whether the toast is in its expanded state.
  /// [style] provides custom styling options that override the defaults.
  static BoxDecoration build({
    required bool isExpanded,
    AnimatedToastBoxDecoration? style,
  }) {
    final defaultBorderRadius = BorderRadius.circular(
      isExpanded ? _defaultExpandedBorderRadius : _defaultCollapsedBorderRadius,
    );
    final borderRadius = style?.borderRadius ?? defaultBorderRadius;

    final boxShadow = style?.boxShadow ?? _defaultBoxShadow;

    Color backgroundColor;

    if (style?.color != null) {
      backgroundColor = style!.color!;
    } else {
      final initialColor =
          style?.initialBackgroundColor ?? _defaultInitialColor;
      final finalColor = style?.finalBackgroundColor ?? _defaultFinalColor;

      backgroundColor = isExpanded ? finalColor : initialColor;
    }

    return BoxDecoration(
      color: backgroundColor,
      borderRadius: borderRadius,
      boxShadow: boxShadow,
      backgroundBlendMode: style?.backgroundBlendMode,
      border: style?.border,
      gradient: style?.gradient,
      image: style?.image,
    );
  }
}
