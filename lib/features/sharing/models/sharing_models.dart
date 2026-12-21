class GroupMember {
  final String id;
  final String name;
  final String handle;
  final String? avatarUrl;
  final String role;
  final int completedTasks;
  final int totalTasks;

  const GroupMember({
    required this.id,
    required this.name,
    required this.handle,
    this.avatarUrl,
    this.role = 'member',
    required this.completedTasks,
    required this.totalTasks,
  });

  int get percent =>
      totalTasks == 0 ? 0 : ((completedTasks / totalTasks) * 100).round();

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      handle: (json['handle'] ?? '').toString(),
      avatarUrl: json['avatar_url']?.toString(),
      role: (json['role'] ?? 'member').toString(),
      completedTasks: (json['completed_tasks'] as num?)?.toInt() ?? 0,
      totalTasks: (json['total_tasks'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'handle': handle,
      'avatar_url': avatarUrl,
      'role': role,
      'completed_tasks': completedTasks,
      'total_tasks': totalTasks,
    };
  }
}

class SharedHabit {
  final String id;
  final String? groupId;
  final String title;
  final String? description;
  final String timeRange;
  final String? startTime;
  final String? endTime;
  final String? startDate;
  final String? endDate;
  final String myStatus;
  final String? myCompletedAt;
  final int completedCount;
  final int totalMembers;
  final bool isHighlighted;
  final bool isCompletedAll;
  final String? badgeText;

  const SharedHabit({
    required this.id,
    this.groupId,
    required this.title,
    this.description,
    required this.timeRange,
    this.startTime,
    this.endTime,
    this.startDate,
    this.endDate,
    this.myStatus = 'belum_selesai',
    this.myCompletedAt,
    this.completedCount = 0,
    this.totalMembers = 0,
    this.isHighlighted = false,
    this.isCompletedAll = false,
    this.badgeText,
  });

  bool get isMyDone => myStatus == 'tercapai';
  bool get isRecurring => endDate == null;

  factory SharedHabit.fromJson(Map<String, dynamic> json) {
    return SharedHabit(
      id: (json['id'] ?? '').toString(),
      groupId: json['group_id']?.toString(),
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      timeRange: (json['time_range'] ?? '').toString(),
      startTime: json['start_time']?.toString(),
      endTime: json['end_time']?.toString(),
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      myStatus: (json['my_status'] ?? 'belum_selesai').toString(),
      myCompletedAt: json['my_completed_at']?.toString(),
      completedCount: (json['completed_count'] as num?)?.toInt() ?? 0,
      totalMembers: (json['total_members'] as num?)?.toInt() ?? 0,
      isHighlighted: json['is_highlighted'] == true,
      isCompletedAll: json['is_completed_all'] == true,
      badgeText: json['badge_text']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'title': title,
      'description': description,
      'time_range': timeRange,
      'start_time': startTime,
      'end_time': endTime,
      'start_date': startDate,
      'end_date': endDate,
      'my_status': myStatus,
      'my_completed_at': myCompletedAt,
      'completed_count': completedCount,
      'total_members': totalMembers,
      'is_highlighted': isHighlighted,
      'is_completed_all': isCompletedAll,
      'badge_text': badgeText,
    };
  }
}

class SharingGroup {
  final String id;
  final String name;
  final int? createdBy;
  final String myRole;
  final int streakDays;
  final int totalMembers;
  final List<GroupMember> members;
  final List<SharedHabit> habits;

  SharingGroup({
    required this.id,
    required this.name,
    this.createdBy,
    this.myRole = 'owner',
    required this.streakDays,
    required this.totalMembers,
    required this.members,
    required this.habits,
  });

  bool get isOwner => myRole == 'owner';

  double get overallProgress {
    final totalDone = members.fold<int>(0, (sum, m) => sum + m.completedTasks);
    final totalAll = members.fold<int>(0, (sum, m) => sum + m.totalTasks);
    if (totalAll == 0) return 0;
    return totalDone / totalAll;
  }

  int get overallPercent => (overallProgress * 100).round();

  SharingGroup copyWith({
    String? name,
    int? streakDays,
    int? totalMembers,
    List<GroupMember>? members,
    List<SharedHabit>? habits,
  }) {
    return SharingGroup(
      id: id,
      name: name ?? this.name,
      createdBy: createdBy,
      myRole: myRole,
      streakDays: streakDays ?? this.streakDays,
      totalMembers: totalMembers ?? this.totalMembers,
      members: members ?? this.members,
      habits: habits ?? this.habits,
    );
  }

  factory SharingGroup.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['members'];
    final rawHabits = json['habits'];
    final rawCreatedBy = json['created_by'];

    return SharingGroup(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      createdBy: rawCreatedBy is int
          ? rawCreatedBy
          : (rawCreatedBy != null ? int.tryParse(rawCreatedBy.toString()) : null),
      myRole: (json['my_role'] ?? 'owner').toString(),
      streakDays: (json['streak_days'] as num?)?.toInt() ?? 0,
      totalMembers: (json['total_members'] as num?)?.toInt() ?? 1,
      members: rawMembers is List
          ? rawMembers
                .whereType<Map>()
                .map((e) => GroupMember.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : <GroupMember>[],
      habits: rawHabits is List
          ? rawHabits
                .whereType<Map>()
                .map((e) => SharedHabit.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : <SharedHabit>[],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'created_by': createdBy,
      'my_role': myRole,
      'streak_days': streakDays,
      'total_members': totalMembers,
      'members': members.map((m) => m.toJson()).toList(),
      'habits': habits.map((h) => h.toJson()).toList(),
    };
  }
}
