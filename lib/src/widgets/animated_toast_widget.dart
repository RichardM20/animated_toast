import 'dart:async';

import 'package:animated_toast/src/animated_toast_service.dart';
import 'package:animated_toast/src/controllers/animated_toast_controller.dart';
import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_duration.dart';
import 'package:animated_toast/src/models/toast_sizes.dart';
import 'package:animated_toast/src/models/toast_text_data.dart';
import 'package:animated_toast/src/toast_entry.dart';
import 'package:animated_toast/src/utils/box_decoration_utill.dart';
import 'package:animated_toast/src/widgets/animated_toast_build.dart';
import 'package:flutter/widgets.dart';

class ToastWidget extends StatefulWidget {
  const ToastWidget({
    super.key,
    required this.entry,
    required this.messageData,
    required this.textStyle,
    required this.position,
    required this.duration,
    required this.animationAlignment,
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
  final AnimatedToastStartOf animationAlignment;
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
      onEntryComplete: () => setState(() => _isExpanded = true),
      duration: widget.duration.begin,
      animationAlignment: widget.animationAlignment,
    );
    widget.entry.animateOut = _closeToast;
    _animationController.startEntryAnimation(_setupAutoDismiss);
  }

  void _setupAutoDismiss() {
    final displayDuration = widget.duration.displayDuration;
    if (displayDuration != null && mounted && !_isClosing) {
      _displayTimer = Timer(displayDuration, _closeToast);
    }
  }

  void _closeToast() {
    if (_isClosing) return;
    _isClosing = true;
    _displayTimer?.cancel();
    _animationController.startExitAnimation(widget.entry.remove);
  }

  @override
  void dispose() {
    _displayTimer?.cancel();
    _animationController.dispose();
    widget.entry.detach();
    super.dispose();
  }

  /// The text style of the app, darkened if it would be unreadable on the
  /// default white background, as happens with dark themes.
  TextStyle get _textStyle {
    final color = widget.textStyle.color;
    if (color != null &&
        color.computeLuminance() > 0.5 &&
        ToastBoxDecorationBuilder.usesDefaultBackground(
          widget.style?.boxDecoration,
        )) {
      return widget.textStyle.copyWith(color: const Color(0xDD000000));
    }
    return widget.textStyle;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment:
            widget.position.top ? Alignment.topCenter : Alignment.bottomCenter,
        child: SlideTransition(
          position: _animationController.toastAnimation,
          child: Semantics(
            container: true,
            liveRegion: true,
            child: DefaultTextStyle(
              style: _textStyle,
              child: GestureDetector(
                onTap: _closeToast,
                child: AnimatedToastBodyBuild(
                  margin: widget.position.spacing,
                  messageData: widget.messageData,
                  isExpanded: _isExpanded,
                  size: widget.size,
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
