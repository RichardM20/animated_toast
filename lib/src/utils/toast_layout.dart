import 'dart:math' as math;

import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_sizes.dart';
import 'package:flutter/widgets.dart';

/// The dimensions of a toast in one of its two states.
class ToastLayout {
  const ToastLayout._({
    required this.width,
    required this.height,
    required this.padding,
    required this.textInset,
  });

  /// Combines the choices of the caller with the defaults for the screen.
  factory ToastLayout.resolve({
    required BuildContext context,
    required bool hasSubtitle,
    required bool isExpanded,
    AnimatedToastSize? size,
    AnimatedToastStyle? style,
  }) {
    // Grows with the text size chosen in the system settings, so that the text
    // still fits.
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final collapsedSize =
        (hasSubtitle ? _sizeWithSubtitle : _sizeWithoutSubtitle) *
        math.max(1, textScale);
    final expandedWidth =
        MediaQuery.sizeOf(context).width * _expandedWidthFactor;
    final hasLeading = !(style?.leadingData?.withoutIcon ?? false);

    return ToastLayout._(
      width:
          isExpanded
              ? size?.maxWidth ?? expandedWidth
              : size?.minWidth ?? collapsedSize,
      height: size?.height ?? collapsedSize,
      padding: style?.padding ?? const EdgeInsets.all(8),
      textInset: style?.leftSpacing ?? (hasLeading ? _leadingExtent : 0),
    );
  }

  static const double _sizeWithSubtitle = 84;
  static const double _sizeWithoutSubtitle = 44;
  static const double _expandedWidthFactor = 0.8;
  static const double _leadingExtent = 34;

  final double width;
  final double height;
  final EdgeInsets padding;

  /// The space on the left of the text, which leaves room for the leading.
  final double textInset;
}
