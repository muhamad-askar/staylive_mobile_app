import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/core/widgets/navigation_bar.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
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
    final pendingId = SharingGroupStore.instance.pendingSelectedGroupId;
    if (pendingId != null) {
      _selectedGroupId = pendingId;
      SharingGroupStore.instance.pendingSelectedGroupId = null;
    }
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

  Future<void> _sendFriendRequest() async {
    final idText = _idController.text.trim();
    if (idText.isEmpty) return;

    final formattedHandle = idText.startsWith('@') ? idText : '@$idText';
    final currentUser = context.read<AuthProvider>().user;

    if (currentUser?.id != null) {
      final result = await _userApi.sendFriendRequest(
        requesterId: currentUser!.id!,
        targetUserCode: idText,
      );
      if (!mounted) return;

      final success = result['success'] == true;
      _showSnack(
        success
            ? 'Permintaan bergabung dikirim ke $formattedHandle'
            : (result['message'] as String),
        color: success ? AppColors.primaryBlue : AppColors.dangerRed,
      );
      if (success) _idController.clear();
      return;
    }

    _showSnack('Permintaan bergabung dikirim ke $formattedHandle');
    _idController.clear();
  }

  void _sendReminder(SharingGroup group, SharedHabit habit) {
    _showSnack(
      'Notifikasi pengingat "${habit.title}" dikirim ke anggota ${group.name}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SharingGroupStore.instance,
      builder: (context, _) {
        final groups = SharingGroupStore.instance.groups;
        final activeGroup = SharingGroupStore.instance.findById(
          _selectedGroupId,
        );

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: const CustomAppBar(),
          body: SingleChildScrollView(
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
                  const Text(
                    'Grup',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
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
          bottomNavigationBar: const CustomBottomNavBar(currentIndex: 1),
        );
      },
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
            );
          },
        ),
      ],
    );
  }
}
