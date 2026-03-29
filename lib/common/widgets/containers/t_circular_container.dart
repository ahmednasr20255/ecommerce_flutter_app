import 'package:flutter/material.dart';

class TCircularContainer extends StatelessWidget {
  const TCircularContainer({
    super.key,
    this.width = 80,
    this.height = 80,
    this.backgroundColor,
    this.borderRadius,
    this.child,
  });

  final double width;
  final double height;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final color = backgroundColor ?? Theme.of(context).colorScheme.primaryContainer;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius ?? BorderRadius.circular(999),
      ),
      child: child,
    );
  }
}

