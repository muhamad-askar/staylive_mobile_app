import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/friends/models/friend_entry.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';

Future<({String groupId, String message})?> showInviteToGroupDialog(
  BuildContext context,
  FriendEntry friend,
) async {
  final store = context.read<SharingGroupStore>();
  final userId = context.read<AuthProvider>().user?.id;
  if (userId != null) {
    await store.fetchGroups(userId: userId);
  }
  if (!context.mounted) return null;

  final groups = store.groups;
  if (groups.isEmpty) {
    return showCreateGroupDialog(context, friend);
  }

  final friendId = int.tryParse(friend.id);

  return showDialog<({String groupId, String message})>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'Gabung / Undang ${friend.name}',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: groups.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final g = groups[i];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.groups_outlined,
                color: AppColors.primaryBlue,
              ),
              title: Text(
                g.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${g.totalMembers} anggota'),
              onTap: () async {
                final groupId = int.tryParse(g.id);
                if (userId != null && groupId != null && friendId != null) {
                  final res = await store.inviteMemberRemote(
                    groupId: groupId,
                    friendId: friendId,
                    userId: userId,
                  );
                  if (!ctx.mounted) return;
                  if (!res.success) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(
                        content: Text(res.message),
                        backgroundColor: AppColors.dangerRed,
                      ),
                    );
                    Navigator.pop(ctx);
                    return;
                  }
                  Navigator.pop(ctx, (
                    groupId: g.id,
                    message: '${friend.name} diundang ke grup ${g.name}',
                  ));
                  return;
                }

                final added = store.inviteMember(
                  groupId: g.id,
                  member: friend.toGroupMember(),
                );
                Navigator.pop(ctx, (
                  groupId: g.id,
                  message: added
                      ? '${friend.name} diundang ke grup ${g.name}'
                      : '${friend.name} sudah ada di grup ${g.name}',
                ));
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}

Future<({String groupId, String message})?> showCreateGroupDialog(
  BuildContext context,
  FriendEntry? friend,
) async {
  final store = context.read<SharingGroupStore>();
  final userId = context.read<AuthProvider>().user?.id;
  final friendId = friend != null ? int.tryParse(friend.id) : null;
  final nameCtrl = TextEditingController();
  var isSubmitting = false;

  return showDialog<({String groupId, String message})>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Buat Grup Baru',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        content: TextField(
          controller: nameCtrl,
          enabled: !isSubmitting,
          decoration: const InputDecoration(
            labelText: 'Nama Grup',
            hintText: 'Contoh: Tim Pagi',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: isSubmitting
                ? null
                : () async {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;

                    if (userId != null) {
                      setDialogState(() => isSubmitting = true);
                      final res = await store.createGroupRemote(
                        name: name,
                        initialFriendId: friendId,
                        userId: userId,
                      );
                      if (!ctx.mounted) return;
                      if (!res.success || res.group == null) {
                        setDialogState(() => isSubmitting = false);
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: Text(res.message),
                            backgroundColor: AppColors.dangerRed,
                          ),
                        );
                        return;
                      }
                      Navigator.pop(ctx, (
                        groupId: res.group!.id,
                        message: friend != null
                            ? 'Grup "${res.group!.name}" dibuat & ${friend.name} diundang'
                            : 'Grup "${res.group!.name}" berhasil dibuat',
                      ));
                      return;
                    }

                    final group = store.createGroup(
                      name: name,
                      initialInvite: friend?.toGroupMember(),
                    );
                    Navigator.pop(ctx, (
                      groupId: group.id,
                      message: friend != null
                          ? 'Grup "${group.name}" dibuat & ${friend.name} diundang'
                          : 'Grup "${group.name}" berhasil dibuat',
                    ));
                  },
            child: isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Buat'),
          ),
        ],
      ),
    ),
  );
}
