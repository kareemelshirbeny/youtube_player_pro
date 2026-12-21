import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Default loading indicator: a spinning arc, built without Material so the
/// package works in any app.
///
/// Internal to the package.
class PlayerLoadingIndicator extends StatefulWidget {
  /// Creates the indicator.
  const PlayerLoadingIndicator({
    super.key,
    this.color = const Color(0xFFFF0000),
    this.size = 36,
  });

  /// Arc color.
  final Color color;

  /// Diameter.
  final double size;

  @override
  State<PlayerLoadingIndicator> createState() => _PlayerLoadingIndicatorState();
}

class _PlayerLoadingIndicatorState extends State<PlayerLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading video',
      child: RotationTransition(
        turns: _animation,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _ArcPainter(widget.color),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Offset.zero & size,
      0,
      math.pi * 1.5,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => oldDelegate.color != color;
}

/// Default error view.
///
/// Internal to the package.
class PlayerErrorView extends StatelessWidget {
  /// Creates the view for [message].
  const PlayerErrorView({super.key, required this.message});

  /// Message shown to the user.
  final String message;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF000000),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: DefaultTextStyle(
            style: const TextStyle(
              color: Color(0xFFFFFFFF),
              fontSize: 14,
              decoration: TextDecoration.none,
            ),
            textAlign: TextAlign.center,
            child: Text(message),
          ),
        ),
      ),
    );
  }
}

/// Round "close" button drawn without Material icons.
///
/// Internal to the package.
class PlayerCloseButton extends StatelessWidget {
  /// Creates the button.
  const PlayerCloseButton({super.key, required this.onPressed});

  /// Called when tapped.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Exit fullscreen',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: Color(0xB3000000),
            shape: BoxShape.circle,
          ),
          child: const CustomPaint(painter: _CrossPainter()),
        ),
      ),
    );
  }
}

class _CrossPainter extends CustomPainter {
  const _CrossPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final inset = size.width * 0.33;
    canvas
      ..drawLine(
        Offset(inset, inset),
        Offset(size.width - inset, size.height - inset),
        paint,
      )
      ..drawLine(
        Offset(size.width - inset, inset),
        Offset(inset, size.height - inset),
        paint,
      );
  }

  @override
  bool shouldRepaint(_CrossPainter oldDelegate) => false;
}
