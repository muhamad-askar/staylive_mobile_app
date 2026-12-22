import 'api_client.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';

class HabitService {
  static String get baseUrl => UserApiService.baseUrl;
  static final ApiClient _api = const ApiClient();

  static Future<Map<String, dynamic>> _post(
    Map<String, dynamic> payload,
  ) {
    return _api.postJson('$baseUrl/api.php', payload);
  }

  /// 1. Ambil daftar habit (personal + shared) beserta statistik streak
  static Future<
    ({
      List<Map<String, dynamic>> habits,
      int streakDays,
      int totalActiveDays,
    })
  >
  getHabitsWithStats({
    required int userId,
    required String selectedDate, // Format 'YYYY-MM-DD'
  }) async {
    final data = await _post({
      'action': 'get_habits',
      'user_id': userId,
      'selected_date': selectedDate,
    });
    if (data['status'] == 'success') {
      final stats = data['stats'];
      final streakDays = stats is Map
          ? (stats['streak_days'] as num?)?.toInt() ?? 0
          : 0;
      final totalActiveDays = stats is Map
          ? (stats['total_active_days'] as num?)?.toInt() ?? 0
          : 0;
      return (
        habits: List<Map<String, dynamic>>.from(
          (data['data'] as List?) ?? const [],
        ),
        streakDays: streakDays,
        totalActiveDays: totalActiveDays,
      );
    }
    return (
      habits: const <Map<String, dynamic>>[],
      streakDays: 0,
      totalActiveDays: 0,
    );
  }

  /// 1b. Ambil daftar habit berdasarkan tanggal terpilih
  static Future<List<Map<String, dynamic>>> getHabits({
    required int userId,
    required String selectedDate, // Format 'YYYY-MM-DD'
  }) async {
    final res = await getHabitsWithStats(
      userId: userId,
      selectedDate: selectedDate,
    );
    return res.habits;
  }

  /// 2. Tambah habit baru
  static Future<bool> addHabit({
    required int userId,
    required String title,
    String? description,
    String? startTime, // Format 'HH:mm:ss'
    String? endTime, // Format 'HH:mm:ss'
    required String startDate, // Format 'YYYY-MM-DD'
    String? endDate,
  }) async {
    final data = await _post({
      'action': 'add_habit',
      'user_id': userId,
      'title': title,
      'description': description,
      'start_time': startTime,
      'end_time': endTime,
      'start_date': startDate,
      'end_date': endDate,
    });
    if (data['status'] == 'success') {
      return true;
    }
    throw Exception(data['message'] ?? 'Gagal menambah habit.');
  }

  /// 3a. Toggle check-in: Tandai 'tercapai'
  static Future<bool> checkinTercapai({
    required int habitId,
    required int userId,
    required String logDate,
    required String completedAt, // Format 'HH:mm:ss'
  }) async {
    final data = await _post({
      'action': 'checkin_tercapai',
      'habit_id': habitId,
      'user_id': userId,
      'log_date': logDate,
      'completed_at': completedAt,
    });
    if (data['status'] == 'success') {
      return true;
    }
    throw Exception(data['message'] ?? 'Gagal menandai habit tercapai.');
  }

  /// 3b. Toggle check-in: Batalkan kembali ke 'belum_selesai'
  static Future<bool> checkinBatal({
    required int habitId,
    required int userId,
    required String logDate,
  }) async {
    final data = await _post({
      'action': 'checkin_batal',
      'habit_id': habitId,
      'user_id': userId,
      'log_date': logDate,
    });
    if (data['status'] == 'success') {
      return true;
    }
    throw Exception(data['message'] ?? 'Gagal membatalkan check-in habit.');
  }

  /// 4. Hapus / Terminate habit aman
  static Future<bool> deleteHabit({
    required int habitId,
    required int userId,
    required String selectedDate,
  }) async {
    final data = await _post({
      'action': 'delete_habit',
      'habit_id': habitId,
      'user_id': userId,
      'selected_date': selectedDate,
    });
    if (data['status'] == 'success') {
      return true;
    }
    throw Exception(data['message'] ?? 'Gagal menghapus habit.');
  }

  /// Edit habit yang sudah ada
  static Future<bool> editHabit({
    required int habitId,
    required int userId,
    required String title,
    String? description,
    String? startTime, // Format 'HH:mm:ss'
    String? endTime, // Format 'HH:mm:ss'
    String? endDate, // Format 'YYYY-MM-DD' atau null
    String? selectedDate, // Format 'YYYY-MM-DD'
  }) async {
    final data = await _post({
      'action': 'update_habit',
      'habit_id': habitId,
      'user_id': userId,
      'title': title,
      'description': description,
      'start_time': startTime,
      'end_time': endTime,
      'end_date': endDate,
      'selected_date': selectedDate,
    });
    if (data['status'] == 'success') {
      return true;
    }
    throw Exception(data['message'] ?? 'Gagal memperbarui habit.');
  }
}
