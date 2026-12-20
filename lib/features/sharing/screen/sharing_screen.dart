import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/widgets/widgets.dart';

import 'package:staylive_mobile_app/providers/auth_provider.dart';
import 'package:staylive_mobile_app/services/user_api_service.dart';

class GroupMember {
  final String name;
  final String handle;
  final String? avatarUrl;
  final int completedTasks;
  final int totalTasks;

  const GroupMember({
    required this.name,
    required this.handle,
    this.avatarUrl,
    required this.completedTasks,
    required this.totalTasks,
  });

  int get percent =>
      totalTasks == 0 ? 0 : ((completedTasks / totalTasks) * 100).round();
}

class SharedHabit {
  final String id;
  final String title;
  final String timeRange;
  final bool isHighlighted;
  final bool isCompletedAll;
  final String? badgeText;

  const SharedHabit({
    required this.id,
    required this.title,
    required this.timeRange,
    this.isHighlighted = false,
    this.isCompletedAll = false,
    this.badgeText,
  });
}

class SharingScreen extends StatefulWidget {
  const SharingScreen({super.key});

  @override
  State<SharingScreen> createState() => _SharingScreenState();
}

class _SharingScreenState extends State<SharingScreen> {
  final TextEditingController _idController = TextEditingController();
  int navIndex = 2; // Aktif di tab Sharing
  int streakDays = 6;
  int totalMembers = 4;

  final List<GroupMember> members = [
    const GroupMember(
      name: 'Nadia Putri',
      handle: '@nadiaputri',
      avatarUrl: null,
      completedTasks: 2,
      totalTasks: 3,
    ),
    const GroupMember(
      name: 'Arif Wibowo',
      handle: '@arif_w',
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&q=80',
      completedTasks: 3,
      totalTasks: 3,
    ),
    const GroupMember(
      name: 'Siti Rahma',
      handle: '@sitirahma',
      avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&q=80',
      completedTasks: 1,
      totalTasks: 3,
    ),
  ];

  final List<SharedHabit> sharedHabits = [
    const SharedHabit(
      id: '1',
      title: 'Minum Air Putih',
      timeRange: '12:30 - 12:35 WIB',
      isHighlighted: true,
    ),
    const SharedHabit(
      id: '2',
      title: 'Jalan Sore',
      timeRange: '15:30 - 16:00 WIB',
    ),
    const SharedHabit(
      id: '3',
      title: 'Jalan Pagi',
      timeRange: '07:00 - 07:15 WIB',
      isCompletedAll: true,
      badgeText: '100% Tercapai',
    ),
  ];

  double get overallProgress {
    final totalDone = members.fold<int>(0, (sum, m) => sum + m.completedTasks);
    final totalAll = members.fold<int>(0, (sum, m) => sum + m.totalTasks);
    if (totalAll == 0) return 0;
    return totalDone / totalAll;
  }

  int get overallPercent => (overallProgress * 100).round();

  // Integrasi Kirim Permintaan Pertemanan via ID (Alur 1)
  Future<void> _sendFriendRequest() async {
    final idText = _idController.text.trim();
    if (idText.isEmpty) return;

    final currentUser = context.read<AuthProvider>().user;
    if (currentUser?.id != null) {
      final result = await UserApiService().sendFriendRequest(
        requesterId: currentUser!.id!,
        targetUserCode: idText,
      );

      if (!mounted) return;

      final success = result['success'] == true;
      final message = result['message'] as String;
      final formattedHandle = idText.startsWith('@') ? idText : '@$idText';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Permintaan bergabung dikirim ke $formattedHandle'
                : message,
          ),
          backgroundColor: success
              ? AppColors.primaryBlue
              : AppColors.dangerRed,
          behavior: SnackBarBehavior.floating,
        ),
      );

      if (success) _idController.clear();
      return;
    }

    // Fallback UI standar jika belum login
    final formattedHandle = idText.startsWith('@') ? idText : '@$idText';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Permintaan bergabung dikirim ke $formattedHandle'),
        backgroundColor: AppColors.primaryBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
    _idController.clear();
  }

  void _sendReminder(SharedHabit habit) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Notifikasi pengingat "${habit.title}" dikirim ke anggota BesokAja',
        ),
        backgroundColor: AppColors.primaryBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showProposeHabitDialog() async {
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '19:00 - 19:15 WIB');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Ajukan Kebiasaan Baru',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Kebiasaan Bersama',
                hintText: 'Contoh: Stretching Malam',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: timeCtrl,
              decoration: const InputDecoration(
                labelText: 'Jadwal Waktu',
                hintText: '19:00 - 19:15 WIB',
                border: OutlineInputBorder(),
              ),
            ),
          ],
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
              if (titleCtrl.text.trim().isEmpty) return;
              setState(() {
                sharedHabits.insert(
                  0,
                  SharedHabit(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleCtrl.text.trim(),
                    timeRange: timeCtrl.text.trim(),
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: const Text('Ajukan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kartu Kirim Permintaan via ID (UI Persis Aslinya)
            _buildInviteCard(),
            const SizedBox(height: 20),

            // Header Grup BesokAja
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.groups_outlined,
                      color: AppColors.primaryBlue,
                      size: 24,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'BesokAja',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softBlueBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '$streakDays Hari Streak',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Kartu Progres Grup
            _buildGroupSummaryCard(),
            const SizedBox(height: 20),

            // Header Section Kebiasaan Bersama
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Kebiasaan Bersama',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                InkWell(
                  onTap: _showProposeHabitDialog,
                  borderRadius: BorderRadius.circular(10),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 18,
                          color: AppColors.primaryBlue,
                        ),
                        SizedBox(width: 2),
                        Text(
                          'Ajukan Baru',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Daftar Kebiasaan Bersama
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sharedHabits.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildSharedHabitCard(sharedHabits[index]);
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildInviteCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _idController,
              decoration: const InputDecoration(
                hintText: 'Masukkan ID',
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
                prefixIcon: Icon(
                  Icons.alternate_email_rounded,
                  color: AppColors.textMuted,
                  size: 19,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: _sendFriendRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
              label: const Text(
                'Kirim Permintaan',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rekor Streak',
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
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: AppColors.primaryBlue,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$streakDays Hari',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.groups_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Anggota ($totalMembers)',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              Text(
                '$overallPercent% Selesai Hari Ini',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: overallProgress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE2E8F0),
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),

          ...members.map((member) {
            final isPerfect = member.completedTasks == member.totalTasks;
            final isMid = member.completedTasks > 0 && !isPerfect;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: AppColors.softBlueBg,
                      backgroundImage: member.avatarUrl != null
                          ? NetworkImage(member.avatarUrl!)
                          : null,
                      child: member.avatarUrl == null
                          ? const Icon(
                              Icons.person_rounded,
                              size: 19,
                              color: AppColors.primaryBlue,
                            )
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            member.handle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${member.completedTasks}/${member.totalTasks} Selesai',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isPerfect || isMid
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isPerfect
                            ? AppColors.tealText
                            : isMid
                            ? AppColors.primaryBlue
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSharedHabitCard(SharedHabit habit) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: habit.isHighlighted
              ? AppColors.alertCoral
              : AppColors.cardBorder,
          width: habit.isHighlighted ? 1.2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                habit.isCompletedAll
                    ? Icons.check_circle_outline_rounded
                    : habit.isHighlighted
                    ? Icons.schedule_rounded
                    : Icons.dark_mode_outlined,
                size: 16,
                color: habit.isCompletedAll
                    ? AppColors.primaryBlue
                    : habit.isHighlighted
                    ? AppColors.alertCoral
                    : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                habit.timeRange,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: habit.isCompletedAll
                      ? AppColors.primaryBlue
                      : habit.isHighlighted
                      ? AppColors.alertCoral
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            habit.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          if (habit.isCompletedAll && habit.badgeText != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  size: 16,
                  color: AppColors.tealText,
                ),
                const SizedBox(width: 6),
                Text(
                  habit.badgeText!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.tealText,
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: () => _sendReminder(habit),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE2E8F0),
                  foregroundColor: const Color(0xFF475569),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.send_rounded, size: 16),
                label: const Text(
                  'Kirim Notifikasi Pengingat',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
