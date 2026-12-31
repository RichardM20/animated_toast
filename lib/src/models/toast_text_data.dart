import 'package:flutter/widgets.dart';

/// The text content of a toast.
class MessageData {
  /// The text style of the [title], merged over the text style of the app.
  final TextStyle? titleStyle;

  /// The text style of the [subtitle], merged over the text style of the app.
  final TextStyle? subtitleStyle;

  /// The main text.
  final String title;

  /// The secondary text, shown below the [title].
  final String? subtitle;

  /// Creates the text content of a toast.
  const MessageData({
    required this.title,
    this.titleStyle,
    this.subtitle,
    this.subtitleStyle,
  });
}
