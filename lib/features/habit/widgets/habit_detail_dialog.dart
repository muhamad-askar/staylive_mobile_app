import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/services/habit_service.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';

import '../models/habit_item.dart';
import 'habit_form_dialog.dart';

class HabitDetailDialog extends StatelessWidget {
  final HabitItem habit;
  final DateTime selectedDay;
  final VoidCallback onSuccess;

  const HabitDetailDialog({
    super.key,
    required this.habit,
    required this.selectedDay,
    required this.onSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    required HabitItem habit,
    required DateTime selectedDay,
    required VoidCallback onSuccess,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => HabitDetailDialog(
        habit: habit,
        selectedDay: selectedDay,
        onSuccess: onSuccess,
      ),
    );
  }

  String get _formattedSelectedDate => HabitItem.formatYmd(selectedDay);

  void _showEditModal(BuildContext context) {
    Navigator.pop(context);
    showDialog<void>(
      context: context,
      builder: (_) => EditHabitDialog(
        habit: habit,
        selectedDate: _formattedSelectedDate,
        onSuccess: onSuccess,
      ),
    );
  }

  Future<void> _confirmDeleteModal(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          habit.isShared ? 'Hapus Kebiasaan Bersama' : 'Hapus Kebiasaan',
        ),
        content: Text(
          habit.isShared
              ? 'Apakah Anda yakin ingin menghapus "${habit.title}" dari grup ${habit.groupName ?? ''}?'
              : 'Apakah Anda yakin ingin menghapus "${habit.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    final userId = context.read<AuthProvider>().user?.id;
    final habitId = int.tryParse(habit.id);
    if (userId == null || habitId == null) return;

    try {
      if (habit.isShared) {
        final res = await context
            .read<SharingGroupStore>()
            .deleteSharedHabitRemote(
              sharedHabitId: habitId,
              selectedDate: _formattedSelectedDate,
              userId: userId,
            );
        if (!context.mounted) return;
        if (res.success) {
          Navigator.pop(context);
          onSuccess();
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(res.message)));
        }
        return;
      }

      final success = await HabitService.deleteHabit(
        habitId: habitId,
        userId: userId,
        selectedDate: _formattedSelectedDate,
      );
      if (!context.mounted) return;
      if (success) {
        Navigator.pop(context);
        onSuccess();
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPast = HabitItem.isPast(selectedDay);

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            habit.isShared ? 'Detail Kebiasaan Grup' : 'Detail Habit',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          if (!isPast)
            Row(
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  onPressed: () => _showEditModal(context),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _confirmDeleteModal(context),
                ),
              ],
            ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (habit.isShared) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.groups_outlined,
                    size: 16,
                    color: AppColors.tealText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    habit.groupName ?? 'Grup Berbagi',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.tealText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          const Text(
            'Nama Habit:',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            habit.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Deskripsi:',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            (habit.description?.isNotEmpty ?? false)
                ? habit.description!
                : 'Tidak ada deskripsi',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Waktu Pelaksanaan:',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 16,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: 6),
              Text(
                habit.timeRange.isNotEmpty
                    ? habit.timeRange
                    : 'Fleksibel / Tanpa jam spesifik',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Status Berlanjut:',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            habit.isRecurring ? 'Aktif' : 'Hanya Hari Ini',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}

class EditHabitDialog extends StatelessWidget {
  final HabitItem habit;
  final String selectedDate;
  final VoidCallback onSuccess;

  const EditHabitDialog({
    super.key,
    required this.habit,
    required this.selectedDate,
    required this.onSuccess,
  });

  @override
  Widget build(BuildContext context) {
    return HabitFormDialog(
      dialogTitle: habit.isShared ? 'Edit Kebiasaan Bersama' : 'Edit Habit',
      titleLabel: 'Nama Habit',
      descriptionLabel: 'Deskripsi (Opsional)',
      initialTitle: habit.title,
      initialDescription: habit.description ?? '',
      initialStartTime: habit.startTime,
      initialEndTime: habit.endTime,
      initialRecurring: habit.isRecurring,
      onSubmit: (result) async {
        final userId = context.read<AuthProvider>().user?.id;
        final habitId = int.tryParse(habit.id);
        if (userId == null || habitId == null) return false;

        if (habit.isShared) {
          final res = await context
              .read<SharingGroupStore>()
              .updateSharedHabitRemote(
                sharedHabitId: habitId,
                userId: userId,
                title: result.title,
                description: result.description,
                startTime: result.startTime,
                endTime: result.endTime,
                endDate: result.isRecurring ? null : selectedDate,
                selectedDate: selectedDate,
              );
          if (res.success) {
            onSuccess();
            return true;
          }
          throw Exception(res.message);
        }

        final ok = await HabitService.editHabit(
          habitId: habitId,
          userId: userId,
          title: result.title,
          description: result.description,
          startTime: result.startTime,
          endTime: result.endTime,
          endDate: result.isRecurring ? null : selectedDate,
          selectedDate: selectedDate,
        );
        if (ok) onSuccess();
        return ok;
      },
    );
  }
}
