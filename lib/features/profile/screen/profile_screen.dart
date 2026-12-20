import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/features/friendlist/screen/friendlist_screen.dart';
import 'package:staylive_mobile_app/providers/auth_provider.dart';
import 'package:staylive_mobile_app/services/user_api_service.dart';
import 'package:staylive_mobile_app/widgets/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<dynamic> _followedFriends = [];
  bool _isLoadingFriends = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchFollowedFriends();
    });
  }

  Future<void> _fetchFollowedFriends() async {
    final user = context.read<AuthProvider>().user;
    if (user?.id == null) return;

    setState(() => _isLoadingFriends = true);
    try {
      final rawData = await UserApiService().getFriends(user!.id!);
      if (mounted) {
        setState(() {
          _followedFriends = rawData;
        });
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _isLoadingFriends = false);
      }
    }
  }

  String _getInitial(String name) {
    if (name.trim().isEmpty) return '?';
    return name.trim().toUpperCase();
  }

  Color _getCircleColor(int index) {
    const colors = [
      Color(0xFFDBEAFE),
      Color(0xFFE2E8F0),
      Color(0xFFCFFAFE),
      Color(0xFFFCE7F3),
    ];
    return colors[index % colors.length];
  }

  Color _getTextColor(int index) {
    const colors = [
      Color(0xFF1D4ED8),
      Color(0xFF475569),
      Color(0xFF0E7490),
      Color(0xFFBE185D),
    ];
    return colors[index % colors.length];
  }

  void _copyUserId(String userId) {
    Clipboard.setData(ClipboardData(text: userId));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ID $userId berhasil disalin'),
        backgroundColor: AppColors.primaryBlue,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _editUserName(
    String currentName,
    String? currentBirthDate,
  ) async {
    final controller = TextEditingController(text: currentName);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Ubah Nama Pengguna',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama Pengguna',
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
            onPressed: () async {
              final updatedName = controller.text.trim();
              if (updatedName.isEmpty) return;

              Navigator.pop(ctx);

              final authProvider = context.read<AuthProvider>();
              final success = await authProvider.updateProfile(
                name: updatedName,
                birthDate: currentBirthDate,
              );

              if (!mounted) return;

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Nama pengguna berhasil diperbarui.'),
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
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _editBirthDate(
    String currentName,
    DateTime? currentBirthDate,
  ) async {
    final initial = currentBirthDate ?? DateTime(2000, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      final formattedDateStr =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";

      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.updateProfile(
        name: currentName,
        birthDate: formattedDateStr,
      );

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tanggal lahir berhasil diperbarui.'),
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
  }

  Future<void> _confirmLogout() async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Keluar Akun',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun StayLive?',
          style: TextStyle(color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.logoutRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<AuthProvider>().signOut();
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  String _formatBirthDate(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr.isEmpty) {
      return 'Belum diatur';
    }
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
      final formatted = DateFormat(
        'd MMMM y',
        'id_ID',
      ).format(parsed.toLocal());
      return 'Bergabung sejak $formatted';
    } catch (_) {
      return 'Bergabung sejak $createdAtStr';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    final userName = user?.name ?? 'Pengguna StayLive';
    final userId = user?.publicUserCode ?? '#SL-000000';
    final avatarUrl = user?.avatarUrl;
    final birthDateText = _formatBirthDate(user?.birthDate);
    final joinedText = _formatJoinedDate(user?.createdAt);

    DateTime? parsedBirthDate;
    if (user?.birthDate != null && user!.birthDate!.isNotEmpty) {
      parsedBirthDate = DateTime.tryParse(user.birthDate!);
    }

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
            _buildUserHeaderCard(
              name: userName,
              userId: userId,
              avatarUrl: avatarUrl,
              joinedText: joinedText,
            ),
            const SizedBox(height: 16),
            const PremiumBanner(),
            const SizedBox(height: 16),
            _buildFollowedFriendsCard(),
            const SizedBox(height: 16),
            _buildAchievementCard(),
            const SizedBox(height: 16),
            _buildEditableFieldCard(
              icon: Icons.person_outline_rounded,
              label: 'Nama Pengguna',
              value: userName,
              onEdit: () => _editUserName(userName, user?.birthDate),
            ),
            const SizedBox(height: 12),
            _buildEditableFieldCard(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.tealText,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Staylive Android v1.2.0',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Color(0xFFCBD5E1),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeaderCard({
    required String name,
    required String userId,
    required String? avatarUrl,
    required String joinedText,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: AppColors.softBlueBg,
            backgroundImage: (avatarUrl != null && avatarUrl.isNotEmpty)
                ? NetworkImage(avatarUrl)
                : null,
            child: (avatarUrl == null || avatarUrl.isEmpty)
                ? const Icon(
                    Icons.person_rounded,
                    size: 38,
                    color: AppColors.primaryBlue,
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () => _copyUserId(userId),
                  borderRadius: BorderRadius.circular(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        userId,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.copy_rounded,
                        size: 15,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softBlueBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    joinedText,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowedFriendsCard() {
    const double avatarSize = 36;
    const double step = 24;

    final displayCount = _followedFriends.length > 3
        ? 3
        : _followedFriends.length;
    final double stackWidth = displayCount > 0
        ? avatarSize + (displayCount - 1) * step
        : avatarSize;

    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const FriendlistScreen()),
        );
        _fetchFollowedFriends();
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            if (_isLoadingFriends)
              const SizedBox(
                width: avatarSize,
                height: avatarSize,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (_followedFriends.isEmpty)
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: const BoxDecoration(
                  color: AppColors.softBlueBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.people_outline_rounded,
                  size: 20,
                  color: AppColors.primaryBlue,
                ),
              )
            else
              SizedBox(
                width: stackWidth,
                height: avatarSize,
                child: Stack(
                  children: List.generate(displayCount, (index) {
                    final friend = _followedFriends[index];
                    final friendName = (friend['name'] ?? 'Pengguna')
                        .toString();
                    final avatarUrl = friend['avatar_url']?.toString();

                    return Positioned(
                      left: index * step,
                      child: Container(
                        width: avatarSize,
                        height: avatarSize,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _getCircleColor(index),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: (avatarUrl != null && avatarUrl.isNotEmpty)
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: Image.network(
                                  avatarUrl,
                                  width: avatarSize,
                                  height: avatarSize,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Text(
                                    _getInitial(friendName),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: _getTextColor(index),
                                    ),
                                  ),
                                ),
                              )
                            : Text(
                                _getInitial(friendName),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _getTextColor(index),
                                ),
                              ),
                      ),
                    );
                  }),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _followedFriends.isEmpty
                    ? 'Teman Diikuti'
                    : 'Teman Diikuti (${_followedFriends.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.show_chart_rounded,
                    size: 20,
                    color: AppColors.primaryBlue,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Rekor Pencapaian',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              Text(
                'Statistik Total',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F8FE),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6E9FC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_outlined,
                    color: AppColors.primaryBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Konsistensi 3 Minggu',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: AppColors.primaryBlue,
                          ),
                        ],
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Badge Kehormatan Vitalitas Emas',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatBox(
                  value: '24',
                  valueColor: AppColors.textDark,
                  label: 'Total Hari\nAktif',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatBox(
                  value: '6 Hari',
                  valueColor: AppColors.primaryBlue,
                  label: 'Streak Aktif',
                  showWatermarkIcon: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatBox(
                  value: '18',
                  valueColor: AppColors.tealText,
                  label: 'Tempat\nDikunjungi',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required String value,
    required Color valueColor,
    required String label,
    bool showWatermarkIcon = false,
  }) {
    return Container(
      height: 104,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        children: [
          if (showWatermarkIcon)
            Positioned(
              right: 2,
              top: 0,
              child: Icon(
                Icons.local_fire_department_rounded,
                size: 24,
                color: AppColors.primaryBlue.withValues(alpha: 0.14),
              ),
            ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableFieldCard({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onEdit,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.iconCircleBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryBlue, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(
              Icons.edit_outlined,
              color: AppColors.primaryBlue,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
