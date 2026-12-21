import 'package:flutter/material.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/features/notification/models/app_notification_item.dart';

class NotificationCard extends StatelessWidget {
  final AppNotificationItem item;
  final void Function(String actionLabel) onAction;

  const NotificationCard({
    super.key,
    required this.item,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final hasSubtitle =
        item.subtitleQuote != null && item.subtitleQuote!.trim().isNotEmpty;
    final hasAvatar = item.avatarUrl != null && item.avatarUrl!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: hasSubtitle
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: hasSubtitle ? 4 : 0),
            child: CircleAvatar(
              radius: 25,
              backgroundColor: AppColors.softBlueBg,
              backgroundImage: hasAvatar ? NetworkImage(item.avatarUrl!) : null,
              child: !hasAvatar
                  ? const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.primaryBlue,
                      size: 25,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.categoryLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.handle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                if (hasSubtitle) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.subtitleQuote!,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          _buildTrailing(hasSubtitle),
        ],
      ),
    );
  }

  Widget _buildTrailing(bool hasSubtitle) {
    if (item.decisionStatus != null) {
      final isAccepted = item.decisionStatus == 'Diterima';
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isAccepted
              ? AppColors.primaryBlue.withValues(alpha: 0.12)
              : AppColors.neutralButtonBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          item.decisionStatus!,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isAccepted ? AppColors.primaryBlue : AppColors.textMuted,
          ),
        ),
      );
    }

    if (item.type != NotificationType.joinRequest) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: hasSubtitle ? 8 : 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 38,
            child: ElevatedButton(
              onPressed: () => onAction('Diterima'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Terima',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 38,
            child: ElevatedButton(
              onPressed: () => onAction('Ditolak'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neutralButtonBg,
                foregroundColor: AppColors.textMuted,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Tolak',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
