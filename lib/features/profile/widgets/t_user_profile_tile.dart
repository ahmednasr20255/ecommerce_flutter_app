import 'package:flutter/material.dart';

/// Header tile: avatar, name, email, and optional edit action.
class TUserProfileTile extends StatelessWidget {
  const TUserProfileTile({
    super.key,
    required this.userName,
    required this.userEmail,
    this.imageProvider,
    this.onEditPressed,
  });

  final String userName;
  final String userEmail;
  final ImageProvider? imageProvider;
  final VoidCallback? onEditPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: colorScheme.onPrimary.withValues(alpha: 0.18),
          foregroundImage: imageProvider,
          child: imageProvider == null
              ? Icon(
                  Icons.person_rounded,
                  size: 40,
                  color: colorScheme.onPrimary,
                )
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userName,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                userEmail,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onPrimary.withValues(alpha: 0.88),
                ),
              ),
            ],
          ),
        ),
        Material(
          color: colorScheme.onPrimary.withValues(alpha: 0.12),
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: onEditPressed,
            icon: Icon(
              Icons.edit_outlined,
              color: colorScheme.onPrimary,
              size: 22,
            ),
            tooltip: 'Edit profile',
          ),
        ),
      ],
    );
  }
}
