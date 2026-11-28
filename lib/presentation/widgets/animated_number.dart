import 'package:flutter/material.dart';
import '../../core/localization/app_locale.dart';

class AnimatedMoneyText extends StatelessWidget {
  final double value;
  final TextStyle? style;
  final Duration duration;

  const AnimatedMoneyText({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 650),
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) {
        return Text(
          locale.formatCurrency(animatedValue),
          style: style,
        );
      },
    );
  }
}
