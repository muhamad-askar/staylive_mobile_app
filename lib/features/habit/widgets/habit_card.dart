import 'package:flutter/material.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';

enum HabitStatus { belumSelesai, menunggu, tercapai }

class HabitItem {
  final String id;
  final String title;
  final String? description;
  final String timeRange;
  final String? startTime;
  final String? endTime;
  final String? startDate;
  final String? endDate;
  final bool isRecurring; // True jika end_date null/kosong
  final bool isShared;
  HabitStatus status;
  String? completedAt;

  HabitItem({
    required this.id,
    required this.title,
    this.description,
    required this.timeRange,
    this.startTime,
    this.endTime,
    this.startDate,
    this.endDate,
    this.isRecurring = true,
    this.isShared = false,
    this.status = HabitStatus.belumSelesai,
    this.completedAt,
  });

  factory HabitItem.fromJson(Map<String, dynamic> json) {
    final startTimeStr = json['start_time']?.toString().trim() ?? '';
    final endTimeStr = json['end_time']?.toString().trim() ?? '';
    final rawEndDate = json['end_date']?.toString().trim();
    final endDateStr =
        (rawEndDate == null || rawEndDate.isEmpty || rawEndDate == 'null')
        ? null
        : rawEndDate;
    final rawStartDate = json['start_date']?.toString().trim();
    final startDateStr =
        (rawStartDate == null || rawStartDate.isEmpty || rawStartDate == 'null')
        ? null
        : rawStartDate;
    final rawDescription = json['description']?.toString().trim();
    final descriptionStr =
        (rawDescription == null ||
            rawDescription.isEmpty ||
            rawDescription == 'null')
        ? null
        : rawDescription;

    String rangeDisplay = '';
    if (startTimeStr.isNotEmpty && endTimeStr.isNotEmpty) {
      rangeDisplay = '$startTimeStr - $endTimeStr WIB';
    } else if (startTimeStr.isNotEmpty) {
      rangeDisplay = '$startTimeStr WIB';
    }

    HabitStatus parsedStatus = HabitStatus.belumSelesai;
    final statusStr = json['status']?.toString();
    if (statusStr == 'tercapai') {
      parsedStatus = HabitStatus.tercapai;
    } else if (statusStr == 'menunggu') {
      parsedStatus = HabitStatus.menunggu;
    }

    final rawCompleted = json['completed_at']?.toString().trim();
    final completedStr =
        (rawCompleted == null || rawCompleted.isEmpty || rawCompleted == 'null')
        ? null
        : rawCompleted;

    return HabitItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: descriptionStr,
      startTime: startTimeStr.isNotEmpty ? startTimeStr : null,
      endTime: endTimeStr.isNotEmpty ? endTimeStr : null,
      startDate: startDateStr,
      endDate: endDateStr,
      isRecurring: endDateStr == null,
      timeRange: rangeDisplay,
      status: parsedStatus,
      completedAt: completedStr,
    );
  }
}

class HabitCard extends StatelessWidget {
  final HabitItem habit;
  final VoidCallback onToggleStatus;
  final VoidCallback? onTap;
  final bool isFutureDate; // Flag penanda hari esok/mendatang

  const HabitCard({
    super.key,
    required this.habit,
    required this.onToggleStatus,
    this.onTap,
    this.isFutureDate = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = habit.status == HabitStatus.tercapai;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDone ? const Color(0xFFFDFDFE) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isDone) ...[
              Row(
                children: [
                  if (habit.timeRange.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softBlueBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: AppColors.primaryBlue,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            habit.timeRange,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                habit.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      (habit.description?.isNotEmpty ?? false)
                          ? habit.description!
                          : 'Tidak ada deskripsi',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Tombol Check In Selesai
                  ElevatedButton.icon(
                    onPressed: isFutureDate ? null : onToggleStatus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isFutureDate
                          ? const Color(0xFFCBD5E1)
                          : AppColors.primaryBlue,
                      disabledBackgroundColor: const Color(0xFFCBD5E1),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text(
                      'Selesai',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Selesai / Tercapai view
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.softBlueBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 14,
                                    color: AppColors.primaryBlue,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Tercapai',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Selesai ${habit.completedAt ?? ''}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          habit.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        if (habit.description != null &&
                            habit.description!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            habit.description!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: isFutureDate ? null : onToggleStatus,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.softBlueBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF93C5FD)),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: Color(0xFF60A5FA),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
