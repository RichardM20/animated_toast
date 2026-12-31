import 'package:animated_toast/src/utils/toast_layout.dart';
import 'package:flutter/widgets.dart';

/// The action button of a toast, which works with touch, mouse and keyboard.
class ToastActionButton extends StatefulWidget {
  const ToastActionButton({
    super.key,
    required this.label,
    required this.style,
    required this.onPressed,
  });

  final String label;
  final TextStyle style;
  final VoidCallback onPressed;

  @override
  State<ToastActionButton> createState() => _ToastActionButtonState();
}

class _ToastActionButtonState extends State<ToastActionButton> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (value) => setState(() => _isFocused = value),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => widget.onPressed(),
        ),
      },
      child: Semantics(
        container: true,
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ToastLayout.actionPadding,
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: widget.style.merge(
                  _isFocused
                      ? const TextStyle(decoration: TextDecoration.underline)
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
