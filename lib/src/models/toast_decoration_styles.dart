import 'package:flutter/widgets.dart';

/// The decoration of the toast box, with one background color per state.
class AnimatedToastBoxDecoration extends BoxDecoration {
  /// The background color before the toast expands. Defaults to blue.
  final Color? initialBackgroundColor;

  /// The background color once the toast is expanded. Defaults to white.
  final Color? finalBackgroundColor;

  /// Creates the decoration of a toast.
  ///
  /// A [color] applies to both states and overrides [initialBackgroundColor]
  /// and [finalBackgroundColor]. The [shape] is ignored: use [borderRadius] to
  /// change the outline of the toast.
  const AnimatedToastBoxDecoration({
    super.color,
    super.borderRadius,
    super.boxShadow,
    super.border,
    super.gradient,
    super.backgroundBlendMode,
    super.shape,
    super.image,
    this.initialBackgroundColor,
    this.finalBackgroundColor,
  });

  /// Returns a copy of this decoration with the given fields replaced.
  @override
  AnimatedToastBoxDecoration copyWith({
    Color? color,
    BorderRadiusGeometry? borderRadius,
    List<BoxShadow>? boxShadow,
    BoxBorder? border,
    Gradient? gradient,
    BlendMode? backgroundBlendMode,
    BoxShape? shape,
    DecorationImage? image,
    Color? initialBackgroundColor,
    Color? finalBackgroundColor,
  }) {
    return AnimatedToastBoxDecoration(
      color: color ?? this.color,
      borderRadius: borderRadius ?? this.borderRadius,
      boxShadow: boxShadow ?? this.boxShadow,
      border: border ?? this.border,
      gradient: gradient ?? this.gradient,
      backgroundBlendMode: backgroundBlendMode ?? this.backgroundBlendMode,
      shape: shape ?? this.shape,
      image: image ?? this.image,
      initialBackgroundColor:
          initialBackgroundColor ?? this.initialBackgroundColor,
      finalBackgroundColor: finalBackgroundColor ?? this.finalBackgroundColor,
    );
  }

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is AnimatedToastBoxDecoration &&
      other.initialBackgroundColor == initialBackgroundColor &&
      other.finalBackgroundColor == finalBackgroundColor;

  @override
  int get hashCode =>
      Object.hash(super.hashCode, initialBackgroundColor, finalBackgroundColor);
}

/// The appearance and layout of a toast.
class AnimatedToastStyle {
  /// The decoration of the toast box.
  final AnimatedToastBoxDecoration? boxDecoration;

  /// The padding inside the toast. Defaults to 8 on every side.
  final EdgeInsets? padding;

  /// The space on the left of the text, inside the [padding].
  ///
  /// Defaults to 34, or to 0 when the toast has no leading widget.
  final double? leftSpacing;

  /// The leading icon or widget of the toast.
  final AnimatedToastLeadingData? leadingData;

  /// Creates a style. Everything left out keeps its default look.
  const AnimatedToastStyle({
    this.leadingData,
    this.boxDecoration,
    this.padding,
    this.leftSpacing,
  });
}

/// The leading part of a toast.
class AnimatedToastLeadingData {
  /// The widget to show instead of the default check icon.
  final Widget? widget;

  /// Whether to show no leading widget at all.
  final bool? withoutIcon;

  /// Creates the leading part of a toast.
  ///
  /// If [withoutIcon] is true, [widget] is ignored.
  const AnimatedToastLeadingData({this.widget, this.withoutIcon = false});
}
