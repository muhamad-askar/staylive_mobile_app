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
}
