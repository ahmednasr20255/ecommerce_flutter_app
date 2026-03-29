import 'package:flutter/material.dart';

class TVerticalImageText extends StatelessWidget {
  const TVerticalImageText({
    super.key,
    required this.label,
    this.image,
    this.icon,
    this.onTap,
    this.size = 56,
    this.spacing = 8,
  }) : assert(image != null || icon != null, 'Provide image or icon');

  final String label;
  final String? image;
  final IconData? icon;
  final VoidCallback? onTap;
  final double size;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: size + 24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.surfaceContainerHighest,
                ),
                clipBehavior: Clip.antiAlias,
                child: image != null
                    ? Image.asset(image!, fit: BoxFit.cover)
                    : Icon(icon, color: colorScheme.onSurfaceVariant),
              ),
              SizedBox(height: spacing),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

