import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';

/// An animated background that gently pulses floating orbs and star particles.
/// Wrap any hero or auth screen's scaffold body with this for a premium feel.
class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;
  final List<Color>? gradientColors;
  const AnimatedGradientBackground({super.key, required this.child, this.gradientColors});

  @override
  State<AnimatedGradientBackground> createState() => _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.gradientColors ??
        [const Color(0xFF0C1E3E), const Color(0xFF060D1A)];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return SizedBox.expand(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Base gradient fills the entire area
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              // Floating orbs
              _FloatingOrb(
                animation: _controller,
                left: 0.1, top: 0.15,
                size: 280, phaseOffset: 0.0,
                color: AppTheme.primaryGold.withOpacity(0.07),
              ),
              _FloatingOrb(
                animation: _controller,
                left: 0.7, top: 0.05,
                size: 340, phaseOffset: 0.33,
                color: AppTheme.accentPurple.withOpacity(0.06),
              ),
              _FloatingOrb(
                animation: _controller,
                left: 0.4, top: 0.6,
                size: 240, phaseOffset: 0.66,
                color: AppTheme.primaryGold.withOpacity(0.05),
              ),
              // Stars layer
              CustomPaint(
                painter: _StarfieldPainter(animation: _controller),
              ),
              // Content on top of background
              Positioned.fill(child: widget.child),
            ],
          ),
        );
      },
    );
  }
}

class _FloatingOrb extends AnimatedWidget {
  final double left, top, size, phaseOffset;
  final Color color;
  const _FloatingOrb({
    required Animation<double> animation,
    required this.left, required this.top,
    required this.size, required this.phaseOffset,
    required this.color,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    final dy = math.sin((t + phaseOffset) * 2 * math.pi) * 30;
    final dx = math.cos((t + phaseOffset) * 2 * math.pi) * 20;

    return Positioned(
      left: MediaQuery.of(context).size.width * left + dx,
      top: MediaQuery.of(context).size.height * top + dy,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  final Animation<double> animation;
  static final List<_Star> _stars = List.generate(60, (_) {
    final rng = math.Random();
    return _Star(
      x: rng.nextDouble(),
      y: rng.nextDouble(),
      radius: rng.nextDouble() * 1.2 + 0.3,
      phase: rng.nextDouble(),
    );
  });

  _StarfieldPainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final paint = Paint()..color = Colors.white;
    for (final star in _stars) {
      final opacity = (math.sin((t + star.phase) * 2 * math.pi) * 0.5 + 0.5) * 0.6;
      paint.color = Colors.white.withOpacity(opacity * 0.5);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarfieldPainter old) => true;
}

class _Star {
  final double x, y, radius, phase;
  const _Star({required this.x, required this.y, required this.radius, required this.phase});
}
