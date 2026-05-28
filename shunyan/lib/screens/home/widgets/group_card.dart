import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../models/chat_group.dart';

class GroupCard extends StatelessWidget {
  final ChatGroup group;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const GroupCard({
    super.key,
    required this.group,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final color = group.colorIndex >= 0 && group.colorIndex < AppColors.macaronColors.length
        ? AppColors.macaronColors[group.colorIndex]
        : AppColors.macaronColors[0];

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  group.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (group.lastMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    group.lastMessage!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
