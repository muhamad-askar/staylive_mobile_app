import 'package:flutter/foundation.dart';
import 'package:staylive_mobile_app/core/services/preferences_service.dart';
import 'package:staylive_mobile_app/core/services/sharing_service.dart';
import 'package:staylive_mobile_app/core/services/api_error.dart';
import 'package:staylive_mobile_app/features/sharing/models/sharing_models.dart';

export 'models/sharing_models.dart';

class SharingGroupStore extends ChangeNotifier {
  SharingGroupStore({
    PreferencesService? preferencesService,
    SharingService? sharingService,
  }) : _prefs = preferencesService,
       _sharingService = sharingService ?? SharingService();

  @visibleForTesting
  factory SharingGroupStore.forTest(
    PreferencesService preferencesService, {
    SharingService? sharingService,
  }) {
    return SharingGroupStore(
      preferencesService: preferencesService,
      sharingService: sharingService,
    );
  }

  final PreferencesService? _prefs;
  final SharingService _sharingService;
  PreferencesService get _preferences => _prefs ?? PreferencesService.instance;

  int? _currentUserId;
  bool _isLoading = false;
  String? _errorMessage;
  String? pendingSelectedGroupId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String? consumePendingSelectedGroupId() {
    final id = pendingSelectedGroupId;
    pendingSelectedGroupId = null;
    return id;
  }

  final List<SharingGroup> _groups = [];

  /// Menyelaraskan state saat user login/logout tanpa memanggil `notifyListeners`
  /// di dalam fase build `ProxyProvider`.
  void syncUser(int? userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    _errorMessage = null;
    _isLoading = false;
    pendingSelectedGroupId = null;
    _groups.clear();
  }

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

  void _upsertGroup(SharingGroup group) {
    final idx = _groups.indexWhere((g) => g.id == group.id);
    if (idx == -1) {
      _groups.insert(0, group);
    } else {
      _groups[idx] = group;
    }
    notifyListeners();
    _persistGroups();
  }

  List<SharingGroup> get groups => List.unmodifiable(_groups);

  SharingGroup? findById(String? id) {
    if (id == null) return null;
    for (final g in _groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  // ==========================================
  // OPERASI SINKRON (CACHE / TEST LOKAL)
  // ==========================================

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

  // ==========================================
  // OPERASI TERINTEGRASI BACKEND & DATABASE
  // ==========================================

  Future<String?> fetchGroups({int? userId, String? selectedDate}) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) return null;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawGroups = await _sharingService.getGroups(
        userId: targetUserId,
        selectedDate: selectedDate,
      );
      _groups
        ..clear()
        ..addAll(rawGroups.map(SharingGroup.fromJson));
      await _persistGroups();
      return null;
    } catch (e) {
      final saved = _preferences.getSharingGroups();
      if (saved != null) {
        _groups
          ..clear()
          ..addAll(saved);
        _errorMessage = e is ApiException
            ? '${e.message} Data grup tersimpan ditampilkan.'
            : 'Tidak dapat memperbarui grup. Data tersimpan ditampilkan.';
      } else {
        _errorMessage = e is ApiException
            ? e.message
            : 'Gagal memuat grup berbagi: $e';
      }
      notifyListeners();
      return _errorMessage;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<({bool success, String message, SharingGroup? group})>
  createGroupRemote({
    required String name,
    int? initialFriendId,
    int? userId,
    String? selectedDate,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) {
      return (
        success: false,
        message: 'Sesi pengguna tidak ditemukan.',
        group: null,
      );
    }

    final res = await _sharingService.createGroup(
      userId: targetUserId,
      name: name.trim(),
      initialFriendId: initialFriendId,
      selectedDate: selectedDate,
    );

    if (res.success && res.group != null) {
      final created = SharingGroup.fromJson(res.group!);
      _upsertGroup(created);
      return (success: true, message: res.message, group: created);
    }

    return (success: false, message: res.message, group: null);
  }

  Future<({bool success, String message})> updateGroupRemote({
    required int groupId,
    required String name,
    int? userId,
    String? selectedDate,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) {
      return (success: false, message: 'Sesi pengguna tidak ditemukan.');
    }

    final res = await _sharingService.updateGroup(
      userId: targetUserId,
      groupId: groupId,
      name: name.trim(),
      selectedDate: selectedDate,
    );
    if (res.success && res.group != null) {
      _upsertGroup(SharingGroup.fromJson(res.group!));
    }
    return (success: res.success, message: res.message);
  }

  Future<({bool success, String message})> deleteOrLeaveGroupRemote({
    required int groupId,
    int? userId,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) {
      return (success: false, message: 'Sesi pengguna tidak ditemukan.');
    }

    final res = await _sharingService.deleteOrLeaveGroup(
      userId: targetUserId,
      groupId: groupId,
    );
    if (res.success) {
      _groups.removeWhere((g) => g.id == groupId.toString());
      notifyListeners();
      _persistGroups();
    }
    return (success: res.success, message: res.message);
  }

  Future<({bool success, String message})> inviteMemberRemote({
    required int groupId,
    required int friendId,
    int? userId,
    String? selectedDate,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) {
      return (success: false, message: 'Sesi pengguna tidak ditemukan.');
    }

    final res = await _sharingService.inviteMember(
      userId: targetUserId,
      groupId: groupId,
      friendId: friendId,
      selectedDate: selectedDate,
    );
    if (res.success && res.group != null) {
      _upsertGroup(SharingGroup.fromJson(res.group!));
    }
    return (success: res.success, message: res.message);
  }

  Future<({bool success, String message})> addSharedHabitRemote({
    required int groupId,
    required String title,
    String? description,
    String? startTime,
    String? endTime,
    required String startDate,
    String? endDate,
    int? userId,
    String? selectedDate,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) {
      return (success: false, message: 'Sesi pengguna tidak ditemukan.');
    }

    final res = await _sharingService.addSharedHabit(
      userId: targetUserId,
      groupId: groupId,
      title: title,
      description: description,
      startTime: startTime,
      endTime: endTime,
      startDate: startDate,
      endDate: endDate,
      selectedDate: selectedDate,
    );
    if (res.success && res.group != null) {
      _upsertGroup(SharingGroup.fromJson(res.group!));
    }
    return (success: res.success, message: res.message);
  }

  Future<({bool success, String message})> updateSharedHabitRemote({
    required int sharedHabitId,
    required String title,
    String? description,
    String? startTime,
    String? endTime,
    String? endDate,
    int? userId,
    String? selectedDate,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) {
      return (success: false, message: 'Sesi pengguna tidak ditemukan.');
    }

    final res = await _sharingService.updateSharedHabit(
      userId: targetUserId,
      sharedHabitId: sharedHabitId,
      title: title,
      description: description,
      startTime: startTime,
      endTime: endTime,
      endDate: endDate,
      selectedDate: selectedDate,
    );
    if (res.success && res.group != null) {
      _upsertGroup(SharingGroup.fromJson(res.group!));
    }
    return (success: res.success, message: res.message);
  }

  Future<({bool success, String message})> deleteSharedHabitRemote({
    required int sharedHabitId,
    required String selectedDate,
    int? userId,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) {
      return (success: false, message: 'Sesi pengguna tidak ditemukan.');
    }

    final res = await _sharingService.deleteSharedHabit(
      userId: targetUserId,
      sharedHabitId: sharedHabitId,
      selectedDate: selectedDate,
    );
    if (res.success && res.group != null) {
      _upsertGroup(SharingGroup.fromJson(res.group!));
    }
    return (success: res.success, message: res.message);
  }

  Future<
    ({bool success, String message, int? streakDays, int? totalActiveDays})
  >
  toggleSharedHabitCheckin({
    required SharedHabit habit,
    required String logDate,
    String? completedAt,
    int? userId,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    final sharedHabitId = int.tryParse(habit.id);
    if (targetUserId == null || sharedHabitId == null) {
      return (
        success: false,
        message: 'Data kebiasaan bersama tidak valid.',
        streakDays: null,
        totalActiveDays: null,
      );
    }

    final nextStatus = habit.isMyDone ? 'belum_selesai' : 'tercapai';
    final res = await _sharingService.checkinSharedHabit(
      userId: targetUserId,
      sharedHabitId: sharedHabitId,
      logDate: logDate,
      status: nextStatus,
      completedAt: nextStatus == 'tercapai' ? completedAt : null,
    );

    if (res.success && res.group != null) {
      _upsertGroup(SharingGroup.fromJson(res.group!));
    }
    return (
      success: res.success,
      message: res.message,
      streakDays: res.streakDays,
      totalActiveDays: res.totalActiveDays,
    );
  }

  Future<({bool success, String message, int remindedCount})>
  remindSharedHabit({
    required int sharedHabitId,
    int? userId,
    String? selectedDate,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) {
      return (
        success: false,
        message: 'Sesi pengguna tidak ditemukan.',
        remindedCount: 0,
      );
    }
    return _sharingService.remindSharedHabit(
      userId: targetUserId,
      sharedHabitId: sharedHabitId,
      selectedDate: selectedDate,
    );
  }
}
