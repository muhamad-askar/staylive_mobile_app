import 'package:flutter/material.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';

class HabitFormResult {
  final String title;
  final String? description;
  final String? startTime;
  final String? endTime;
  final bool isRecurring;

  const HabitFormResult({
    required this.title,
    this.description,
    this.startTime,
    this.endTime,
    required this.isRecurring,
  });
}

class HabitFormDialog extends StatefulWidget {
  final String dialogTitle;
  final String titleLabel;
  final String descriptionLabel;
  final String initialTitle;
  final String initialDescription;
  final String? initialStartTime;
  final String? initialEndTime;
  final bool initialRecurring;
  final Future<bool> Function(HabitFormResult result) onSubmit;

  const HabitFormDialog({
    super.key,
    required this.dialogTitle,
    required this.titleLabel,
    required this.descriptionLabel,
    this.initialTitle = '',
    this.initialDescription = '',
    this.initialStartTime,
    this.initialEndTime,
    this.initialRecurring = true,
    required this.onSubmit,
  });

  @override
  State<HabitFormDialog> createState() => _HabitFormDialogState();
}

class _HabitFormDialogState extends State<HabitFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  late bool _isRecurring;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _descriptionController = TextEditingController(
      text: widget.initialDescription,
    );
    _startTime = _parseTime(widget.initialStartTime);
    _endTime = _parseTime(widget.initialEndTime);
    _isRecurring = widget.initialRecurring;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  TimeOfDay? _parseTime(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  String _formatApiTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  String _formatLabelTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  bool get _invalidTimeRange {
    if (_startTime == null || _endTime == null) return false;
    return _endTime!.hour < _startTime!.hour ||
        (_endTime!.hour == _startTime!.hour &&
            _endTime!.minute < _startTime!.minute);
  }

  Future<void> _handleSave() async {
    final title = _titleController.text.trim();
    if (title.isEmpty || _invalidTimeRange) return;

    final desc = _descriptionController.text.trim();
    final result = HabitFormResult(
      title: title,
      description: desc.isEmpty ? null : desc,
      startTime: _startTime != null ? _formatApiTime(_startTime!) : null,
      endTime: _endTime != null ? _formatApiTime(_endTime!) : null,
      isRecurring: _isRecurring,
    );

    setState(() => _isSubmitting = true);
    try {
      final ok = await widget.onSubmit(result);
      if (!mounted) return;
      if (ok) {
        Navigator.pop(context);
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
        title: Text(
          widget.dialogTitle,
          style: const TextStyle(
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
                decoration: InputDecoration(
                  labelText: widget.titleLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                enabled: !_isSubmitting,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: widget.descriptionLabel,
                  border: const OutlineInputBorder(),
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
                            ? _formatLabelTime(_startTime!)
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
                            ? _formatLabelTime(_endTime!)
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
            onPressed: _isSubmitting ? null : _handleSave,
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
