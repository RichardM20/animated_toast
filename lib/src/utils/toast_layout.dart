import 'dart:math' as math;

import 'package:animated_toast/src/models/toast_content.dart';
import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_sizes.dart';
import 'package:flutter/widgets.dart';

/// The dimensions of a toast in one of its two states.
class ToastLayout {
  const ToastLayout._({
    required this.width,
    required this.height,
    required this.padding,
    required this.textStart,
    required this.textEnd,
  });

  /// Combines the choices of the caller with the defaults for the screen.
  ///
  /// The [context] must have the text style of the toast.
  factory ToastLayout.resolve({
    required BuildContext context,
    required ToastContent content,
    required AnimatedToastStyle style,
    required bool isExpanded,
    AnimatedToastSize? size,
  }) {
    final message = content.message;
    final padding = style.padding ?? const EdgeInsets.all(8);
    final hasLeading = !(style.leadingData?.withoutIcon ?? false);
    final textStart = style.leftSpacing ?? (hasLeading ? _leadingExtent : 0);
    final label = content.action?.label;
    final textEnd =
        label == null
            ? _textMargin
            : _measure(context, label, actionStyle(style), maxLines: 1).width +
                2 * actionPadding;

    // Grows with the text size chosen in the system settings.
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final collapsedSize =
        (message.subtitle != null ? _sizeWithSubtitle : _sizeWithoutSubtitle) *
        math.max(1, textScale);

    if (!isExpanded) {
      return ToastLayout._(
        width: size?.minWidth ?? collapsedSize,
        height: size?.height ?? collapsedSize,
        padding: padding,
        textStart: textStart,
        textEnd: textEnd,
      );
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final width = math.min(
      size?.maxWidth ?? screenWidth * _expandedWidthFactor,
      style.maxWidth ?? double.infinity,
    );
    final insets = padding.add(style.boxDecoration?.padding ?? EdgeInsets.zero);
    final textWidth = math.max(
      0.0,
      width - insets.horizontal - textStart - textEnd,
    );
    final title = _measure(
      context,
      message.title,
      titleStyle(content, style),
      maxLines: titleMaxLines(style),
      maxWidth: textWidth,
    );
    final subtitle =
        message.subtitle == null
            ? Size.zero
            : _measure(
              context,
              message.subtitle!,
              subtitleStyle(content, style),
              maxLines: subtitleMaxLines(style),
              maxWidth: textWidth,
            );
    final textHeight =
        title.height + textSpacing + subtitle.height + insets.vertical;

    return ToastLayout._(
      width: width,
      height: size?.height ?? math.max(collapsedSize, textHeight),
      padding: padding,
      textStart: textStart,
      textEnd: textEnd,
    );
  }

  static const double _sizeWithSubtitle = 84;
  static const double _sizeWithoutSubtitle = 44;
  static const double _expandedWidthFactor = 0.8;
  static const double _leadingExtent = 34;
  static const double _textMargin = 8;

  /// The space between the title and the subtitle.
  static const double textSpacing = 2;

  /// The space on each side of the label of the action button.
  static const double actionPadding = 12;

  final double width;
  final double height;
  final EdgeInsets padding;

  /// The space on the left of the text, which leaves room for the leading.
  final double textStart;

  /// The space on the right of the text, which leaves room for the action.
  final double textEnd;

  /// The style of the title, which goes over the text style of the toast.
  static TextStyle? titleStyle(
    ToastContent content,
    AnimatedToastStyle style,
  ) =>
      style.titleStyle?.merge(content.message.titleStyle) ??
      content.message.titleStyle;

  /// The style of the subtitle, which goes over the text style of the toast.
  static TextStyle? subtitleStyle(
    ToastContent content,
    AnimatedToastStyle style,
  ) =>
      style.subtitleStyle?.merge(content.message.subtitleStyle) ??
      content.message.subtitleStyle;

  /// The style of the action, which goes over the text style of the toast.
  static TextStyle actionStyle(AnimatedToastStyle style) =>
      const TextStyle(fontWeight: FontWeight.w700).merge(style.actionStyle);

  /// The most lines that the title takes.
  static int titleMaxLines(AnimatedToastStyle style) =>
      style.titleMaxLines ?? 1;

  /// The most lines that the subtitle takes.
  static int subtitleMaxLines(AnimatedToastStyle style) =>
      style.subtitleMaxLines ?? 2;

  /// Returns the size of [text] as a [Text] in this [context] would show it.
  static Size _measure(
    BuildContext context,
    String text,
    TextStyle? style, {
    required int maxLines,
    double maxWidth = double.infinity,
  }) {
    var textStyle = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      textStyle = textStyle.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: maxLines,
      ellipsis: '\u2026',
    )..layout(maxWidth: maxWidth);
    final size = painter.size;
    painter.dispose();
    return size;
  }
}
