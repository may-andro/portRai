import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:portrai/src/widget/circular_reveal_painter.dart';

/// Covers the screen with a circle growing from [origin], then fades out to
/// show whatever [onCovered] opened underneath. Taps are blocked meanwhile.
class SecretRevealWidget extends StatefulWidget {
  const SecretRevealWidget({
    required this.origin,
    required this.color,
    required this.onCovered,
    required this.onFinished,
    super.key,
  });

  final Offset origin;
  final Color color;
  final VoidCallback onCovered;
  final VoidCallback onFinished;

  @override
  State<SecretRevealWidget> createState() => _SecretRevealWidgetState();
}

class _SecretRevealWidgetState extends State<SecretRevealWidget>
    with TickerProviderStateMixin {
  late final AnimationController _revealController = AnimationController(
    duration: 500.milliseconds,
    vsync: this,
  );
  late final AnimationController _fadeController = AnimationController(
    duration: 400.milliseconds,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    _revealController.forward().whenComplete(() {
      widget.onCovered();
      _fadeController.forward().whenComplete(widget.onFinished);
    });
  }

  @override
  void dispose() {
    _revealController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      child: FadeTransition(
        opacity: ReverseAnimation(_fadeController),
        child: AnimatedBuilder(
          animation: _revealController,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: CircularRevealPainter(
              color: widget.color,
              progress: Curves.easeInOut.transform(_revealController.value),
              origin: widget.origin,
            ),
          ),
        ),
      ),
    );
  }
}
