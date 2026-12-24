import 'package:flutter/material.dart';

class SwipeBackLayer extends StatefulWidget {
  const SwipeBackLayer({required this.child, super.key});

  final Widget child;

  static int _activeDrags = 0;

  static void dragStarted() {
    _activeDrags++;
  }

  static void dragEnded() {
    if (_activeDrags > 0) _activeDrags--;
  }

  @override
  State<SwipeBackLayer> createState() => _SwipeBackLayerState();
}

class _SwipeBackLayerState extends State<SwipeBackLayer> {
  final Map<int, Offset> _edgePointerStarts = {};

  void _onPointerDown(PointerDownEvent event) {
    final size = MediaQuery.sizeOf(context);
    if (event.position.dx <= 28 && event.position.dy < size.height - 160) {
      _edgePointerStarts[event.pointer] = event.position;
    }
  }

  void _onPointerUp(PointerEvent event) {
    final start = _edgePointerStarts.remove(event.pointer);
    if (start == null || SwipeBackLayer._activeDrags > 0) return;

    final delta = event.position - start;
    if (delta.dx >= 90 && delta.dy.abs() <= 65) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointerDown,
      onPointerUp: _onPointerUp,
      onPointerCancel: (event) => _edgePointerStarts.remove(event.pointer),
      child: widget.child,
    );
  }
}
