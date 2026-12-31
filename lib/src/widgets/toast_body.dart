import 'package:animated_toast/src/models/toast_content.dart';
import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_sizes.dart';
import 'package:animated_toast/src/utils/toast_decoration.dart';
import 'package:animated_toast/src/utils/toast_layout.dart';
import 'package:animated_toast/src/widgets/toast_action_button.dart';
import 'package:animated_toast/src/widgets/toast_leading.dart';
import 'package:animated_toast/src/widgets/toast_message.dart';
import 'package:flutter/widgets.dart';

/// The box of a toast, which animates between its collapsed and expanded state.
class ToastBody extends StatelessWidget {
  const ToastBody({
    super.key,
    required this.content,
    required this.style,
    required this.isExpanded,
    required this.margin,
    required this.available,
    required this.onDismiss,
    this.size,
  });

  static const Duration _expansionDuration = Duration(milliseconds: 300);
  static const Duration _leadingDuration = Duration(milliseconds: 100);

  final ToastContent content;

  /// The style of the toast, already merged with the theme.
  final AnimatedToastStyle style;

  final bool isExpanded;
  final double margin;

  /// The space that the screen has for the toast.
  final Size available;

  final VoidCallback onDismiss;
  final AnimatedToastSize? size;

  @override
  Widget build(BuildContext context) {
    final layout = ToastLayout.resolve(
      context: context,
      content: content,
      style: style,
      isExpanded: isExpanded,
      available: available,
      size: size,
    );
    final duration = style.expansionDuration ?? _expansionDuration;
    final action = content.action;

    return AnimatedContainer(
      duration: duration,
      curve: style.expansionCurve ?? Curves.linear,
      height: layout.height,
      width: layout.width,
      padding: layout.padding,
      margin: EdgeInsets.symmetric(vertical: margin),
      decoration: ToastDecoration.resolve(
        isExpanded: isExpanded,
        type: content.type,
        style: style.boxDecoration,
      ),
      child: Stack(
        // A wide padding must not cut the icon of the collapsed toast.
        clipBehavior: Clip.none,
        children: [
          AnimatedAlign(
            alignment:
                isExpanded
                    ? AlignmentDirectional.centerStart
                    : Alignment.center,
            duration: _leadingDuration,
            curve: Curves.easeInOut,
            child: ToastLeading(data: style.leadingData, type: content.type),
          ),
          PositionedDirectional(
            start: layout.textStart,
            end: layout.textEnd,
            top: 0,
            bottom: 0,
            child: _Revealed(
              isVisible: isExpanded,
              duration: duration,
              // The text has its final height while the box still grows.
              child: ClipRect(
                child: OverflowBox(
                  minHeight: 0,
                  maxHeight: double.infinity,
                  alignment: AlignmentDirectional.centerStart,
                  child: ToastMessage(
                    content: content,
                    style: style,
                    layout: layout,
                  ),
                ),
              ),
            ),
          ),
          if (action != null)
            PositionedDirectional(
              end: 0,
              top: 0,
              bottom: 0,
              width: layout.textEnd,
              child: _Revealed(
                isVisible: isExpanded,
                duration: duration,
                child: ToastActionButton(
                  label: action.label,
                  style: ToastLayout.actionStyle(style),
                  onPressed: () {
                    if (action.dismissOnPressed) onDismiss();
                    action.onPressed();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Fades its child in, and ignores the user until then.
class _Revealed extends StatelessWidget {
  const _Revealed({
    required this.isVisible,
    required this.duration,
    required this.child,
  });

  final bool isVisible;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ExcludeFocus(
      excluding: !isVisible,
      child: IgnorePointer(
        ignoring: !isVisible,
        child: AnimatedOpacity(
          opacity: isVisible ? 1 : 0,
          duration: duration,
          child: child,
        ),
      ),
    );
  }
}
