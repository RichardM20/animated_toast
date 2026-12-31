import 'package:flutter/widgets.dart';

/// Lets the user swipe a toast away, to either side or towards its edge.
class ToastSwipe extends StatefulWidget {
  const ToastSwipe({
    super.key,
    required this.isEnabled,
    required this.isAtTop,
    required this.onStart,
    required this.onCancel,
    required this.onLeave,
    required this.onGone,
    required this.child,
  });

  final bool isEnabled;
  final bool isAtTop;

  /// Called when the user starts to drag.
  final VoidCallback onStart;

  /// Called when the user lets go too early and the toast returns.
  final VoidCallback onCancel;

  /// Called when the user lets go and the toast starts to leave.
  final VoidCallback onLeave;

  /// Called when the toast is out of the screen.
  final VoidCallback onGone;

  final Widget child;

  @override
  State<ToastSwipe> createState() => _ToastSwipeState();
}

class _ToastSwipeState extends State<ToastSwipe>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 200);
  static const double _minFlingVelocity = 700;
  static const double _minDistance = 80;
  static const double _minDistanceToEdge = 24;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );
  final Tween<Offset> _offset = Tween(begin: Offset.zero, end: Offset.zero);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start(DragStartDetails details) {
    // Takes the toast from where it is, even if it was on its way back.
    _moveTo(_offset.evaluate(_controller));
    widget.onStart();
  }

  void _dragSideways(DragUpdateDetails details) {
    _moveTo(_offset.end! + Offset(details.delta.dx, 0));
  }

  void _dragToEdge(DragUpdateDetails details) {
    final dy = _offset.end!.dy + details.delta.dy;
    final towardsEdge = widget.isAtTop ? dy < 0 : dy > 0;
    _moveTo(Offset(0, towardsEdge ? dy : 0));
  }

  void _moveTo(Offset offset) {
    _controller.stop();
    setState(() => _offset.begin = _offset.end = offset);
  }

  void _endSideways(DragEndDetails details) {
    final dx = _offset.end!.dx;
    final velocity = details.velocity.pixelsPerSecond.dx;
    final flung = velocity.abs() > _minFlingVelocity && velocity * dx > 0;
    if (!flung && dx.abs() < _minDistance) return _return();
    _leave(Offset(dx.sign * MediaQuery.sizeOf(context).width, 0));
  }

  void _endToEdge(DragEndDetails details) {
    final dy = _offset.end!.dy;
    if (dy.abs() < _minDistanceToEdge) return _return();
    _leave(Offset(0, dy.sign * MediaQuery.sizeOf(context).height));
  }

  void _return() {
    _animateTo(Offset.zero);
    widget.onCancel();
  }

  void _leave(Offset target) {
    widget.onLeave();
    _animateTo(target).whenComplete(widget.onGone);
  }

  TickerFuture _animateTo(Offset target) {
    _offset
      ..begin = _offset.end
      ..end = target;
    return _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.isEnabled;
    return AnimatedBuilder(
      animation: _controller,
      builder:
          (context, child) => Transform.translate(
            offset: _offset.evaluate(_controller),
            child: child,
          ),
      child: GestureDetector(
        // Screen readers close the toast with a tap instead.
        excludeFromSemantics: true,
        onHorizontalDragStart: isEnabled ? _start : null,
        onHorizontalDragUpdate: isEnabled ? _dragSideways : null,
        onHorizontalDragEnd: isEnabled ? _endSideways : null,
        onVerticalDragStart: isEnabled ? _start : null,
        onVerticalDragUpdate: isEnabled ? _dragToEdge : null,
        onVerticalDragEnd: isEnabled ? _endToEdge : null,
        child: widget.child,
      ),
    );
  }
}
