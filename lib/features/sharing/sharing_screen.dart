import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/core/widgets/navigation_bar.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/friends/widgets/friend_group_dialogs.dart';
import 'package:staylive_mobile_app/features/habit/models/habit_item.dart';
import 'package:staylive_mobile_app/features/habit/providers/habit_provider.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';
import 'package:staylive_mobile_app/features/sharing/widgets/propose_habit_dialog.dart';
import 'package:staylive_mobile_app/features/sharing/widgets/sharing_widgets.dart';

class SharingScreen extends StatefulWidget {
  const SharingScreen({super.key});

  @override
  State<SharingScreen> createState() => _SharingScreenState();
}

class _SharingScreenState extends State<SharingScreen> {
  final _idController = TextEditingController();
  final _userApi = UserApiService();
  String? _selectedGroupId;

  @override
  void initState() {
    super.initState();
    final pendingId = context
        .read<SharingGroupStore>()
        .consumePendingSelectedGroupId();
    if (pendingId != null) {
      _selectedGroupId = pendingId;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchGroups();
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color ?? AppColors.primaryBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _fetchGroups() async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;
    final error = await context.read<SharingGroupStore>().fetchGroups(
      userId: userId,
      selectedDate: HabitItem.formatYmd(DateTime.now()),
    );
    if (error != null) _showSnack(error, color: AppColors.dangerRed);
  }

  Future<void> _sendFriendRequest() async {
    final idText = _idController.text.trim();
    if (idText.isEmpty) return;

    final currentUser = context.read<AuthProvider>().user;
    if (currentUser?.id == null) {
      _showSnack(
        'Sesi pengguna tidak ditemukan. Silakan login ulang.',
        color: AppColors.dangerRed,
      );
      return;
    }

    final result = await _userApi.sendFriendRequest(
      requesterId: currentUser!.id!,
      targetUserCode: idText,
    );
    if (!mounted) return;

    final success = result['success'] == true;
    _showSnack(
      success
          ? 'Permintaan pertemanan dikirim ke $idText'
          : (result['message'] as String),
      color: success ? AppColors.primaryBlue : AppColors.dangerRed,
    );
    if (success) _idController.clear();
  }

  Future<void> _createGroup() async {
    final res = await showCreateGroupDialog(context, null);
    if (res == null || !mounted) return;
    _showSnack(res.message);
    setState(() => _selectedGroupId = res.groupId);
  }

  Future<void> _renameGroup(SharingGroup group) async {
    final userId = context.read<AuthProvider>().user?.id;
    final groupId = int.tryParse(group.id);
    if (userId == null || groupId == null) return;

    final newName = await showRenameGroupDialog(context, group: group);
    if (newName == null || !mounted || newName == group.name) return;

    final res = await context.read<SharingGroupStore>().updateGroupRemote(
      groupId: groupId,
      name: newName,
      userId: userId,
    );
    _showSnack(
      res.message,
      color: res.success ? AppColors.primaryBlue : AppColors.dangerRed,
    );
  }

  Future<void> _deleteOrLeaveGroup(SharingGroup group) async {
    final userId = context.read<AuthProvider>().user?.id;
    final groupId = int.tryParse(group.id);
    if (userId == null || groupId == null) return;

    final actionText = group.isOwner ? 'Hapus Grup' : 'Keluar dari Grup';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(actionText),
        content: Text(
          group.isOwner
              ? 'Yakin ingin menghapus grup "${group.name}" beserta seluruh kebiasaan bersamanya?'
              : 'Yakin ingin keluar dari grup "${group.name}"?',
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
            child: Text(group.isOwner ? 'Hapus' : 'Keluar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final res = await context
        .read<SharingGroupStore>()
        .deleteOrLeaveGroupRemote(groupId: groupId, userId: userId);
    if (!mounted) return;
    _showSnack(
      res.message,
      color: res.success ? AppColors.textMuted : AppColors.dangerRed,
    );
    if (res.success) {
      setState(() => _selectedGroupId = null);
    }
  }

  Future<void> _toggleSharedHabit(SharedHabit habit) async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;

    final now = DateTime.now();
    final res = await context
        .read<SharingGroupStore>()
        .toggleSharedHabitCheckin(
          habit: habit,
          logDate: HabitItem.formatYmd(now),
          completedAt: DateFormat('HH:mm:ss').format(now),
          userId: userId,
        );
    if (!mounted) return;

    if (!res.success) {
      _showSnack(res.message, color: AppColors.dangerRed);
      return;
    }

    if (res.streakDays != null && res.totalActiveDays != null) {
      context.read<HabitProvider>().applyStats(
        streakDays: res.streakDays!,
        totalActiveDays: res.totalActiveDays!,
      );
    }
  }

  Future<void> _deleteSharedHabit(SharedHabit habit) async {
    final userId = context.read<AuthProvider>().user?.id;
    final sharedHabitId = int.tryParse(habit.id);
    if (userId == null || sharedHabitId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kebiasaan Bersama'),
        content: Text('Yakin ingin menghapus "${habit.title}"?'),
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
    if (confirmed != true || !mounted) return;

    final res = await context
        .read<SharingGroupStore>()
        .deleteSharedHabitRemote(
          sharedHabitId: sharedHabitId,
          selectedDate: HabitItem.formatYmd(DateTime.now()),
          userId: userId,
        );
    _showSnack(
      res.message,
      color: res.success ? AppColors.textMuted : AppColors.dangerRed,
    );
  }

  Future<void> _sendReminder(SharingGroup group, SharedHabit habit) async {
    final userId = context.read<AuthProvider>().user?.id;
    final sharedHabitId = int.tryParse(habit.id);
    if (userId == null || sharedHabitId == null) return;

    final res = await context.read<SharingGroupStore>().remindSharedHabit(
      sharedHabitId: sharedHabitId,
      userId: userId,
      selectedDate: HabitItem.formatYmd(DateTime.now()),
    );
    _showSnack(
      res.message,
      color: res.success ? AppColors.primaryBlue : AppColors.dangerRed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sharingStore = context.watch<SharingGroupStore>();
    final groups = sharingStore.groups;
    final activeGroup = sharingStore.findById(_selectedGroupId);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(),
      body: RefreshIndicator(
        onRefresh: _fetchGroups,
        color: AppColors.primaryBlue,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InviteFriendCard(
                controller: _idController,
                onSubmit: _sendFriendRequest,
              ),
              const SizedBox(height: 20),
              if (activeGroup == null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Grup',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    InkWell(
                      onTap: _createGroup,
                      borderRadius: BorderRadius.circular(10),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.add_rounded,
                              size: 18,
                              color: AppColors.primaryBlue,
                            ),
                            SizedBox(width: 2),
                            Text(
                              'Buat Grup',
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
                if (sharingStore.isLoading && groups.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (groups.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text(
                        'Belum ada grup berbagi. Buat grup baru atau undang teman dari FriendList.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  )
                else
                  ...groups.map(
                    (group) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GroupListTile(
                        group: group,
                        onTap: () =>
                            setState(() => _selectedGroupId = group.id),
                      ),
                    ),
                  ),
              ] else ...[
                _buildGroupDetail(activeGroup),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 1),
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
            Expanded(
              child: Text(
                group.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.textMuted,
              ),
              onSelected: (value) {
                if (value == 'rename') _renameGroup(group);
                if (value == 'delete') _deleteOrLeaveGroup(group);
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'rename',
                  child: Text('Ubah Nama Grup'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    group.isOwner ? 'Hapus Grup' : 'Keluar dari Grup',
                    style: const TextStyle(color: AppColors.dangerRed),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        GroupSummaryCard(group: group),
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
              onTap: () => showProposeHabitDialog(context, group: group),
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
        if (group.habits.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'Belum ada kebiasaan bersama di grup ini.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: group.habits.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final habit = group.habits[index];
              return SharedHabitCard(
                habit: habit,
                onRemind: () => _sendReminder(group, habit),
                onToggleStatus: () => _toggleSharedHabit(habit),
                onEdit: () => showProposeHabitDialog(
                  context,
                  group: group,
                  existingHabit: habit,
                ),
                onDelete: () => _deleteSharedHabit(habit),
              );
            },
          ),
      ],
    );
  }
}
