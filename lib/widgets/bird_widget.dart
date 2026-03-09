import 'package:flutter/material.dart';

class BirdWidget extends StatefulWidget {
  final double topFraction;
  final int    speedSeconds;
  final double startFraction;

  const BirdWidget({
    Key? key,
    required this.topFraction,
    required this.speedSeconds,
    required this.startFraction,
  }) : super(key: key);

  @override
  State<BirdWidget> createState() => _BirdWidgetState();
}

class _BirdWidgetState extends State<BirdWidget>
    with TickerProviderStateMixin {
  late final AnimationController _moveCtrl;
  late final AnimationController _flapCtrl;
  late final Animation<double>   _flapAnim;

  @override
  void initState() {
    super.initState();
    _moveCtrl = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.speedSeconds),
    )..repeat();

    _flapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..repeat(reverse: true);

    _flapAnim = Tween<double>(begin: -0.30, end: 0.30).animate(
      CurvedAnimation(parent: _flapCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _moveCtrl.dispose();
    _flapCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;

    return AnimatedBuilder(
      animation: Listenable.merge([_moveCtrl, _flapCtrl]),
      builder: (_, __) {
        final double t = (widget.startFraction + _moveCtrl.value) % 1.0;
        final double x = sw * (1.0 - t) - 50;

        return Positioned(
          left: x,
          top:  sh * widget.topFraction,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final double angle = _flapAnim.value * (i == 1 ? 0.70 : 1.0);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Transform.rotate(
                  angle: angle,
                  child: CustomPaint(
                    size: const Size(16, 7),
                    painter: const _BirdPainter(),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _BirdPainter extends CustomPainter {
  const _BirdPainter();

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawPath(
      Path()
        ..moveTo(0, s.height * 0.5)
        ..quadraticBezierTo(s.width * 0.25, 0, s.width * 0.5, s.height * 0.5)
        ..quadraticBezierTo(s.width * 0.75, 0, s.width, s.height * 0.5),
      Paint()
        ..color = Colors.black54
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}