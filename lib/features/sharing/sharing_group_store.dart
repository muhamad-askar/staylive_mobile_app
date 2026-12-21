import 'package:flutter/foundation.dart';
import 'package:staylive_mobile_app/core/services/preferences_service.dart';
import 'package:staylive_mobile_app/features/sharing/models/sharing_models.dart';

export 'models/sharing_models.dart';

class SharingGroupStore extends ChangeNotifier {
  SharingGroupStore({PreferencesService? preferencesService})
    : _prefs = preferencesService;

  @visibleForTesting
  factory SharingGroupStore.forTest(PreferencesService preferencesService) {
    return SharingGroupStore(preferencesService: preferencesService);
  }

  final PreferencesService? _prefs;
  PreferencesService get _preferences => _prefs ?? PreferencesService.instance;

  String? pendingSelectedGroupId;

  String? consumePendingSelectedGroupId() {
    final id = pendingSelectedGroupId;
    pendingSelectedGroupId = null;
    return id;
  }

  static List<SharingGroup> _defaultGroups() => [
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

  final List<SharingGroup> _groups = _defaultGroups();

  void loadFromPreferences() {
    final saved = _preferences.getSharingGroups();
    if (saved == null) return;
    _groups
      ..clear()
      ..addAll(saved);
    notifyListeners();
  }

  Future<void> _persistGroups() {
    return _preferences.setSharingGroups(_groups);
  }

  List<SharingGroup> get groups => List.unmodifiable(_groups);

  SharingGroup? findById(String? id) {
    if (id == null) return null;
    for (final g in _groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  SharingGroup createGroup({required String name, GroupMember? initialInvite}) {
    final members = <GroupMember>[?initialInvite];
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
    _persistGroups();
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

    _groups[idx] = group.copyWith(
      totalMembers: group.totalMembers + 1,
      members: [...group.members, member],
    );
    notifyListeners();
    _persistGroups();
    return true;
  }

  void addHabit(String groupId, SharedHabit habit) {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx == -1) return;
    final group = _groups[idx];
    _groups[idx] = group.copyWith(habits: [habit, ...group.habits]);
    notifyListeners();
    _persistGroups();
  }
}
