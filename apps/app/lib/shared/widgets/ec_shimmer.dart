import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

/// Skeleton shimmer loading system for ElitesCircle.
/// Use ECShimmerBox, ECShimmerText, ECShimmerAvatar, ECShimmerCard.

class _ShimmerBase extends StatefulWidget {
  const _ShimmerBase({required this.child});
  final Widget child;

  @override
  State<_ShimmerBase> createState() => _ShimmerBaseState();
}

class _ShimmerBaseState extends State<_ShimmerBase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _anim = Tween<double>(begin: -1.5, end: 2.5).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDark ? const Color(0xFF1F1840) : const Color(0xFFEDE9FE);
    final highlightColor =
        isDark ? const Color(0xFF2D2550) : const Color(0xFFF5F3FF);

    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) => ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [baseColor, highlightColor, baseColor],
          stops: [
            (_anim.value - 0.5).clamp(0.0, 1.0),
            _anim.value.clamp(0.0, 1.0),
            (_anim.value + 0.5).clamp(0.0, 1.0),
          ],
        ).createShader(bounds),
        blendMode: BlendMode.srcATop,
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Rectangle placeholder
class ECShimmerBox extends StatelessWidget {
  const ECShimmerBox({
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius,
    super.key,
  });

  final double width;
  final double height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? const Color(0xFF1F1840) : const Color(0xFFEDE9FE);
    return _ShimmerBase(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius:
              BorderRadius.circular(borderRadius ?? AppRadius.sm),
        ),
      ),
    );
  }
}

/// Text line placeholder with varying width
class ECShimmerText extends StatelessWidget {
  const ECShimmerText({this.lines = 2, this.lastLineWidth = 0.7, super.key});

  final int lines;
  final double lastLineWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(lines, (i) {
        final isLast = i == lines - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: i < lines - 1 ? 8 : 0),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: isLast ? lastLineWidth : 1.0,
            child: const ECShimmerBox(height: 14),
          ),
        );
      }),
    );
  }
}

/// Circle avatar placeholder
class ECShimmerAvatar extends StatelessWidget {
  const ECShimmerAvatar({this.radius = 20, super.key});
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ECShimmerBox(
      width: radius * 2,
      height: radius * 2,
      borderRadius: radius,
    );
  }
}

/// Full card placeholder
class ECShimmerCard extends StatelessWidget {
  const ECShimmerCard({this.height = 120, super.key});
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: height,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0E0B18) : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ECShimmerAvatar(radius: 18),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    ECShimmerBox(height: 14, width: 120),
                    SizedBox(height: 6),
                    ECShimmerBox(height: 12, width: 80),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const ECShimmerText(lines: 2),
        ],
      ),
    );
  }
}
