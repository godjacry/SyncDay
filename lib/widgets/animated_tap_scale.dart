import 'package:flutter/material.dart';

class AnimatedTapScale extends StatefulWidget {
  const AnimatedTapScale({
    required this.child,
    this.onTap,
    this.scaleDown = 0.96,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  @override
  State<AnimatedTapScale> createState() => _AnimatedTapScaleState();
}

class _AnimatedTapScaleState extends State<AnimatedTapScale> {
  double _scale = 1;

  void _handleTapDown(TapDownDetails details) {
    setState(() {
      _scale = widget.scaleDown;
    });
  }

  void _resetScale([Object? _]) {
    if (!mounted) {
      return;
    }

    setState(() {
      _scale = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      scale: _scale,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: _handleTapDown,
        onTapCancel: _resetScale,
        onTapUp: (_) => _resetScale(),
        behavior: HitTestBehavior.opaque,
        child: widget.child,
      ),
    );
  }
}
