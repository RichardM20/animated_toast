import 'dart:async';

import 'package:animated_toast/src/controllers/toast_animation_controller.dart';
import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_duration.dart';
import 'package:animated_toast/src/models/toast_sizes.dart';
import 'package:animated_toast/src/models/toast_start_of.dart';
import 'package:animated_toast/src/models/toast_text_data.dart';
import 'package:animated_toast/src/toast_entry.dart';
import 'package:animated_toast/src/utils/toast_layout.dart';
import 'package:animated_toast/src/widgets/toast_body.dart';
import 'package:flutter/widgets.dart';

/// Runs the life of one toast: it enters, expands, waits and leaves.
///
/// What the toast looks like is up to [ToastBody].
class ToastWidget extends StatefulWidget {
  const ToastWidget({
    super.key,
    required this.entry,
    required this.messageData,
    required this.textStyle,
    required this.position,
    required this.duration,
    required this.startOf,
    required this.expandAnimation,
    this.size,
    this.style,
  });

  final ToastEntry entry;
  final MessageData messageData;
  final TextStyle textStyle;
  final AnimatedToastSize? size;
  final AnimatedToastStyle? style;
  final AnimatedToastDuration duration;
  final AnimatedToastStartOf startOf;
  final AnimatedToastPosition position;
  final bool expandAnimation;

  @override
  State<ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<ToastWidget>
    with SingleTickerProviderStateMixin {
  late final ToastAnimationController _animationController;

  late bool _isExpanded = !widget.expandAnimation;
  bool _isClosing = false;
  Timer? _displayTimer;

  @override
  void initState() {
    super.initState();
    _animationController = ToastAnimationController(
      vsync: this,
      duration: widget.duration.begin,
    );
    widget.entry.animateOut = _close;
    _animationController.enter(
      onEntered: _startDisplayTimer,
      onExpand: _expand,
    );
  }

  void _expand() => setState(() => _isExpanded = true);

  void _startDisplayTimer() {
    final displayDuration = widget.duration.displayDuration;
    if (displayDuration != null) {
      _displayTimer = Timer(displayDuration, _close);
    }
  }

  void _close() {
    if (_isClosing) return;
    _isClosing = true;
    _displayTimer?.cancel();
    _animationController.exit(onExited: widget.entry.remove);
  }

  @override
  void dispose() {
    _displayTimer?.cancel();
    _animationController.dispose();
    widget.entry.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAtTop = widget.position.top;
    final layout = ToastLayout.resolve(
      context: context,
      hasSubtitle: widget.messageData.subtitle != null,
      isExpanded: _isExpanded,
      size: widget.size,
      style: widget.style,
    );

    return SafeArea(
      // Keeps a toast at the bottom above the keyboard.
      minimum: EdgeInsets.only(
        bottom: isAtTop ? 0 : MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Align(
        alignment: isAtTop ? Alignment.topCenter : Alignment.bottomCenter,
        child: SlideTransition(
          position: _animationController.slide(
            startOf: widget.startOf,
            width: layout.width,
            screenWidth: MediaQuery.sizeOf(context).width,
          ),
          child: Semantics(
            container: true,
            liveRegion: true,
            child: DefaultTextStyle(
              style: widget.textStyle,
              child: GestureDetector(
                onTap: _close,
                child: ToastBody(
                  margin: widget.position.spacing,
                  messageData: widget.messageData,
                  isExpanded: _isExpanded,
                  layout: layout,
                  style: widget.style,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
