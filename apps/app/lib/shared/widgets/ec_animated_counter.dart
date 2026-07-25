import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

/// Animated KPI counter with slot-machine digit animation.
/// Usage:
///   ECAnimatedCounter(value: 2400, prefix: '₦', suffix: '+')
class ECAnimatedCounter extends StatefulWidget {
  const ECAnimatedCounter({
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 900),
    this.style,
    this.curve = Curves.easeOutCubic,
    super.key,
  });

  final num value;
  final String prefix;
  final String suffix;
  final Duration duration;
  final TextStyle? style;
  final Curve curve;

  @override
  State<ECAnimatedCounter> createState() => _ECAnimatedCounterState();
}

class _ECAnimatedCounterState extends State<ECAnimatedCounter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late Animation<double> _animation;
  num _oldValue = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _animation = Tween<double>(begin: 0, end: widget.value.toDouble())
        .animate(CurvedAnimation(parent: _ctrl, curve: widget.curve));
    WidgetsBinding.instance.addPostFrameCallback((_) => _ctrl.forward());
  }

  @override
  void didUpdateWidget(ECAnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _oldValue = oldWidget.value;
      _animation = Tween<double>(
        begin: _oldValue.toDouble(),
        end: widget.value.toDouble(),
      ).animate(CurvedAnimation(parent: _ctrl, curve: widget.curve));
      _ctrl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _formatValue(double v) {
    if (widget.value is double || widget.value is num) {
      // Format large numbers with commas
      if (v >= 1000000) {
        return '${(v / 1000000).toStringAsFixed(1)}M';
      }
      if (v >= 1000) {
        return '${(v / 1000).toStringAsFixed(1)}K';
      }
      return v.toStringAsFixed(0);
    }
    return v.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultStyle = TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontSize: 28,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
      height: 1.1,
    );

    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) {
        return Text(
          '${widget.prefix}${_formatValue(_animation.value)}${widget.suffix}',
          style: widget.style ?? defaultStyle,
        );
      },
    );
  }
}

/// Compact version for small KPI labels
class ECAnimatedCounterSmall extends StatelessWidget {
  const ECAnimatedCounterSmall({
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.color,
    super.key,
  });

  final num value;
  final String prefix;
  final String suffix;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ECAnimatedCounter(
      value: value,
      prefix: prefix,
      suffix: suffix,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: color ??
            (isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
      ),
    );
  }
}
