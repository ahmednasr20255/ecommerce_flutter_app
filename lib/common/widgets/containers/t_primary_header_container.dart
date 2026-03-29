import 'package:flutter/material.dart';

import '../shapes/custom_curved_edges.dart';
import 't_circular_container.dart';

class TPrimaryHeaderContainer extends StatelessWidget {
  const TPrimaryHeaderContainer({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipPath(
      clipper: CustomCurvedEdges(),
      child: Container(
        color: colorScheme.primary,
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              top: -30,
              left: -20,
              child: TCircularContainer(
                width: 120,
                height: 120,
                backgroundColor: colorScheme.primaryContainer.withValues(alpha: 0.3),
              ),
            ),
            Positioned(
              bottom: -20,
              right: -30,
              child: TCircularContainer(
                width: 160,
                height: 160,
                backgroundColor: colorScheme.secondaryContainer.withValues(alpha: 0.25),
              ),
            ),
            // Content padding with Material ancestor for ink & inputs
            Material(
              color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 60),
                child: DefaultTextStyle(
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onPrimary,
                      ),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

