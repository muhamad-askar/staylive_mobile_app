class GroupMember {
  final String id;
  final String name;
  final String handle;
  final String? avatarUrl;
  final int completedTasks;
  final int totalTasks;

  const GroupMember({
    required this.id,
    required this.name,
    required this.handle,
    this.avatarUrl,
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
      'completed_tasks': completedTasks,
      'total_tasks': totalTasks,
    };
  }
}

class SharedHabit {
  final String id;
  final String title;
  final String timeRange;
  final bool isHighlighted;
  final bool isCompletedAll;
  final String? badgeText;

  const SharedHabit({
    required this.id,
    required this.title,
    required this.timeRange,
    this.isHighlighted = false,
    this.isCompletedAll = false,
    this.badgeText,
  });

  factory SharedHabit.fromJson(Map<String, dynamic> json) {
    return SharedHabit(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      timeRange: (json['time_range'] ?? '').toString(),
      isHighlighted: json['is_highlighted'] == true,
      isCompletedAll: json['is_completed_all'] == true,
      badgeText: json['badge_text']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'time_range': timeRange,
      'is_highlighted': isHighlighted,
      'is_completed_all': isCompletedAll,
      'badge_text': badgeText,
    };
  }
}

class SharingGroup {
  final String id;
  final String name;
  final int streakDays;
  final int totalMembers;
  final List<GroupMember> members;
  final List<SharedHabit> habits;

  SharingGroup({
    required this.id,
    required this.name,
    required this.streakDays,
    required this.totalMembers,
    required this.members,
    required this.habits,
  });

  double get overallProgress {
    final totalDone = members.fold<int>(0, (sum, m) => sum + m.completedTasks);
    final totalAll = members.fold<int>(0, (sum, m) => sum + m.totalTasks);
    if (totalAll == 0) return 0;
    return totalDone / totalAll;
  }

  int get overallPercent => (overallProgress * 100).round();

  SharingGroup copyWith({
    int? streakDays,
    int? totalMembers,
    List<GroupMember>? members,
    List<SharedHabit>? habits,
  }) {
    return SharingGroup(
      id: id,
      name: name,
      streakDays: streakDays ?? this.streakDays,
      totalMembers: totalMembers ?? this.totalMembers,
      members: members ?? this.members,
      habits: habits ?? this.habits,
    );
  }

  factory SharingGroup.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['members'];
    final rawHabits = json['habits'];

    return SharingGroup(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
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
      'streak_days': streakDays,
      'total_members': totalMembers,
      'members': members.map((m) => m.toJson()).toList(),
      'habits': habits.map((h) => h.toJson()).toList(),
    };
  }
}
