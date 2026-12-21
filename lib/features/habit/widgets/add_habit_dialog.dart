import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';

import '../../../core/services/habit_service.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';

class AddHabitDialog extends StatefulWidget {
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
      builder: (ctx) =>
          AddHabitDialog(selectedDate: selectedDate, onSuccess: onSuccess),
    );
  }

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _isSubmitting = false;
  bool _isRecurring = true;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  String _formatTimeOfDayLabel(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  bool get _invalidTimeRange {
    if (_startTime != null && _endTime != null) {
      return _endTime!.hour < _startTime!.hour ||
          (_endTime!.hour == _startTime!.hour &&
              _endTime!.minute < _startTime!.minute);
    }
    return false;
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    if (title.isEmpty || _invalidTimeRange) return;

    final user = context.read<AuthProvider>().user;
    if (user?.id == null) return;

    setState(() => _isSubmitting = true);

    try {
      final String? endDate = _isRecurring ? null : widget.selectedDate;

      final success = await HabitService.addHabit(
        userId: user!.id!,
        title: title,
        description: description.isEmpty ? null : description,
        startTime: _startTime != null ? _formatTimeOfDay(_startTime!) : null,
        endTime: _endTime != null ? _formatTimeOfDay(_endTime!) : null,
        startDate: widget.selectedDate,
        endDate: endDate,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pop(context);
        widget.onSuccess();
      } else {
        setState(() => _isSubmitting = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Buat Habit Baru',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleController,
                enabled: !_isSubmitting,
                decoration: const InputDecoration(
                  labelText: 'Masukkan Nama Habit',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                enabled: !_isSubmitting,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (Opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Waktu',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSubmitting
                          ? null
                          : () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime:
                                    _startTime ??
                                    const TimeOfDay(hour: 8, minute: 0),
                              );
                              if (picked != null) {
                                setState(() => _startTime = picked);
                              }
                            },
                      icon: const Icon(Icons.access_time, size: 18),
                      label: Text(
                        _startTime != null
                            ? _formatTimeOfDayLabel(_startTime!)
                            : 'Mulai',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('-'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSubmitting
                          ? null
                          : () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime:
                                    _endTime ??
                                    (_startTime ??
                                        const TimeOfDay(hour: 8, minute: 30)),
                              );
                              if (picked != null) {
                                setState(() => _endTime = picked);
                              }
                            },
                      icon: const Icon(Icons.access_time_filled, size: 18),
                      label: Text(
                        _endTime != null
                            ? _formatTimeOfDayLabel(_endTime!)
                            : 'Selesai',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
              if (_invalidTimeRange) ...[
                const SizedBox(height: 6),
                const Text(
                  'Waktu selesai harus setelah waktu mulai!',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
              const SizedBox(height: 12),
              CheckboxListTile(
                title: const Text(
                  'Berlanjut',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                subtitle: const Text(
                  'Habit akan diteruskan ke hari berikutnya',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                value: _isRecurring,
                activeColor: AppColors.primaryBlue,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: _isSubmitting
                    ? null
                    : (val) {
                        if (val != null) setState(() => _isRecurring = val);
                      },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: _isSubmitting ? null : _submit,
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
