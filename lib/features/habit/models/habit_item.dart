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
  final bool isRecurring;
  final bool isShared;
  final int? groupId;
  final String? groupName;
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
    this.groupId,
    this.groupName,
    this.status = HabitStatus.belumSelesai,
    this.completedAt,
  });

  static String? _cleanNullable(Object? raw) {
    final value = raw?.toString().trim();
    if (value == null || value.isEmpty || value == 'null') return null;
    return value;
  }

  factory HabitItem.fromJson(Map<String, dynamic> json) {
    final startTimeStr = _cleanNullable(json['start_time']) ?? '';
    final endTimeStr = _cleanNullable(json['end_time']) ?? '';
    final endDateStr = _cleanNullable(json['end_date']);
    final startDateStr = _cleanNullable(json['start_date']);
    final descriptionStr = _cleanNullable(json['description']);
    final completedStr = _cleanNullable(json['completed_at']);
    final groupNameStr = _cleanNullable(json['group_name']);

    final rawGroupId = json['group_id'];
    final parsedGroupId = rawGroupId is int
        ? rawGroupId
        : (rawGroupId != null ? int.tryParse(rawGroupId.toString()) : null);

    final rawIsShared = json['is_shared'];
    final isShared =
        rawIsShared == true || rawIsShared == 1 || rawIsShared == '1';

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

    return HabitItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: descriptionStr,
      startTime: startTimeStr.isNotEmpty ? startTimeStr : null,
      endTime: endTimeStr.isNotEmpty ? endTimeStr : null,
      startDate: startDateStr,
      endDate: endDateStr,
      isRecurring: endDateStr == null,
      isShared: isShared,
      groupId: parsedGroupId,
      groupName: groupNameStr,
      timeRange: rangeDisplay,
      status: parsedStatus,
      completedAt: completedStr,
    );
  }

  static String formatYmd(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static bool isPast(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    return target.isBefore(today);
  }

  static bool isFuture(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    return target.isAfter(today);
  }
}
