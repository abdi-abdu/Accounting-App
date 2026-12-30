import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_tokens.dart';
import '../../features/items/data/item_storage_service.dart';

/// Circle avatar showing the item's photo or first letter.
/// Set muted=true for inactive items (grey background and letter).
class ItemAvatar extends ConsumerWidget {
  const ItemAvatar({
    super.key,
    required this.name,
    this.imagePath,
    this.size = AppTokens.avatarSize,
    this.muted = false,
  });

  final String name;
  final String? imagePath; // Storage path for item photo
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (imagePath == null) {
      return _buildLetterAvatar();
    }

    // Load signed URL and display photo
    // Key by imagePath to ensure FutureBuilder is recreated when path changes.
    // This prevents stale requests for old/deleted photos.
    return FutureBuilder<ItemSignedUrlResult>(
      key: ValueKey(imagePath),
      future: ref.read(itemStorageServiceProvider).getSignedUrl(imagePath!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Loading: show letter avatar
          return _buildLetterAvatar();
        }

        if (snapshot.hasData && snapshot.data is ItemSignedUrlSuccess) {
          final success = snapshot.data as ItemSignedUrlSuccess;
          return CircleAvatar(
            radius: size / 2,
            backgroundColor: AppTokens.cardOutline,
            backgroundImage: NetworkImage(success.url),
            onBackgroundImageError: (_, __) {
              // Error loading image: will show letter via child
            },
            child: null, // No child when image loads successfully
          );
        }

        // Error or failure: fall back to letter avatar
        return _buildLetterAvatar();
      },
    );
  }

  Widget _buildLetterAvatar() {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: muted
          ? AppTokens.textMuted.withValues(alpha: 0.2)
          : AppTokens.primaryContainer,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.5,
          fontWeight: FontWeight.w600,
          color: muted ? AppTokens.textMuted : AppTokens.primaryTeal,
        ),
      ),
    );
  }
}
