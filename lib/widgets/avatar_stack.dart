import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/app_user.dart';

class AvatarStack extends StatelessWidget {
  const AvatarStack({
    required this.users,
    this.maxVisible = 3,
    this.size = 32,
    super.key,
  });

  final List<AppUser> users;
  final int maxVisible;
  final double size;

  @override
  Widget build(BuildContext context) {
    final visibleUsers = users.take(maxVisible).toList();
    final remaining = users.length - visibleUsers.length;

    return SizedBox(
      height: size,
      width: size + (visibleUsers.length * size * 0.58) + (remaining > 0 ? size * 0.58 : 0),
      child: Stack(
        children: [
          for (var index = 0; index < visibleUsers.length; index++)
            Positioned(
              left: index * size * 0.58,
              child: _AvatarBubble(
                label: visibleUsers[index].name.substring(0, 1).toUpperCase(),
                size: size,
                backgroundColor: Colors.white,
                textColor: AppTheme.primary,
              ),
            ),
          if (remaining > 0)
            Positioned(
              left: visibleUsers.length * size * 0.58,
              child: _AvatarBubble(
                label: '+$remaining',
                size: size,
                backgroundColor: AppTheme.softPurple,
                textColor: AppTheme.primary,
              ),
            ),
        ],
      ),
    );
  }
}

class _AvatarBubble extends StatelessWidget {
  const _AvatarBubble({
    required this.label,
    required this.size,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final double size;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.background, width: 2),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
