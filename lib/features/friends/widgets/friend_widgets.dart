import 'package:flutter/material.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/features/friends/models/friend_entry.dart';

class FriendAvatar extends StatelessWidget {
  final String avatarUrl;
  final double radius;
  final double iconSize;

  const FriendAvatar({
    super.key,
    required this.avatarUrl,
    this.radius = 26,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.softBlueBg,
      backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
      onBackgroundImageError: (_, _) {},
      child: avatarUrl.isEmpty
          ? Icon(
              Icons.person_rounded,
              color: AppColors.primaryBlue,
              size: iconSize,
            )
          : null,
    );
  }
}

class FriendCard extends StatelessWidget {
  final FriendEntry friend;
  final VoidCallback onTap;

  const FriendCard({super.key, required this.friend, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            FriendAvatar(avatarUrl: friend.avatarUrl),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    friend.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    friend.handle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.more_horiz_rounded,
              color: AppColors.textMuted,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class FriendActionSheet extends StatelessWidget {
  final FriendEntry friend;
  final VoidCallback onWave;
  final VoidCallback onInviteToGroup;
  final VoidCallback onCreateGroup;
  final VoidCallback onRemove;

  const FriendActionSheet({
    super.key,
    required this.friend,
    required this.onWave,
    required this.onInviteToGroup,
    required this.onCreateGroup,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: FriendAvatar(
                avatarUrl: friend.avatarUrl,
                radius: 22,
                iconSize: 20,
              ),
              title: Text(
                friend.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(friend.handle),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.waving_hand_outlined,
                color: AppColors.primaryBlue,
              ),
              title: const Text('Sapa'),
              onTap: () {
                Navigator.pop(context);
                onWave();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.group_add_outlined,
                color: AppColors.primaryBlue,
              ),
              title: const Text('Gabung / Undang ke Grup'),
              subtitle: const Text('Pilih grup yang sudah ada'),
              onTap: () {
                Navigator.pop(context);
                onInviteToGroup();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.create_new_folder_outlined,
                color: AppColors.primaryBlue,
              ),
              title: const Text('Buat Grup & Undang'),
              subtitle: const Text('Buat grup baru untuk sharing screen'),
              onTap: () {
                Navigator.pop(context);
                onCreateGroup();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.dangerRed,
              ),
              title: const Text(
                'Hapus Teman',
                style: TextStyle(color: AppColors.dangerRed),
              ),
              onTap: () {
                Navigator.pop(context);
                onRemove();
              },
            ),
          ],
        ),
      ),
    );
  }
}
