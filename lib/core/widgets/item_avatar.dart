import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Circle avatar showing the item's first letter.
/// Optional imageUrl parameter reserved for future photo feature (unused for now).
class ItemAvatar extends StatelessWidget {
  const ItemAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = AppTokens.avatarSize,
  });

  final String name;
  final String? imageUrl; // Reserved for future photo feature
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    // Future: if imageUrl is provided, show NetworkImage
    // For now, always show letter avatar

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppTokens.primaryContainer,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.5,
          fontWeight: FontWeight.w600,
          color: AppTokens.primaryTeal,
        ),
      ),
    );
  }
}
