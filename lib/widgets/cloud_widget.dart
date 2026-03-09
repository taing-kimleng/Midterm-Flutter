import 'package:flutter/material.dart';

class CloudWidget extends StatefulWidget {
  final double topFraction;
  final int    speedSeconds;
  final double startFraction;
  final double scale;

  const CloudWidget({
    Key? key,
    required this.topFraction,
    required this.speedSeconds,
    required this.startFraction,
    this.scale = 1.0,
  }) : super(key: key);

  @override
  State<CloudWidget> createState() => _CloudWidgetState();
}

class _CloudWidgetState extends State<CloudWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.speedSeconds),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;
    final double cw = 130.0 * widget.scale;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final double t = (widget.startFraction + _ctrl.value) % 1.0;
        final double x = sw + cw - t * (sw + cw * 2);
        return Positioned(
          left: x,
          top:  sh * widget.topFraction,
          child: CustomPaint(
            size: Size(cw, cw * 0.55),
            painter: const _CloudPainter(),
          ),
        );
      },
    );
  }
}

class _CloudPainter extends CustomPainter {
  const _CloudPainter();

  @override
  void paint(Canvas canvas, Size s) {
    // All circles share the same blurred white paint — no hard rect fill
    final Paint p = Paint()
      ..color = Colors.white.withOpacity(0.92)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // Draw overlapping blurred circles only — the blur naturally fills gaps
    // between them without leaving any hard-edged rectangle artifact.
    canvas.drawCircle(Offset(s.width * 0.15, s.height * 0.72), s.height * 0.36, p);
    canvas.drawCircle(Offset(s.width * 0.32, s.height * 0.55), s.height * 0.45, p);
    canvas.drawCircle(Offset(s.width * 0.52, s.height * 0.46), s.height * 0.50, p);
    canvas.drawCircle(Offset(s.width * 0.72, s.height * 0.55), s.height * 0.40, p);
    canvas.drawCircle(Offset(s.width * 0.88, s.height * 0.68), s.height * 0.30, p);
    // Extra fill circle in the middle-bottom to seal the gap between bumps
    canvas.drawCircle(Offset(s.width * 0.50, s.height * 0.80), s.height * 0.34, p);
  }

  @override
  bool shouldRepaint(_) => false;
}