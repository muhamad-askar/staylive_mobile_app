import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/friends/models/friend_entry.dart';
import 'package:staylive_mobile_app/features/friends/widgets/friend_group_dialogs.dart';
import 'package:staylive_mobile_app/features/friends/widgets/friend_widgets.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_screen.dart';

class FriendlistScreen extends StatefulWidget {
  const FriendlistScreen({super.key});

  @override
  State<FriendlistScreen> createState() => _FriendlistScreenState();
}

class _FriendlistScreenState extends State<FriendlistScreen> {
  final _userApi = UserApiService();
  List<FriendEntry> friends = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFriendsFromApi();
  }

  void _showSnack(String message, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color ?? AppColors.primaryBlue,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _fetchFriendsFromApi() async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final rawData = await _userApi.getFriends(userId);
      if (!mounted) return;
      setState(() {
        friends = rawData
            .map<FriendEntry>((entry) =>
                FriendEntry.fromJson(Map<String, dynamic>.from(entry as Map)))
            .toList();
      });
    } catch (_) {
      // Abaikan error fetch awal
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _waveAtFriend(FriendEntry friend) async {
    final userId = context.read<AuthProvider>().user?.id;
    final friendId = int.tryParse(friend.id);
    if (userId == null || friendId == null) return;

    final res = await _userApi.waveFriend(
      senderId: userId,
      receiverId: friendId,
    );
    final ok = res['success'] == true;
    _showSnack(
      ok
          ? 'Kamu menyapa ${friend.name} (${friend.handle})'
          : (res['message'] ?? 'Gagal mengirim sapaan.'),
      color: ok ? AppColors.primaryBlue : AppColors.dangerRed,
    );
  }

  Future<void> _removeFriend(FriendEntry friend) async {
    final userId = context.read<AuthProvider>().user?.id;
    final friendId = int.tryParse(friend.id);
    if (userId == null || friendId == null) return;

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

    final res = await _userApi.removeFriend(userId: userId, friendId: friendId);
    if (!mounted) return;

    if (res['success'] == true) {
      setState(() => friends.removeWhere((item) => item.id == friend.id));
      _showSnack(
        '${friend.name} dihapus dari daftar teman',
        color: AppColors.textMuted,
      );
    } else {
      _showSnack(
        res['message'] ?? 'Gagal menghapus teman.',
        color: AppColors.dangerRed,
      );
    }
  }

  void _handleGroupResult(({String groupId, String message})? result) {
    if (result == null || !mounted) return;
    _showSnack(result.message);
    SharingGroupStore.instance.pendingSelectedGroupId = result.groupId;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SharingScreen()),
    );
  }

  Future<void> _showFriendActionModal(FriendEntry friend) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => FriendActionSheet(
        friend: friend,
        onWave: () => _waveAtFriend(friend),
        onInviteToGroup: () async {
          final res = await showInviteToGroupDialog(context, friend);
          _handleGroupResult(res);
        },
        onCreateGroup: () async {
          final res = await showCreateGroupDialog(context, friend);
          _handleGroupResult(res);
        },
        onRemove: () => _removeFriend(friend),
      ),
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
                        itemBuilder: (_, index) => FriendCard(
                          friend: friends[index],
                          onTap: () => _showFriendActionModal(friends[index]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
