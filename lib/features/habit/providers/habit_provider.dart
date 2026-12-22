import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:staylive_mobile_app/core/services/habit_service.dart';
import 'package:staylive_mobile_app/core/services/sharing_service.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';
import 'package:staylive_mobile_app/core/services/preferences_service.dart';
import 'package:staylive_mobile_app/core/services/api_error.dart';
import 'package:staylive_mobile_app/features/habit/models/habit_item.dart';

class HabitProvider with ChangeNotifier {
  final SharingService _sharingService;
  final UserApiService _userApi;
  final PreferencesService _preferences;

  int? _currentUserId;
  DateTime _selectedDay = DateTime.now();
  List<HabitItem> _habits = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _streakDays = 0;
  int _totalActiveDays = 0;

  HabitProvider({
    SharingService? sharingService,
    UserApiService? userApi,
    PreferencesService? preferences,
  })
    : _sharingService = sharingService ?? SharingService(),
      _userApi = userApi ?? UserApiService(),
      _preferences = preferences ?? PreferencesService.instance;

  DateTime get selectedDay => _selectedDay;
  List<HabitItem> get habits => List.unmodifiable(_habits);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get streakDays => _streakDays;
  int get totalActiveDays => _totalActiveDays;

  String get formattedSelectedDate => HabitItem.formatYmd(_selectedDay);
  bool get isPastDate => HabitItem.isPast(_selectedDay);
  bool get isFutureDate => HabitItem.isFuture(_selectedDay);

  int get completedCount =>
      _habits.where((h) => h.status == HabitStatus.tercapai).length;
  double get progressValue =>
      _habits.isEmpty ? 0 : completedCount / _habits.length;
  int get progressPercent => (progressValue * 100).round();

  /// Menyelaraskan state saat user login/logout tanpa memanggil `notifyListeners`
  /// di dalam fase build `ProxyProvider`.
  void syncUser(int? userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    if (userId == null) {
      _habits = [];
      _errorMessage = null;
      _isLoading = false;
      _streakDays = 0;
      _totalActiveDays = 0;
      _selectedDay = DateTime.now();
    }
  }

  Future<void> selectDay(DateTime newDate, {int? userId}) async {
    _selectedDay = newDate;
    notifyListeners();
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId != null) {
      await fetchHabits(targetUserId);
    }
  }

  Future<void> fetchUserStats([int? userId]) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) return;

    final stats = await _userApi.getUserStats(targetUserId);
    if (stats != null) {
      _streakDays = stats.streakDays;
      _totalActiveDays = stats.totalActiveDays;
      notifyListeners();
    }
  }

  Future<String?> fetchHabits([int? userId]) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) return null;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await HabitService.getHabitsWithStats(
        userId: targetUserId,
        selectedDate: formattedSelectedDate,
      );
      _habits = result.habits.map(HabitItem.fromJson).toList();
      _streakDays = result.streakDays;
      _totalActiveDays = result.totalActiveDays;
      await _preferences.setCachedHabits(
        targetUserId,
        formattedSelectedDate,
        result.habits,
      );
      return null;
    } catch (e) {
      final cached = _preferences.getCachedHabits(
        targetUserId,
        formattedSelectedDate,
      );
      if (cached != null) {
        _habits = cached.map(HabitItem.fromJson).toList();
        _errorMessage = e is ApiException
            ? '${e.message} Data tersimpan ditampilkan.'
            : 'Tidak dapat memperbarui data. Data tersimpan ditampilkan.';
      } else {
        _errorMessage = e is ApiException
            ? e.message
            : 'Gagal memuat habit: $e';
      }
      return _errorMessage;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> toggleHabitStatus({
    required HabitItem item,
    int? userId,
  }) async {
    if (isPastDate || isFutureDate) return null;

    final targetUserId = userId ?? _currentUserId;
    final habitId = int.tryParse(item.id);
    if (targetUserId == null || habitId == null) return null;

    final isCurrentlyDone = item.status == HabitStatus.tercapai;

    try {
      if (item.isShared) {
        final timeStr = DateFormat('HH:mm:ss').format(DateTime.now());
        final res = await _sharingService.checkinSharedHabit(
          userId: targetUserId,
          sharedHabitId: habitId,
          logDate: formattedSelectedDate,
          status: isCurrentlyDone ? 'belum_selesai' : 'tercapai',
          completedAt: isCurrentlyDone ? null : timeStr,
        );
        if (!res.success) return res.message;
        return await fetchHabits(targetUserId);
      }

      final bool success;
      if (!isCurrentlyDone) {
        final timeStr = DateFormat('HH:mm:ss').format(DateTime.now());
        success = await HabitService.checkinTercapai(
          habitId: habitId,
          userId: targetUserId,
          logDate: formattedSelectedDate,
          completedAt: timeStr,
        );
      } else {
        success = await HabitService.checkinBatal(
          habitId: habitId,
          userId: targetUserId,
          logDate: formattedSelectedDate,
        );
      }

      if (success) {
        return await fetchHabits(targetUserId);
      }
      return 'Gagal memperbarui status check-in.';
    } catch (e) {
      return e.toString();
    }
  }

  void setStreakDays(int value) {
    if (_streakDays == value) return;
    _streakDays = value;
    notifyListeners();
  }

  void applyStats({required int streakDays, required int totalActiveDays}) {
    if (_streakDays == streakDays && _totalActiveDays == totalActiveDays) {
      return;
    }
    _streakDays = streakDays;
    _totalActiveDays = totalActiveDays;
    notifyListeners();
  }

  void clear() {
    _currentUserId = null;
    _habits = [];
    _errorMessage = null;
    _isLoading = false;
    _streakDays = 0;
    _totalActiveDays = 0;
    _selectedDay = DateTime.now();
    notifyListeners();
  }
}
