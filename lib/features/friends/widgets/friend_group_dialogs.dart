import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/features/friends/models/friend_entry.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';

Future<({String groupId, String message})?> showInviteToGroupDialog(
  BuildContext context,
  FriendEntry friend,
) async {
  final store = context.read<SharingGroupStore>();
  final groups = store.groups;
  if (groups.isEmpty) {
    return showCreateGroupDialog(context, friend);
  }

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
              onTap: () {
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
  FriendEntry friend,
) async {
  final store = context.read<SharingGroupStore>();
  final nameCtrl = TextEditingController();

  return showDialog<({String groupId, String message})>(
    context: context,
    builder: (ctx) => AlertDialog(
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
        decoration: const InputDecoration(
          labelText: 'Nama Grup',
          hintText: 'Contoh: Tim Pagi',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            final name = nameCtrl.text.trim();
            if (name.isEmpty) return;
            final group = store.createGroup(
              name: name,
              initialInvite: friend.toGroupMember(),
            );
            Navigator.pop(ctx, (
              groupId: group.id,
              message: 'Grup "${group.name}" dibuat & ${friend.name} diundang',
            ));
          },
          child: const Text('Buat'),
        ),
      ],
    ),
  );
}
