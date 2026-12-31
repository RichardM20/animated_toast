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
    required this.titleMaxLines,
    required this.subtitleMaxLines,
  });

  /// Combines the choices of the caller with the defaults for the screen.
  ///
  /// The [context] must have the text style of the toast. The toast never gets
  /// larger than the [available] space.
  factory ToastLayout.resolve({
    required BuildContext context,
    required ToastContent content,
    required AnimatedToastStyle style,
    required bool isExpanded,
    required Size available,
    AnimatedToastSize? size,
  }) {
    final message = content.message;
    final padding = style.padding ?? const EdgeInsets.all(8);
    final insets = padding.add(style.boxDecoration?.padding ?? EdgeInsets.zero);
    final width = _expandedWidth(context, available, size, style);
    final innerWidth = math.max(0.0, width - insets.horizontal);

    final hasLeading = !(style.leadingData?.withoutIcon ?? false);
    final textStart = style.leftSpacing ?? (hasLeading ? _leadingExtent : 0);
    final label = content.action?.label;
    final textEnd =
        label == null
            ? _textMargin
            : math.min(
              _measure(context, label, actionStyle(style), maxLines: 1).width +
                  2 * actionPadding,
              innerWidth * _maxActionShare,
            );

    // The toast and its line limits grow with the text size chosen in the system
    // settings, so that large text shows as much of the message.
    final textScale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(14) / 14,
    );
    final collapsedSize =
        (message.subtitle != null ? _sizeWithSubtitle : _sizeWithoutSubtitle) *
        textScale;

    var titleMaxLines = style.titleMaxLines ?? textScale.round();
    var subtitleMaxLines = style.subtitleMaxLines ?? (2 * textScale).round();
    double measureHeight() {
      final textWidth = math.max(0.0, innerWidth - textStart - textEnd);
      final subtitle = message.subtitle;
      return insets.vertical +
          textSpacing +
          _measure(
            context,
            message.title,
            titleStyle(content, style),
            maxLines: titleMaxLines,
            maxWidth: textWidth,
          ).height +
          (subtitle == null
              ? 0
              : _measure(
                context,
                subtitle,
                subtitleStyle(content, style),
                maxLines: subtitleMaxLines,
                maxWidth: textWidth,
              ).height);
    }

    // Gives up lines, so that the text ends with an ellipsis instead of being
    // cut by the toast or by the screen.
    final maxHeight = math.min(
      size?.height ?? double.infinity,
      available.height,
    );
    var textHeight = measureHeight();
    while (textHeight > maxHeight &&
        (titleMaxLines > 1 || subtitleMaxLines > 1)) {
      subtitleMaxLines > 1 ? subtitleMaxLines-- : titleMaxLines--;
      textHeight = measureHeight();
    }

    return ToastLayout._(
      width: isExpanded ? width : size?.minWidth ?? collapsedSize,
      height:
          size?.height ??
          math.min(
            isExpanded ? math.max(collapsedSize, textHeight) : collapsedSize,
            available.height,
          ),
      padding: padding,
      textStart: textStart,
      textEnd: textEnd,
      titleMaxLines: titleMaxLines,
      subtitleMaxLines: subtitleMaxLines,
    );
  }

  static const double _sizeWithSubtitle = 84;
  static const double _sizeWithoutSubtitle = 44;
  static const double _expandedWidthFactor = 0.8;
  static const double _defaultMaxWidth = 560;
  static const double _leadingExtent = 34;
  static const double _textMargin = 8;

  /// The most of the toast that the action takes, so that the text has room.
  static const double _maxActionShare = 0.4;

  /// The space between the title and the subtitle.
  static const double textSpacing = 2;

  /// The space on each side of the label of the action button.
  static const double actionPadding = 12;

  final double width;
  final double height;
  final EdgeInsets padding;

  /// The space before the text, which leaves room for the leading.
  final double textStart;

  /// The space after the text, which leaves room for the action.
  final double textEnd;

  /// The most lines that the title takes.
  final int titleMaxLines;

  /// The most lines that the subtitle takes.
  final int subtitleMaxLines;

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

  static double _expandedWidth(
    BuildContext context,
    Size available,
    AnimatedToastSize? size,
    AnimatedToastStyle style,
  ) {
    final screen = MediaQuery.sizeOf(context).width;
    final wanted =
        size == null
            ? math.min(
              screen * _expandedWidthFactor,
              style.maxWidth ?? _defaultMaxWidth,
            )
            : math.min(size.maxWidth, style.maxWidth ?? double.infinity);
    return math.min(wanted, available.width);
  }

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
