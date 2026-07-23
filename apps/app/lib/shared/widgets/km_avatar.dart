import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';

enum KMAvatarSize { small, medium, large, xLarge }

/// Avatar widget with image caching, fallback initials, size variants, and online status dot.
class KMAvatar extends StatelessWidget {
  const KMAvatar({
    this.imageUrl,
    this.name,
    this.size = KMAvatarSize.medium,
    this.isOnline = false,
    this.showBadge = false,
    this.onTap,
    super.key,
  });

  final String? imageUrl;
  final String? name;
  final KMAvatarSize size;
  final bool isOnline;
  final bool showBadge;
  final VoidCallback? onTap;

  String get _initials {
    if (name == null || name!.trim().isEmpty) return '?';
    final parts = name!.trim().split(' ');
    if (parts.length > 1 && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final double dimension;
    final double fontSize;

    switch (size) {
      case KMAvatarSize.small:
        dimension = 32;
        fontSize = 12;
      case KMAvatarSize.medium:
        dimension = 44;
        fontSize = 16;
      case KMAvatarSize.large:
        dimension = 64;
        fontSize = 22;
      case KMAvatarSize.xLarge:
        dimension = 96;
        fontSize = 32;
    }

    final avatarContent = CircleAvatar(
      radius: dimension / 2,
      backgroundColor: theme.colorScheme.primaryContainer,
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? ClipOval(
              child: CachedNetworkImage(
                imageUrl: imageUrl!,
                width: dimension,
                height: dimension,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Text(
                  _initials,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            )
          : Text(
              _initials,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
    );

    final widgetWithBadge = Stack(
      children: [
        avatarContent,
        if (showBadge || isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: dimension * 0.28,
              height: dimension * 0.28,
              decoration: BoxDecoration(
                color: isOnline
                    ? AppTheme.successLight
                    : theme.colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: widgetWithBadge,
      );
    }

    return widgetWithBadge;
  }
}
