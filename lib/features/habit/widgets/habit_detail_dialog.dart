import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';

import '../../../core/services/habit_service.dart';
import '../widgets/widgets.dart';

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
      builder: (ctx) => HabitDetailDialog(
        habit: habit,
        selectedDay: selectedDay,
        onSuccess: onSuccess,
      ),
    );
  }

  bool get _isPastDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(
      selectedDay.year,
      selectedDay.month,
      selectedDay.day,
    );
    return selected.isBefore(today);
  }

  String get _formattedSelectedDate {
    final y = selectedDay.year.toString().padLeft(4, '0');
    final m = selectedDay.month.toString().padLeft(2, '0');
    final d = selectedDay.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void _showEditModal(BuildContext context) {
    Navigator.pop(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => EditHabitDialog(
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
        title: const Text('Hapus Kebiasaan'),
        content: Text('Apakah Anda yakin ingin menghapus "${habit.title}"?'),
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

    final user = context.read<AuthProvider>().user;
    if (user?.id == null) return;

    final habitId = int.tryParse(habit.id);
    if (habitId == null) return;

    try {
      final success = await HabitService.deleteHabit(
        habitId: habitId,
        userId: user!.id!,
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
    final isPast = _isPastDate;

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Detail Habit',
            style: TextStyle(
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

class EditHabitDialog extends StatefulWidget {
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
  State<EditHabitDialog> createState() => _EditHabitDialogState();
}

class _EditHabitDialogState extends State<EditHabitDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _isSubmitting = false;
  late bool _isRecurring;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.habit.title);
    _descriptionController = TextEditingController(
      text: widget.habit.description ?? '',
    );
    _startTime = _parseTimeString(widget.habit.startTime);
    _endTime = _parseTimeString(widget.habit.endTime);
    _isRecurring = widget.habit.isRecurring;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  TimeOfDay? _parseTimeString(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return null;
    final parts = timeStr.split(':');
    if (parts.length >= 2) {
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null && minute != null) {
        return TimeOfDay(hour: hour, minute: minute);
      }
    }
    return null;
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

  Future<void> _submitEdit() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    if (title.isEmpty || _invalidTimeRange) return;

    final user = context.read<AuthProvider>().user;
    if (user?.id == null) return;

    final habitId = int.tryParse(widget.habit.id);
    if (habitId == null) return;

    setState(() => _isSubmitting = true);

    try {
      final String? endDate = _isRecurring ? null : widget.selectedDate;

      final success = await HabitService.editHabit(
        habitId: habitId,
        userId: user!.id!,
        title: title,
        description: description.isEmpty ? null : description,
        startTime: _startTime != null ? _formatTimeOfDay(_startTime!) : null,
        endTime: _endTime != null ? _formatTimeOfDay(_endTime!) : null,
        endDate: endDate,
        selectedDate: widget.selectedDate,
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
          'Edit Habit',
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
                  labelText: 'Nama Habit',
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
            onPressed: _isSubmitting ? null : _submitEdit,
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
