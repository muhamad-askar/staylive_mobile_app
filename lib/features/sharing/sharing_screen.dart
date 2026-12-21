import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/widgets/navigation_bar.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';

import 'package:staylive_mobile_app/features/auth/auth_provider.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';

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

class SharingGroup {
  final String id;
  final String name;
  final int streakDays;
  final int totalMembers;
  final List<GroupMember> members;
  final List<SharedHabit> habits;

  const SharingGroup({
    required this.id,
    required this.name,
    required this.streakDays,
    required this.totalMembers,
    required this.members,
    required this.habits,
  });

  double get overallProgress {
    final totalDone = members.fold<int>(0, (sum, m) => sum + m.completedTasks);
    final totalAll = members.fold<int>(0, (sum, m) => sum + m.totalTasks);
    if (totalAll == 0) return 0;
    return totalDone / totalAll;
  }

  int get overallPercent => (overallProgress * 100).round();
}

class SharingScreen extends StatefulWidget {
  const SharingScreen({super.key});

  @override
  State<SharingScreen> createState() => _SharingScreenState();
}

class _SharingScreenState extends State<SharingScreen> {
  final TextEditingController _idController = TextEditingController();
  String? _selectedGroupId;

  final List<SharingGroup> _groups = [
    SharingGroup(
      id: 'besok-aja',
      name: 'BesokAja',
      streakDays: 6,
      totalMembers: 4,
      members: const [
        GroupMember(
          name: 'Nadia Putri',
          handle: '@nadiaputri',
          avatarUrl: null,
          completedTasks: 2,
          totalTasks: 3,
        ),
        GroupMember(
          name: 'Arif Wibowo',
          handle: '@arif_w',
          avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&q=80',
          completedTasks: 3,
          totalTasks: 3,
        ),
        GroupMember(
          name: 'Siti Rahma',
          handle: '@sitirahma',
          avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&q=80',
          completedTasks: 1,
          totalTasks: 3,
        ),
      ],
      habits: [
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
      ],
    ),
  ];

  SharingGroup? get _selectedGroup {
    if (_selectedGroupId == null) return null;
    for (final g in _groups) {
      if (g.id == _selectedGroupId) return g;
    }
    return null;
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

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

  void _sendReminder(SharingGroup group, SharedHabit habit) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Notifikasi pengingat "${habit.title}" dikirim ke anggota ${group.name}',
        ),
        backgroundColor: AppColors.primaryBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showProposeHabitDialog(SharingGroup group) async {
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
                group.habits.insert(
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
    final activeGroup = _selectedGroup;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInviteCard(),
            const SizedBox(height: 20),
            if (activeGroup == null) ...[
              const Text(
                'Grup',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              ..._groups.map(
                (group) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildGroupListTile(group),
                ),
              ),
            ] else ...[
              _buildGroupDetail(activeGroup),
            ],
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 1),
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

  Widget _buildGroupListTile(SharingGroup group) {
    return InkWell(
      onTap: () => setState(() => _selectedGroupId = group.id),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.softBlueBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.groups_outlined,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  Text(
                    '${group.totalMembers} anggota',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.softBlueBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: AppColors.primaryBlue,
                    size: 15,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${group.streakDays} Hari',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupDetail(SharingGroup group) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _selectedGroupId = null),
              icon: const Icon(Icons.arrow_back_rounded),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.groups_outlined,
              color: AppColors.primaryBlue,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              group.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildGroupSummaryCard(group),
        const SizedBox(height: 20),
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
              onTap: () => _showProposeHabitDialog(group),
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
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: group.habits.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildSharedHabitCard(group, group.habits[index]);
          },
        ),
      ],
    );
  }

  Widget _buildGroupSummaryCard(SharingGroup group) {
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
                      '${group.streakDays} Hari',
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
                    'Anggota (${group.totalMembers})',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              Text(
                '${group.overallPercent}% Selesai Hari Ini',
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
              value: group.overallProgress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE2E8F0),
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          ...group.members.map((member) {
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

  Widget _buildSharedHabitCard(SharingGroup group, SharedHabit habit) {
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
                onPressed: () => _sendReminder(group, habit),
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
