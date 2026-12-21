import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:staylive_mobile_app/core/services/habit_service.dart';
import 'package:staylive_mobile_app/features/habit/models/habit_item.dart';

class HabitProvider with ChangeNotifier {
  int? _currentUserId;
  DateTime _selectedDay = DateTime.now();
  List<HabitItem> _habits = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _streakDays = 6;

  DateTime get selectedDay => _selectedDay;
  List<HabitItem> get habits => List.unmodifiable(_habits);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get streakDays => _streakDays;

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

  Future<String?> fetchHabits([int? userId]) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) return null;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawData = await HabitService.getHabits(
        userId: targetUserId,
        selectedDate: formattedSelectedDate,
      );
      _habits = rawData.map(HabitItem.fromJson).toList();
      return null;
    } catch (e) {
      _errorMessage = 'Gagal memuat habit: $e';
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

  void clear() {
    _currentUserId = null;
    _habits = [];
    _errorMessage = null;
    _isLoading = false;
    _selectedDay = DateTime.now();
    notifyListeners();
  }
}
