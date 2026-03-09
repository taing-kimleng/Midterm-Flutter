import 'package:flutter/material.dart';

/// Configuration data for a single balloon's appearance and animation timing.
class BalloonConfig {
  final List<Color> gradientColors;
  final double horizontalFraction; // 0.0–1.0 across screen width
  final int delaySeconds;
  final double driftAngle; // radians — slight tilt while floating
  final int floatDuration;
  final int growDuration;
  final double scale;

  const BalloonConfig({
    required this.gradientColors,
    required this.horizontalFraction,
    required this.delaySeconds,
    required this.driftAngle,
    required this.floatDuration,
    required this.growDuration,
    this.scale = 1.0,
  });
}