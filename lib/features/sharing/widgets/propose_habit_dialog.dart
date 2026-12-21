import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';

Future<void> showProposeHabitDialog(
  BuildContext context, {
  required SharingGroup group,
}) async {
  final store = context.read<SharingGroupStore>();
  final titleCtrl = TextEditingController();
  final timeCtrl = TextEditingController(text: '19:00 - 19:15 WIB');

  await showDialog<void>(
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
            store.addHabit(
              group.id,
              SharedHabit(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: titleCtrl.text.trim(),
                timeRange: timeCtrl.text.trim(),
              ),
            );
            Navigator.pop(ctx);
          },
          child: const Text('Ajukan'),
        ),
      ],
    ),
  );
}
