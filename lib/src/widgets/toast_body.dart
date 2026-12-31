import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_sizes.dart';
import 'package:animated_toast/src/models/toast_text_data.dart';
import 'package:animated_toast/src/utils/toast_decoration.dart';
import 'package:animated_toast/src/utils/toast_layout.dart';
import 'package:animated_toast/src/widgets/toast_leading.dart';
import 'package:animated_toast/src/widgets/toast_message.dart';
import 'package:flutter/widgets.dart';

/// The box of a toast, which animates between its collapsed and expanded state.
class ToastBody extends StatelessWidget {
  const ToastBody({
    super.key,
    required this.messageData,
    required this.isExpanded,
    required this.margin,
    this.size,
    this.style,
  });

  static const Duration _expansionDuration = Duration(milliseconds: 300);
  static const Duration _leadingDuration = Duration(milliseconds: 100);

  final MessageData messageData;
  final bool isExpanded;
  final double margin;
  final AnimatedToastSize? size;
  final AnimatedToastStyle? style;

  @override
  Widget build(BuildContext context) {
    final layout = ToastLayout.resolve(
      context: context,
      hasSubtitle: messageData.subtitle != null,
      isExpanded: isExpanded,
      size: size,
      style: style,
    );

    return AnimatedContainer(
      duration: _expansionDuration,
      height: layout.height,
      width: layout.width,
      padding: layout.padding,
      margin: EdgeInsets.symmetric(vertical: margin),
      decoration: ToastDecoration.resolve(
        isExpanded: isExpanded,
        style: style?.boxDecoration,
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: isExpanded ? Alignment.centerLeft : Alignment.center,
            duration: _leadingDuration,
            curve: Curves.easeInOut,
            child: ToastLeading(data: style?.leadingData),
          ),
          Positioned(
            left: layout.textInset,
            right: 8,
            top: 0,
            bottom: 0,
            child: ClipRect(
              child: AnimatedOpacity(
                opacity: isExpanded ? 1 : 0,
                duration: _expansionDuration,
                child: ToastMessage(data: messageData),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
