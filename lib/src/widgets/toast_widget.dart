import 'dart:math' as math;

import 'package:animated_toast/src/controllers/toast_animation_controller.dart';
import 'package:animated_toast/src/core/toast_countdown.dart';
import 'package:animated_toast/src/core/toast_entry.dart';
import 'package:animated_toast/src/core/toast_stack.dart';
import 'package:animated_toast/src/models/toast_phase.dart';
import 'package:animated_toast/src/models/toast_sizes.dart';
import 'package:animated_toast/src/models/toast_start_of.dart';
import 'package:animated_toast/src/utils/safe_screen.dart';
import 'package:animated_toast/src/widgets/size_reporter.dart';
import 'package:animated_toast/src/widgets/toast_swipe.dart';
import 'package:flutter/widgets.dart';

/// Runs the life of one toast: it enters, expands, waits and leaves.
///
/// What the toast looks like is up to [builder].
class ToastWidget extends StatefulWidget {
  const ToastWidget({
    super.key,
    required this.entry,
    required this.position,
    required this.entryDuration,
    required this.startOf,
    required this.builder,
    this.stack,
  });

  final ToastEntry entry;
  final AnimatedToastPosition position;
  final Duration entryDuration;
  final AnimatedToastStartOf startOf;

  /// Builds the toast for the current phase of the [entry], in the space that
  /// the screen has for it.
  final Widget Function(BuildContext context, Size available) builder;

  /// The stack that places the toast, or null if it ignores other toasts.
  final ToastStack? stack;

  @override
  State<ToastWidget> createState() => _ToastWidgetState();
}

/// Why the countdown of a toast is on hold.
enum _Hold { press, hover, swipe }

class _ToastWidgetState extends State<ToastWidget>
    with SingleTickerProviderStateMixin
    implements ToastView {
  static const Duration _restackDuration = Duration(milliseconds: 250);

  late final ToastAnimationController _animationController;
  late final ToastCountdown _countdown = ToastCountdown(onDone: close);

  bool _hasEntered = false;
  bool _canExpand = false;

  ToastEntry get _entry => widget.entry;
  bool get _isClosing => _entry.phase == AnimatedToastPhase.closing;

  @override
  void initState() {
    super.initState();
    _animationController = ToastAnimationController(
      vsync: this,
      duration: widget.entryDuration,
    );
    _entry.view = this;
    _animationController.enter(
      onEntered: () {
        if (_isClosing) return;
        _hasEntered = true;
        _countdown.start(_entry.displayDuration);
      },
      onExpand: () {
        _canExpand = true;
        if (_entry.expandsByItself && !_isClosing) _expand();
      },
    );
  }

  void _expand() => setState(() => _entry.phase = AnimatedToastPhase.expanded);

  @override
  void refresh({required bool restartCountdown}) {
    if (_isClosing) return;
    _canExpand ? _expand() : setState(() {});
    if (_hasEntered && restartCountdown) {
      _countdown.start(_entry.displayDuration);
    }
  }

  @override
  void close() {
    if (_isClosing) return;
    _startClosing();
    _animationController.exit(onExited: _entry.remove);
  }

  void _startClosing() {
    _countdown.cancel();
    _animationController.cancelExpansion();
    setState(() => _entry.phase = AnimatedToastPhase.closing);
  }

  @override
  void dispose() {
    _countdown.cancel();
    _animationController.dispose();
    _entry.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAtTop = widget.position.top;
    final alignment = isAtTop ? Alignment.topCenter : Alignment.bottomCenter;
    final screen = safeScreenOf(context);
    final available = Size(
      screen.width,
      math.max(0, screen.height - 2 * widget.position.spacing),
    );
    final slide = _animationController.slide(widget.startOf);

    Widget toast = Semantics(
      container: true,
      liveRegion: true,
      child: _buildInteractions(child: widget.builder(context, available)),
    );
    final stack = widget.stack;
    if (stack != null) {
      final margins = 2 * widget.position.spacing;
      toast = SizeReporter(
        onSize: (size) => stack.setHeight(_entry, size.height - margins),
        child: toast,
      );
    }
    toast = switch (widget.startOf) {
      AnimatedToastStartOf.top || AnimatedToastStartOf.bottom => Align(
        alignment: alignment,
        child: SlideTransition(position: slide, child: toast),
      ),
      AnimatedToastStartOf.left ||
      AnimatedToastStartOf.right => SlideTransition(
        position: slide,
        child: Align(alignment: alignment, child: toast),
      ),
    };

    return SafeArea(
      // Keeps a toast at the bottom above the keyboard.
      minimum: EdgeInsets.only(
        bottom: isAtTop ? 0 : MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: _buildPlace(child: toast),
    );
  }

  Widget _buildInteractions({required Widget child}) {
    final behavior = _entry.behavior;
    final pauses = behavior.pauseOnInteraction;

    return ToastSwipe(
      isEnabled: behavior.swipeToDismiss && !_isClosing,
      isAtTop: widget.position.top,
      onStart: () => _countdown.hold(_Hold.swipe),
      onCancel: () => _countdown.release(_Hold.swipe),
      onLeave: _startClosing,
      onGone: _entry.remove,
      child: MouseRegion(
        onEnter: pauses ? (_) => _countdown.hold(_Hold.hover) : null,
        onExit: (_) => _countdown.release(_Hold.hover),
        child: Listener(
          onPointerDown: pauses ? (_) => _countdown.hold(_Hold.press) : null,
          onPointerUp: (_) => _countdown.release(_Hold.press),
          onPointerCancel: (_) => _countdown.release(_Hold.press),
          child: GestureDetector(
            onTap: behavior.tapToDismiss ? close : null,
            // Letting go after a long press is not a tap.
            onLongPress: pauses ? () {} : null,
            child: child,
          ),
        ),
      ),
    );
  }

  /// Moves the toast past the ones that came before it.
  Widget _buildPlace({required Widget child}) {
    final stack = widget.stack;
    if (stack == null) return child;

    return ListenableBuilder(
      listenable: stack,
      builder:
          (context, child) => TweenAnimationBuilder<double>(
            tween: Tween(end: stack.offsetOf(_entry)),
            duration: _restackDuration,
            curve: Curves.easeOut,
            builder:
                // Moves the toast instead of taking room from it, so that it
                // keeps its size even if the screen gets too small for all.
                (context, offset, child) => Transform.translate(
                  offset: Offset(0, widget.position.top ? offset : -offset),
                  child: child,
                ),
            child: child,
          ),
      child: child,
    );
  }
}
