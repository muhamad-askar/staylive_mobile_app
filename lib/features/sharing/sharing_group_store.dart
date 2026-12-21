import 'package:flutter/foundation.dart';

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
}

class SharingGroupStore extends ChangeNotifier {
  SharingGroupStore._();
  static final SharingGroupStore instance = SharingGroupStore._();

  String? pendingSelectedGroupId;

  final List<SharingGroup> _groups = [
    SharingGroup(
      id: 'besok-aja',
      name: 'BesokAja',
      streakDays: 6,
      totalMembers: 4,
      members: [
        const GroupMember(
          id: 'm-1',
          name: 'Nadia Putri',
          handle: '@nadiaputri',
          avatarUrl: null,
          completedTasks: 2,
          totalTasks: 3,
        ),
        const GroupMember(
          id: 'm-2',
          name: 'Arif Wibowo',
          handle: '@arif_w',
          avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&q=80',
          completedTasks: 3,
          totalTasks: 3,
        ),
        const GroupMember(
          id: 'm-3',
          name: 'Siti Rahma',
          handle: '@sitirahma',
          avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&q=80',
          completedTasks: 1,
          totalTasks: 3,
        ),
      ],
      habits: [
        const SharedHabit(
          id: '1',
          title: 'Minum Air Putih',
          timeRange: '12:30 - 12:35 WIB',
          isHighlighted: true,
        ),
        const SharedHabit(
          id: '2',
          title: 'Jalan Sore',
          timeRange: '15:30 - 16:00 WIB',
        ),
        const SharedHabit(
          id: '3',
          title: 'Jalan Pagi',
          timeRange: '07:00 - 07:15 WIB',
          isCompletedAll: true,
          badgeText: '100% Tercapai',
        ),
      ],
    ),
  ];

  List<SharingGroup> get groups => List.unmodifiable(_groups);

  SharingGroup? findById(String? id) {
    if (id == null) return null;
    for (final g in _groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  SharingGroup createGroup({required String name, GroupMember? initialInvite}) {
    final members = <GroupMember>[if (initialInvite != null) initialInvite];
    final group = SharingGroup(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      streakDays: 0,
      totalMembers: members.length + 1,
      members: members,
      habits: [],
    );
    _groups.insert(0, group);
    notifyListeners();
    return group;
  }

  bool inviteMember({required String groupId, required GroupMember member}) {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx == -1) return false;

    final group = _groups[idx];
    final alreadyIn = group.members.any(
      (m) =>
          m.id == member.id ||
          (m.handle.isNotEmpty && m.handle == member.handle),
    );
    if (alreadyIn) return false;

    group.members.add(member);
    _groups[idx] = SharingGroup(
      id: group.id,
      name: group.name,
      streakDays: group.streakDays,
      totalMembers: group.totalMembers + 1,
      members: group.members,
      habits: group.habits,
    );
    notifyListeners();
    return true;
  }

  void addHabit(String groupId, SharedHabit habit) {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx == -1) return;
    _groups[idx].habits.insert(0, habit);
    notifyListeners();
  }
}
