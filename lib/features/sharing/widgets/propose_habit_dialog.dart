import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/habit/models/habit_item.dart';
import 'package:staylive_mobile_app/features/habit/widgets/habit_form_dialog.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';

Future<void> showProposeHabitDialog(
  BuildContext context, {
  required SharingGroup group,
  SharedHabit? existingHabit,
}) async {
  final store = context.read<SharingGroupStore>();
  final userId = context.read<AuthProvider>().user?.id;
  final groupId = int.tryParse(group.id);
  final todayStr = HabitItem.formatYmd(DateTime.now());
  final isEdit = existingHabit != null;

  await showDialog<void>(
    context: context,
    builder: (_) => HabitFormDialog(
      dialogTitle: isEdit
          ? 'Edit Kebiasaan Bersama'
          : 'Ajukan Kebiasaan Baru',
      titleLabel: 'Nama Kebiasaan Bersama',
      descriptionLabel: 'Deskripsi (Opsional)',
      initialTitle: existingHabit?.title ?? '',
      initialDescription: existingHabit?.description ?? '',
      initialStartTime: existingHabit?.startTime,
      initialEndTime: existingHabit?.endTime,
      initialRecurring: existingHabit?.isRecurring ?? true,
      onSubmit: (result) async {
        if (userId == null) {
          throw Exception('Sesi pengguna tidak ditemukan.');
        }

        if (isEdit) {
          final sharedHabitId = int.tryParse(existingHabit.id);
          if (sharedHabitId == null) return false;
          final res = await store.updateSharedHabitRemote(
            sharedHabitId: sharedHabitId,
            userId: userId,
            title: result.title,
            description: result.description,
            startTime: result.startTime,
            endTime: result.endTime,
            endDate: result.isRecurring ? null : todayStr,
            selectedDate: todayStr,
          );
          if (!res.success) throw Exception(res.message);
          return true;
        }

        if (groupId == null) return false;
        final res = await store.addSharedHabitRemote(
          groupId: groupId,
          userId: userId,
          title: result.title,
          description: result.description,
          startTime: result.startTime,
          endTime: result.endTime,
          startDate: todayStr,
          endDate: result.isRecurring ? null : todayStr,
          selectedDate: todayStr,
        );
        if (!res.success) throw Exception(res.message);
        return true;
      },
    ),
  );
}

Future<String?> showRenameGroupDialog(
  BuildContext context, {
  required SharingGroup group,
}) async {
  final controller = TextEditingController(text: group.name);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Ubah Nama Grup',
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
          labelText: 'Nama Grup',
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
            final name = controller.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(ctx, name);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}
