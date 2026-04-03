import 'package:flutter/material.dart';

/// Header tile: avatar, name, email, and optional edit action.
class TUserProfileTile extends StatelessWidget {
  const TUserProfileTile({
    super.key,
    required this.userName,
    required this.userEmail,
    this.imageAsset,
    this.imageProvider,
    this.onEditPressed,
  });

  final String userName;
  final String userEmail;
  /// Local asset path, e.g. `assets/images/profile/user_profile.png` (listed in `pubspec.yaml`).
  final String? imageAsset;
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
          child: imageProvider != null ? null : _buildAvatarContent(colorScheme),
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

  Widget? _buildAvatarContent(ColorScheme colorScheme) {
    if (imageProvider != null) return null;
    final path = imageAsset;
    if (path != null && path.isNotEmpty) {
      return ClipOval(
        child: Image.asset(
          path,
          width: 72,
          height: 72,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(
            Icons.person_rounded,
            size: 40,
            color: colorScheme.onPrimary,
          ),
        ),
      );
    }
    return Icon(
      Icons.person_rounded,
      size: 40,
      color: colorScheme.onPrimary,
    );
  }
}
