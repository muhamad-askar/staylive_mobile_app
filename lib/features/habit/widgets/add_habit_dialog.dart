import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/services/habit_service.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';

import 'habit_form_dialog.dart';

class AddHabitDialog extends StatelessWidget {
  final String selectedDate;
  final VoidCallback onSuccess;

  const AddHabitDialog({
    super.key,
    required this.selectedDate,
    required this.onSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    required String selectedDate,
    required VoidCallback onSuccess,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          AddHabitDialog(selectedDate: selectedDate, onSuccess: onSuccess),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HabitFormDialog(
      dialogTitle: 'Buat Habit Baru',
      titleLabel: 'Masukkan Nama Habit',
      descriptionLabel: 'Deskripsi (Opsional)',
      onSubmit: (result) async {
        final userId = context.read<AuthProvider>().user?.id;
        if (userId == null) return false;

        final ok = await HabitService.addHabit(
          userId: userId,
          title: result.title,
          description: result.description,
          startTime: result.startTime,
          endTime: result.endTime,
          startDate: selectedDate,
          endDate: result.isRecurring ? null : selectedDate,
        );
        if (ok) onSuccess();
        return ok;
      },
    );
  }
}
