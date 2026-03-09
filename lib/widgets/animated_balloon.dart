import 'package:flutter/material.dart';

// ── Config ────────────────────────────────────────────────────────────────────
/// All per-balloon variation lives here. BalloonScene creates one config
/// per balloon; the widget itself is generic.
class BalloonConfig {
  /// 0.0–1.0: horizontal position as fraction of screen width
  final double xFraction;
  /// Size multiplier relative to the base balloon size
  final double sizeFactor;
  /// Seconds before this balloon starts rising (stagger)
  final int delaySeconds;
  /// Seconds to float from bottom to top
  final int floatSeconds;
  /// Seconds to grow from tiny to full size
  final int growSeconds;
  /// Max rotation angle in radians (drift left↔right)
  final double driftAngle;
  /// Colour tint blended over the balloon image (use Colors.transparent for none)
  final Color tint;
  /// Pulse speed in milliseconds
  final int pulseMs;

  const BalloonConfig({
    required this.xFraction,
    this.sizeFactor   = 1.0,
    this.delaySeconds = 0,
    this.floatSeconds = 9,
    this.growSeconds  = 4,
    this.driftAngle   = 0.07,
    this.tint         = Colors.transparent,
    this.pulseMs      = 1400,
  });
}

// ── Widget ────────────────────────────────────────────────────────────────────
class AnimatedBalloonWidget extends StatefulWidget {
  final BalloonConfig config;

  const AnimatedBalloonWidget({Key? key, required this.config}) : super(key: key);

  @override
  State<AnimatedBalloonWidget> createState() => _AnimatedBalloonWidgetState();
}

class _AnimatedBalloonWidgetState extends State<AnimatedBalloonWidget>
    with TickerProviderStateMixin {

  // Controllers
  late final AnimationController _floatCtrl;
  late final AnimationController _growCtrl;
  late final AnimationController _pulseCtrl;
  late final AnimationController _rotateCtrl;
  late final AnimationController _burstCtrl;

  // Animations resolved in build() (need MediaQuery)
  late Animation<double> _floatAnim;
  late Animation<double> _growAnim;
  late Animation<double> _rotateAnim;

  // Animations resolved in initState()
  late final Animation<double> _pulseAnim;
  late final Animation<double> _burstScaleAnim;
  late final Animation<double> _burstFadeAnim;

  // Interaction
  double _dragX      = 0;
  double _dragY      = 0;
  double _pinchScale = 1.0;
  double _baseScale  = 1.0;

  // State
  bool _hasBurst = false;
  bool _started  = false;

  // Cached layout (set in build)
  double _baseW    = 0;
  double _baseH    = 0;
  double _startTop = 0;
  double _leftPos  = 0;

  @override
  void initState() {
    super.initState();

    _floatCtrl  = AnimationController(vsync: this,
        duration: Duration(seconds: widget.config.floatSeconds));
    _growCtrl   = AnimationController(vsync: this,
        duration: Duration(seconds: widget.config.growSeconds));
    _pulseCtrl  = AnimationController(vsync: this,
        duration: Duration(milliseconds: widget.config.pulseMs))
      ..repeat(reverse: true);
    _rotateCtrl = AnimationController(vsync: this,
        duration: Duration(seconds: widget.config.floatSeconds));
    _burstCtrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 480));

    _pulseAnim = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _burstScaleAnim = Tween<double>(begin: 1.0, end: 2.4).animate(
      CurvedAnimation(parent: _burstCtrl, curve: Curves.easeOut),
    );
    _burstFadeAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _burstCtrl, curve: Curves.easeIn),
    );

    // Stagger start
    Future.delayed(Duration(seconds: widget.config.delaySeconds), () {
      if (!mounted) return;
      setState(() => _started = true);
      _startSequence();
    });
  }

  void _startSequence() {
    _burstCtrl.reset();
    setState(() => _hasBurst = false);
    _growCtrl.forward(from: 0);
    _floatCtrl.forward(from: 0);
    _rotateCtrl.forward(from: 0);
    _floatCtrl.addStatusListener(_onFloatDone);
  }

  void _onFloatDone(AnimationStatus s) {
    if (s != AnimationStatus.completed) return;
    _floatCtrl.removeStatusListener(_onFloatDone);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() => _hasBurst = true);
      _burstCtrl.forward(from: 0).whenComplete(() {
        if (!mounted) return;
        Future.delayed(const Duration(seconds: 2), () {
          if (!mounted) return;
          setState(() { _dragX = 0; _dragY = 0; });
          _growCtrl.reset();
          _rotateCtrl.reset();
          _floatCtrl.reset();
          _startSequence();
        });
      });
    });
  }

  @override
  void dispose() {
    _floatCtrl.removeStatusListener(_onFloatDone);
    _floatCtrl.dispose();
    _growCtrl.dispose();
    _pulseCtrl.dispose();
    _rotateCtrl.dispose();
    _burstCtrl.dispose();
    super.dispose();
  }

  void _onTap() {
    if (_hasBurst) return;
    _floatCtrl.removeStatusListener(_onFloatDone);
    if (_floatCtrl.isCompleted) {
      _floatCtrl.reverse();
      _growCtrl.reverse();
      _rotateCtrl.reverse();
    } else if (_floatCtrl.isDismissed) {
      _startSequence();
    } else if (_floatCtrl.status == AnimationStatus.reverse) {
      _floatCtrl.addStatusListener(_onFloatDone);
      _floatCtrl.forward();
      _growCtrl.forward();
      _rotateCtrl.forward();
    } else {
      _floatCtrl.reverse();
      _growCtrl.reverse();
      _rotateCtrl.reverse();
    }
  }

  void _onDoubleTap() {
    if (_hasBurst) return;
    _floatCtrl.removeStatusListener(_onFloatDone);
    _floatCtrl.stop();
    setState(() => _hasBurst = true);
    _burstCtrl.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() { _dragX = 0; _dragY = 0; });
        _growCtrl.reset();
        _rotateCtrl.reset();
        _floatCtrl.reset();
        _startSequence();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) return const SizedBox.shrink();

    final double screenH = MediaQuery.of(context).size.height;
    final double screenW = MediaQuery.of(context).size.width;

    // Apply per-balloon size factor
    _baseH    = screenH * 0.38 * widget.config.sizeFactor;
    _baseW    = screenH * 0.26 * widget.config.sizeFactor;
    _startTop = screenH - _baseH - 20;
    _leftPos  = screenW * widget.config.xFraction - _baseW / 2;

    _floatAnim = Tween<double>(begin: _startTop, end: 0.0).animate(
      CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOutCubic),
    );
    _growAnim = Tween<double>(begin: 0.05, end: 1.0).animate(
      CurvedAnimation(parent: _growCtrl, curve: Curves.elasticOut),
    );
    _rotateAnim = Tween<double>(
      begin: -widget.config.driftAngle,
      end:    widget.config.driftAngle,
    ).animate(
      CurvedAnimation(parent: _rotateCtrl, curve: Curves.easeInOut),
    );

    return AnimatedBuilder(
      animation: Listenable.merge([
        _floatCtrl, _growCtrl, _pulseCtrl, _rotateCtrl, _burstCtrl,
      ]),
      builder: (context, _) {
        final double scale = _growAnim.value * _pulseAnim.value * _pinchScale;
        final double w = (_baseW * scale).clamp(4.0, double.infinity);
        final double h = (_baseH * scale).clamp(4.0, double.infinity);

        Widget balloon = _BalloonImage(
          width: w,
          height: h,
          tint: widget.config.tint,
        );

        if (_hasBurst) {
          balloon = Opacity(
            opacity: _burstFadeAnim.value.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: _burstScaleAnim.value,
              child: balloon,
            ),
          );
        }

        return Positioned(
          left: _leftPos + _dragX,
          top:  _floatAnim.value + _dragY,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: (_) => _baseScale = _pinchScale,
            onScaleUpdate: (d) {
              if (_hasBurst) return;
              setState(() {
                _dragX += d.focalPointDelta.dx;
                _dragY += d.focalPointDelta.dy;
                if (d.pointerCount >= 2) {
                  _pinchScale = (_baseScale * d.scale).clamp(0.4, 2.5);
                }
              });
            },
            child: GestureDetector(
              onTap: _onTap,
              onDoubleTap: _onDoubleTap,
              child: Transform.rotate(
                angle: _rotateAnim.value,
                child: balloon,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Balloon image + shadow + texture ─────────────────────────────────────────
class _BalloonImage extends StatelessWidget {
  final double width;
  final double height;
  final Color  tint;

  const _BalloonImage({
    required this.width,
    required this.height,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    // Real balloon: image + optional tint + specular highlight
    final Widget balloonImage = tint == Colors.transparent
        ? Image.asset('assets/images/balloon.png',
            width: width, height: height, fit: BoxFit.contain)
        : ColorFiltered(
            colorFilter: ColorFilter.mode(tint, BlendMode.srcATop),
            child: Image.asset('assets/images/balloon.png',
                width: width, height: height, fit: BoxFit.contain),
          );

    final Widget balloonBody = Stack(children: [
      balloonImage,
      Positioned.fill(child: CustomPaint(painter: _HighlightPainter())),
    ]);

    // Shadow = same PNG silhouette, forced to pure black via BlendMode.srcIn,
    // offset right+down so it peeks from BEHIND the balloon (not below).
    // BlendMode.srcIn fills only the non-transparent balloon pixels with black
    // so no circle appears outside the balloon shape.
    final Widget shadow = Opacity(
      opacity: 0.20,
      child: ColorFiltered(
        colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
        child: Image.asset('assets/images/balloon.png',
            width: width, height: height, fit: BoxFit.contain),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Shadow rendered first (behind), shifted right+down
        Positioned(
          left: width * 0.07,
          top:  height * 0.06,
          child: shadow,
        ),
        // Real balloon on top
        balloonBody,
      ],
    );
  }
}

// ── Texture painters ──────────────────────────────────────────────────────────

class _HighlightPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double bW = size.width;
    final double bH = size.height * 0.76;
    final Offset c  = Offset(bW * 0.32, bH * 0.26);
    final double r  = bW * 0.46;
    canvas.drawCircle(
      c, r,
      Paint()
        ..shader = RadialGradient(colors: [
          Colors.white.withOpacity(0.52),
          Colors.white.withOpacity(0.18),
          Colors.white.withOpacity(0.00),
        ], stops: const [0.0, 0.45, 1.0])
            .createShader(Rect.fromCircle(center: c, radius: r))
        ..blendMode = BlendMode.screen,
    );
  }
  @override bool shouldRepaint(_) => false;
}