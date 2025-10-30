import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GradientCard extends StatelessWidget {
  final Widget child;
  final List<Color> gradientColors;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? elevation;
  final bool animate;

  const GradientCard({
    super.key,
    required this.child,
    this.gradientColors = const [Color(0xFF2C003E), Color(0xFF1A1A2E)],
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding = const EdgeInsets.all(20),
    this.elevation = 20,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: elevation!,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );

    return animate
        ? card.animate().scale(begin: const Offset(0.95, 0.95)).fadeIn()
        : card;
  }
}
