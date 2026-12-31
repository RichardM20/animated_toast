import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_type.dart';
import 'package:animated_toast/src/utils/toast_type_look.dart';
import 'package:flutter/widgets.dart';

/// Combines the decoration chosen by the caller with the default one.
abstract final class ToastDecoration {
  static const double _expandedRadius = 38;
  static const double _collapsedRadius = 100;
  static const Color _expandedColor = Color(0xFFFFFFFF);
  static const Color _collapsedColor = Color(0xFF448AFF);
  static const List<BoxShadow> _shadow = [
    BoxShadow(color: Color(0x42000000), blurRadius: 16, offset: Offset(0, 8)),
  ];

  /// Whether an expanded toast shows the default white background.
  static bool usesDefaultBackground(AnimatedToastBoxDecoration? style) {
    return style?.color == null &&
        style?.finalBackgroundColor == null &&
        style?.gradient == null &&
        style?.image == null;
  }

  /// Returns the decoration of a toast in one of its two states.
  static BoxDecoration resolve({
    required bool isExpanded,
    AnimatedToastType? type,
    AnimatedToastBoxDecoration? style,
  }) {
    final stateColor =
        isExpanded
            ? style?.finalBackgroundColor ?? _expandedColor
            : style?.initialBackgroundColor ??
                ToastTypeLook.of(type)?.color ??
                _collapsedColor;

    return BoxDecoration(
      color: style?.color ?? stateColor,
      borderRadius:
          style?.borderRadius ??
          BorderRadius.circular(
            isExpanded ? _expandedRadius : _collapsedRadius,
          ),
      boxShadow: style?.boxShadow ?? _shadow,
      backgroundBlendMode: style?.backgroundBlendMode,
      border: style?.border,
      gradient: style?.gradient,
      image: style?.image,
    );
  }
}
