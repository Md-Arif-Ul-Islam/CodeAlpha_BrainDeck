import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// A widget that performs a smooth 3D Y-axis flip animation.
///
/// [front] is displayed normally; [back] is revealed after the flip.
/// [isFlipped] drives the animation state.
class CardFlipAnimation extends StatefulWidget {
  final Widget front;
  final Widget back;
  final bool isFlipped;

  const CardFlipAnimation({
    super.key,
    required this.front,
    required this.back,
    required this.isFlipped,
  });

  @override
  State<CardFlipAnimation> createState() => _CardFlipAnimationState();
}

class _CardFlipAnimationState extends State<CardFlipAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: kFlipDuration,
    );
    _animation = Tween<double>(begin: 0, end: math.pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void didUpdateWidget(CardFlipAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFlipped != oldWidget.isFlipped) {
      if (widget.isFlipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // For values 0 – π/2 show front; for π/2 – π show back (mirrored)
        final showBack = _animation.value > math.pi / 2;
        final angle = showBack ? _animation.value - math.pi : _animation.value;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // perspective
            ..rotateY(angle),
          child: showBack
              ? Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(math.pi),
                  child: widget.back,
                )
              : widget.front,
        );
      },
    );
  }
}
