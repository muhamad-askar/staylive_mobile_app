import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/friends/friendlist_screen.dart';
import 'package:staylive_mobile_app/features/friends/providers/friends_provider.dart';
import 'package:staylive_mobile_app/features/habit/providers/habit_provider.dart';
import 'package:staylive_mobile_app/features/profile/widgets/profile_cards.dart';
import 'package:staylive_mobile_app/features/profile/widgets/profile_dialogs.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchProfileData();
    });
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

  Future<void> _fetchProfileData() async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;
    await Future.wait([
      context.read<FriendsProvider>().fetchFriends(userId),
      context.read<HabitProvider>().fetchUserStats(userId),
    ]);
  }

  Future<void> _fetchFollowedFriends() async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;
    await context.read<FriendsProvider>().fetchFriends(userId);
  }

  void _copyUserId(String userId) {
    Clipboard.setData(ClipboardData(text: userId));
    _showSnack('ID $userId berhasil disalin');
  }

  Future<void> _submitProfileUpdate({
    required String name,
    String? birthDate,
    required String successMessage,
  }) async {
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.updateProfile(
      name: name,
      birthDate: birthDate,
    );
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage),
          backgroundColor: AppColors.primaryBlue,
        ),
      );
    } else if (authProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage!),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _editUserName(
    String currentName,
    String? currentBirthDate,
  ) async {
    final updatedName = await showEditNameDialog(
      context,
      currentName: currentName,
    );
    if (updatedName == null || !mounted) return;

    await _submitProfileUpdate(
      name: updatedName,
      birthDate: currentBirthDate,
      successMessage: 'Nama pengguna berhasil diperbarui.',
    );
  }

  Future<void> _editBirthDate(
    String currentName,
    DateTime? currentBirthDate,
  ) async {
    final picked = await pickBirthDate(
      context,
      currentBirthDate: currentBirthDate,
    );
    if (picked == null || !mounted) return;

    final formattedDateStr =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';

    await _submitProfileUpdate(
      name: currentName,
      birthDate: formattedDateStr,
      successMessage: 'Tanggal lahir berhasil diperbarui.',
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showLogoutConfirmDialog(context);
    if (!confirmed || !mounted) return;
    await context.read<AuthProvider>().signOut();
  }

  String _formatBirthDate(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr.isEmpty) return 'Belum diatur';
    try {
      final parsed = DateTime.parse(birthDateStr);
      return DateFormat('d MMMM y', 'id_ID').format(parsed.toLocal());
    } catch (_) {
      return birthDateStr;
    }
  }

  String _formatJoinedDate(String? createdAtStr) {
    if (createdAtStr == null || createdAtStr.trim().isEmpty) {
      return 'Bergabung sejak belum diketahui';
    }
    try {
      final normalized = createdAtStr.trim().replaceFirst(' ', 'T');
      final parsed = DateTime.parse(normalized);
      final formatted = DateFormat('d MMMM y', 'id_ID').format(parsed.toLocal());
      return 'Bergabung sejak $formatted';
    } catch (_) {
      return 'Bergabung sejak $createdAtStr';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final friendsProvider = context.watch<FriendsProvider>();
    final habitProvider = context.watch<HabitProvider>();
    final userName = user?.name ?? 'Pengguna StayLive';
    final userId = user?.publicUserCode ?? '#SL-000000';
    final avatarUrl = user?.avatarUrl;
    final birthDateText = _formatBirthDate(user?.birthDate);
    final joinedText = _formatJoinedDate(user?.createdAt);
    final parsedBirthDate =
        (user?.birthDate != null && user!.birthDate!.isNotEmpty)
            ? DateTime.tryParse(user.birthDate!)
            : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(
        title: 'Profil',
        showBack: true,
        showProfile: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        child: Column(
          children: [
            ProfileHeaderCard(
              name: userName,
              userId: userId,
              avatarUrl: avatarUrl,
              joinedText: joinedText,
              onCopyId: () => _copyUserId(userId),
            ),
            const SizedBox(height: 16),
            FollowedFriendsCard(
              friends: friendsProvider.rawFriends,
              isLoading: friendsProvider.isLoading,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FriendlistScreen()),
                );
                _fetchFollowedFriends();
              },
            ),
            const SizedBox(height: 16),
            AchievementCard(
              totalActiveDays: habitProvider.totalActiveDays,
              streakDays: habitProvider.streakDays,
            ),
            const SizedBox(height: 16),
            EditableFieldCard(
              icon: Icons.person_outline_rounded,
              label: 'Nama Pengguna',
              value: userName,
              onEdit: () => _editUserName(userName, user?.birthDate),
            ),
            const SizedBox(height: 12),
            EditableFieldCard(
              icon: Icons.cake_outlined,
              label: 'Tanggal Lahir',
              value: birthDateText,
              onEdit: () => _editBirthDate(userName, parsedBirthDate),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _confirmLogout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.logoutBg,
                  foregroundColor: AppColors.logoutRed,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: const Text(
                  'Keluar Akun',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}
