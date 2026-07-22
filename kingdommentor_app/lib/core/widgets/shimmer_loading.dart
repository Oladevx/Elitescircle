import 'package:flutter/material.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';

/// A shimmer loading placeholder that pulses between two shades.
/// Use [ShimmerBox] for any rectangular region.
/// Use [ShimmerCard] for a full card-sized skeleton.
class ShimmerBox extends StatefulWidget {
  final double width, height, borderRadius;
  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    this.height = 20,
    this.borderRadius = 8,
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              colors: [
                Color.lerp(AppTheme.shimmerBase, AppTheme.shimmerHighlight, _animation.value)!,
                Color.lerp(AppTheme.shimmerHighlight, AppTheme.shimmerBase, _animation.value)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        );
      },
    );
  }
}

/// A skeleton card that mimics the program card layout during loading.
class ShimmerProgramCard extends StatelessWidget {
  const ShimmerProgramCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.glassBorder),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const ShimmerBox(width: 80, height: 24, borderRadius: 8),
            const Spacer(),
            const ShimmerBox(width: 50, height: 16, borderRadius: 6),
          ]),
          const SizedBox(height: 16),
          const ShimmerBox(height: 24, borderRadius: 6),
          const SizedBox(height: 8),
          const ShimmerBox(width: 140, height: 18, borderRadius: 6),
          const SizedBox(height: 12),
          const ShimmerBox(height: 14, borderRadius: 4),
          const SizedBox(height: 6),
          const ShimmerBox(height: 14, borderRadius: 4),
          const SizedBox(height: 6),
          const ShimmerBox(width: 200, height: 14, borderRadius: 4),
          const Spacer(),
          Divider(color: AppTheme.glassBorder.withOpacity(0.5), height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const ShimmerBox(width: 60, height: 24, borderRadius: 6),
            const ShimmerBox(width: 100, height: 36, borderRadius: 10),
          ]),
        ],
      ),
    );
  }
}

/// A rich empty state widget with icon, title, subtitle, and optional CTA.
class RichEmptyState extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final String? ctaLabel;
  final VoidCallback? onCta;
  final Widget? customIcon;

  const RichEmptyState({
    super.key,
    this.icon = Icons.hourglass_empty,
    this.iconColor,
    required this.title,
    required this.subtitle,
    this.ctaLabel,
    this.onCta,
    this.customIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            customIcon ??
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        (iconColor ?? AppTheme.primaryGold).withOpacity(0.18),
                        Colors.transparent,
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: (iconColor ?? AppTheme.primaryGold).withOpacity(0.25),
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 52,
                    color: (iconColor ?? AppTheme.primaryGold).withOpacity(0.9),
                  ),
                ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textLight,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 15, height: 1.6),
            ),
            if (ctaLabel != null && onCta != null) ...[
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: onCta,
                child: Text(ctaLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
