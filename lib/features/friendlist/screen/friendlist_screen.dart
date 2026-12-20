import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/providers/auth_provider.dart';
import 'package:staylive_mobile_app/services/user_api_service.dart';
import 'package:staylive_mobile_app/widgets/widgets.dart';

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
    return Container(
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
          const SizedBox(width: 8),
          InkWell(
            onTap: () => _waveAtFriend(friend),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppColors.softBlueBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.waving_hand_outlined,
                color: AppColors.primaryBlue,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: () => _removeFriend(friend),
            tooltip: 'Hapus teman',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.textMuted,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
