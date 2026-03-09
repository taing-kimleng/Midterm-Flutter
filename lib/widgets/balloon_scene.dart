import 'package:flutter/material.dart';
import 'animated_balloon.dart';
import 'cloud_widget.dart';
import 'bird_widget.dart';

class BalloonScene extends StatefulWidget {
  const BalloonScene({Key? key}) : super(key: key);

  @override
  State<BalloonScene> createState() => _BalloonSceneState();
}

class _BalloonSceneState extends State<BalloonScene>
    with SingleTickerProviderStateMixin {

  late final AnimationController _skyCtrl;
  late final Animation<Color?>    _skyTop;
  late final Animation<Color?>    _skyBottom;

  // ── Multiple balloons — each config varies position, size, speed,
  //    drift angle, colour tint, pulse speed, and stagger delay ──────────────
  static const List<BalloonConfig> _balloons = [
    // Balloon 1 — original orange, centre, medium speed
    BalloonConfig(
      xFraction:    0.50,
      sizeFactor:   1.00,
      delaySeconds: 0,
      floatSeconds: 9,
      growSeconds:  4,
      driftAngle:   0.07,
      tint:         Colors.transparent,
      pulseMs:      1400,
    ),
    // Balloon 2 — red tint, left side, slower + larger
    BalloonConfig(
      xFraction:    0.22,
      sizeFactor:   0.80,
      delaySeconds: 3,
      floatSeconds: 12,
      growSeconds:  5,
      driftAngle:   0.10,
      tint:         Color(0x55FF1744),   // semi-transparent red
      pulseMs:      1600,
    ),
    // Balloon 3 — blue tint, right side, faster + smaller
    BalloonConfig(
      xFraction:    0.78,
      sizeFactor:   0.70,
      delaySeconds: 6,
      floatSeconds: 7,
      growSeconds:  3,
      driftAngle:   0.05,
      tint:         Color(0x552979FF),   // semi-transparent blue
      pulseMs:      1100,
    ),
    // Balloon 4 — green tint, far left, medium
    BalloonConfig(
      xFraction:    0.12,
      sizeFactor:   0.60,
      delaySeconds: 9,
      floatSeconds: 10,
      growSeconds:  4,
      driftAngle:   0.09,
      tint:         Color(0x5500C853),   // semi-transparent green
      pulseMs:      1800,
    ),
    // Balloon 5 — purple tint, far right, tall + slow
    BalloonConfig(
      xFraction:    0.88,
      sizeFactor:   0.55,
      delaySeconds: 12,
      floatSeconds: 14,
      growSeconds:  6,
      driftAngle:   0.06,
      tint:         Color(0x55AA00FF),   // semi-transparent purple
      pulseMs:      2000,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _skyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    _skyTop = ColorTween(
      begin: const Color(0xFF1565C0),
      end:   const Color(0xFF42A5F5),
    ).animate(_skyCtrl);

    _skyBottom = ColorTween(
      begin: const Color(0xFF64B5F6),
      end:   const Color(0xFFBBDEFB),
    ).animate(_skyCtrl);
  }

  @override
  void dispose() {
    _skyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _skyCtrl,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end:   Alignment.bottomCenter,
            colors: [ _skyTop.value!, _skyBottom.value! ],
          ),
        ),
        child: child,
      ),
      child: Stack(
        children: [
          // Clouds
          const CloudWidget(topFraction: 0.08, speedSeconds: 30, startFraction: 0.0),
          const CloudWidget(topFraction: 0.20, speedSeconds: 44, startFraction: 0.5, scale: 0.7),
          const CloudWidget(topFraction: 0.33, speedSeconds: 36, startFraction: 0.75),
          // Birds
          const BirdWidget(topFraction: 0.07, speedSeconds: 20, startFraction: 0.2),
          const BirdWidget(topFraction: 0.16, speedSeconds: 26, startFraction: 0.65),
          // All balloons
          for (final config in _balloons)
            AnimatedBalloonWidget(key: ValueKey(config.xFraction), config: config),
          // Hint
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Tap  •  Double-tap to pop  •  Drag  •  Pinch',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.88),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    shadows: const [Shadow(blurRadius: 4, color: Colors.black38)],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}