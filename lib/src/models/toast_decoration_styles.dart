import 'package:flutter/widgets.dart';

/// The decoration of the toast box, with one background color per state.
class AnimatedToastBoxDecoration extends BoxDecoration {
  /// The background color before the toast expands. Defaults to the
  /// color of the toast type, or to blue.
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

  /// The space before the text, inside the [padding].
  ///
  /// Defaults to 34, or to 0 when the toast has no leading widget.
  final double? leftSpacing;

  /// The leading icon or widget of the toast.
  final AnimatedToastLeadingData? leadingData;

  /// The text style of the title, under the `titleStyle` of the message.
  final TextStyle? titleStyle;

  /// The text style of the subtitle, under the `subtitleStyle` of the message.
  final TextStyle? subtitleStyle;

  /// The text style of the action button.
  final TextStyle? actionStyle;

  /// The most lines that the title takes. Defaults to 1, or to more if the
  /// user chose a large text size.
  final int? titleMaxLines;

  /// The most lines that the subtitle takes. Defaults to 2, or to more if the
  /// user chose a large text size.
  final int? subtitleMaxLines;

  /// The widest that the toast gets. Defaults to 560.
  ///
  /// On narrow screens, a toast takes 80% of the width.
  final double? maxWidth;

  /// How long the toast takes to expand. Defaults to 300 milliseconds.
  final Duration? expansionDuration;

  /// The curve with which the toast expands. Defaults to [Curves.linear].
  final Curve? expansionCurve;

  /// Creates a style. Everything left out keeps its default look.
  const AnimatedToastStyle({
    this.leadingData,
    this.boxDecoration,
    this.padding,
    this.leftSpacing,
    this.titleStyle,
    this.subtitleStyle,
    this.actionStyle,
    this.titleMaxLines,
    this.subtitleMaxLines,
    this.maxWidth,
    this.expansionDuration,
    this.expansionCurve,
  });

  /// Returns this style with the properties that [other] sets on top.
  AnimatedToastStyle merge(AnimatedToastStyle? other) {
    if (other == null) return this;
    return AnimatedToastStyle(
      leadingData: other.leadingData ?? leadingData,
      boxDecoration: other.boxDecoration ?? boxDecoration,
      padding: other.padding ?? padding,
      leftSpacing: other.leftSpacing ?? leftSpacing,
      titleStyle: other.titleStyle ?? titleStyle,
      subtitleStyle: other.subtitleStyle ?? subtitleStyle,
      actionStyle: other.actionStyle ?? actionStyle,
      titleMaxLines: other.titleMaxLines ?? titleMaxLines,
      subtitleMaxLines: other.subtitleMaxLines ?? subtitleMaxLines,
      maxWidth: other.maxWidth ?? maxWidth,
      expansionDuration: other.expansionDuration ?? expansionDuration,
      expansionCurve: other.expansionCurve ?? expansionCurve,
    );
  }
}

/// The leading part of a toast.
class AnimatedToastLeadingData {
  /// The widget to show instead of the icon of the toast type.
  final Widget? widget;

  /// Whether to show no leading widget at all.
  final bool? withoutIcon;

  /// Creates the leading part of a toast.
  ///
  /// If [withoutIcon] is true, [widget] is ignored.
  const AnimatedToastLeadingData({this.widget, this.withoutIcon = false});
}
