import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_screen.dart';

class FriendEntry {
  final String id;
  final String name;
  final String handle;
  final String avatarUrl;

  const FriendEntry({
    required this.id,
    required this.name,
    required this.handle,
    required this.avatarUrl,
  });
}

class FriendlistScreen extends StatefulWidget {
  const FriendlistScreen({super.key});

  @override
  State<FriendlistScreen> createState() => _FriendlistScreenState();
}

class _FriendlistScreenState extends State<FriendlistScreen> {
  List<FriendEntry> friends = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFriendsFromApi();
  }

  Future<void> _fetchFriendsFromApi() async {
    final currentUser = context.read<AuthProvider>().user;
    if (currentUser?.id == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final rawData = await UserApiService().getFriends(currentUser!.id!);
      if (!mounted) return;

      setState(() {
        friends = rawData.map((item) {
          return FriendEntry(
            id: item['id'].toString(),
            name: (item['name'] ?? 'Pengguna').toString(),
            handle: (item['public_user_code'] ?? '').toString(),
            avatarUrl: item['avatar_url']?.toString() ?? '',
          );
        }).toList();
      });
    } catch (_) {
      // Abaikan error fetch awal
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  GroupMember _toGroupMember(FriendEntry friend) => GroupMember(
    id: friend.id,
    name: friend.name,
    handle: friend.handle,
    avatarUrl: friend.avatarUrl.isEmpty ? null : friend.avatarUrl,
    completedTasks: 0,
    totalTasks: 3,
  );

  Future<void> _waveAtFriend(FriendEntry friend) async {
    final currentUser = context.read<AuthProvider>().user;
    final friendId = int.tryParse(friend.id);
    if (currentUser?.id == null || friendId == null) return;

    final res = await UserApiService().waveFriend(
      senderId: currentUser!.id!,
      receiverId: friendId,
    );

    if (!mounted) return;

    final ok = res['success'] == true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Kamu menyapa ${friend.name} (${friend.handle})'
              : (res['message'] ?? 'Gagal mengirim sapaan.'),
        ),
        backgroundColor: ok ? AppColors.primaryBlue : AppColors.dangerRed,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _removeFriend(FriendEntry friend) async {
    final currentUserId = context.read<AuthProvider>().user?.id;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Teman',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        content: Text(
          'Hapus ${friend.name} (${friend.handle}) dari daftar teman yang kamu ikuti?',
          style: const TextStyle(color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final friendId = int.tryParse(friend.id);
    if (currentUserId == null || friendId == null) return;

    final res = await UserApiService().removeFriend(
      userId: currentUserId,
      friendId: friendId,
    );

    if (!mounted) return;

    if (res['success'] == true) {
      setState(() {
        friends.removeWhere((item) => item.id == friend.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${friend.name} dihapus dari daftar teman'),
          backgroundColor: AppColors.textMuted,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal menghapus teman.'),
          backgroundColor: AppColors.dangerRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openSharingWithGroup(String groupId) {
    SharingGroupStore.instance.pendingSelectedGroupId = groupId;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SharingScreen()),
    );
  }

  Future<void> _showInviteToGroupDialog(FriendEntry friend) async {
    final groups = SharingGroupStore.instance.groups;
    if (groups.isEmpty) {
      await _showCreateGroupDialog(friend);
      return;
    }

    await showDialog<void>(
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
                  final added = SharingGroupStore.instance.inviteMember(
                    groupId: g.id,
                    member: _toGroupMember(friend),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        added
                            ? '${friend.name} diundang ke grup ${g.name}'
                            : '${friend.name} sudah ada di grup ${g.name}',
                      ),
                      backgroundColor: AppColors.primaryBlue,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  _openSharingWithGroup(g.id);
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

  Future<void> _showCreateGroupDialog(FriendEntry friend) async {
    final nameCtrl = TextEditingController();
    await showDialog<void>(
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
              final group = SharingGroupStore.instance.createGroup(
                name: name,
                initialInvite: _toGroupMember(friend),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Grup "${group.name}" dibuat & ${friend.name} diundang',
                  ),
                  backgroundColor: AppColors.primaryBlue,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              _openSharingWithGroup(group.id);
            },
            child: const Text('Buat'),
          ),
        ],
      ),
    );
  }

  Future<void> _showFriendActionModal(FriendEntry friend) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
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
                  leading: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.softBlueBg,
                    backgroundImage: friend.avatarUrl.isNotEmpty
                        ? NetworkImage(friend.avatarUrl)
                        : null,
                    child: friend.avatarUrl.isEmpty
                        ? const Icon(
                            Icons.person_rounded,
                            color: AppColors.primaryBlue,
                          )
                        : null,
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
                    Navigator.pop(sheetCtx);
                    _waveAtFriend(friend);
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
                    Navigator.pop(sheetCtx);
                    _showInviteToGroupDialog(friend);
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
                    Navigator.pop(sheetCtx);
                    _showCreateGroupDialog(friend);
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
                    Navigator.pop(sheetCtx);
                    _removeFriend(friend);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(
        title: 'FriendList',
        showBack: true,
        showProfile: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Teman yang Kamu Ikuti',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softBlueBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '${friends.length} Teman',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : friends.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada teman yang kamu ikuti.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: friends.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildFriendCard(friends[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendCard(FriendEntry friend) {
    return InkWell(
      onTap: () => _showFriendActionModal(friend),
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
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.softBlueBg,
              backgroundImage: (friend.avatarUrl.isNotEmpty)
                  ? NetworkImage(friend.avatarUrl)
                  : null,
              onBackgroundImageError: (_, _) {},
              child: (friend.avatarUrl.isEmpty)
                  ? const Icon(
                      Icons.person_rounded,
                      color: AppColors.primaryBlue,
                      size: 24,
                    )
                  : null,
            ),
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
                      fontWeight: FontWeight.w400,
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
