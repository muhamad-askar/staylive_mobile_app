import 'api_client.dart';

import 'package:staylive_mobile_app/core/services/user_api_service.dart';

class SharingService {
  final String apiBaseUrl;

  SharingService({String? apiBaseUrl})
    : apiBaseUrl = apiBaseUrl ?? UserApiService.baseUrl;
  final ApiClient _api = const ApiClient();

  Future<Map<String, dynamic>> _post(Map<String, dynamic> payload) async {
    final decoded = await _api.postJson('$apiBaseUrl/api.php', payload);
    return decoded;
  }

  bool _isOk(Map<String, dynamic> body) {
    return body['status'] == 'success';
  }

  ({bool success, String message, Map<String, dynamic>? group})
  _groupFailure() =>
      (success: false, message: 'Gagal terhubung ke server.', group: null);

  ({bool success, String message, String? mode}) _modeFailure() =>
      (success: false, message: 'Gagal terhubung ke server.', mode: null);

  ({
    bool success,
    String message,
    Map<String, dynamic>? group,
    int? streakDays,
    int? totalActiveDays,
  })
  _checkinFailure() => (
    success: false,
    message: 'Gagal terhubung ke server.',
    group: null,
    streakDays: null,
    totalActiveDays: null,
  );

  ({bool success, String message, int remindedCount}) _reminderFailure() =>
      (success: false, message: 'Gagal terhubung ke server.', remindedCount: 0);

  Future<List<Map<String, dynamic>>> getGroups({
    required int userId,
    String? selectedDate,
  }) async {
    final body = await _post({
      'action': 'get_sharing_groups',
      'user_id': userId,
      'selected_date': ?selectedDate,
    });
    if (!_isOk(body)) {
      throw Exception(body['message'] ?? 'Gagal mengambil data grup.');
    }
    final list = body['data'];
    if (list is List) {
      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return [];
  }

  Future<({bool success, String message, Map<String, dynamic>? group})>
  createGroup({
    required int userId,
    required String name,
    int? initialFriendId,
    String? selectedDate,
  }) async {
    try {
      final body = await _post({
        'action': 'create_sharing_group',
        'user_id': userId,
        'name': name,
        'initial_friend_id': ?initialFriendId,
        'selected_date': ?selectedDate,
      });
      final ok = _isOk(body);
      return (
        success: ok,
        message:
            (body['message'] ??
                    (ok ? 'Grup berhasil dibuat' : 'Gagal membuat grup.'))
                .toString(),
        group: ok && body['data'] is Map
            ? Map<String, dynamic>.from(body['data'] as Map)
            : null,
      );
    } catch (_) {
      return _groupFailure();
    }
  }

  Future<({bool success, String message, Map<String, dynamic>? group})>
  updateGroup({
    required int userId,
    required int groupId,
    required String name,
    String? selectedDate,
  }) async {
    try {
      final body = await _post({
        'action': 'update_sharing_group',
        'user_id': userId,
        'group_id': groupId,
        'name': name,
        'selected_date': ?selectedDate,
      });
      final ok = _isOk(body);
      return (
        success: ok,
        message:
            (body['message'] ??
                    (ok ? 'Grup diperbarui' : 'Gagal memperbarui grup.'))
                .toString(),
        group: ok && body['data'] is Map
            ? Map<String, dynamic>.from(body['data'] as Map)
            : null,
      );
    } catch (_) {
      return _groupFailure();
    }
  }

  Future<({bool success, String message, String? mode})> deleteOrLeaveGroup({
    required int userId,
    required int groupId,
  }) async {
    try {
      final body = await _post({
        'action': 'delete_sharing_group',
        'user_id': userId,
        'group_id': groupId,
      });
      final ok = _isOk(body);
      return (
        success: ok,
        message:
            (body['message'] ?? (ok ? 'Berhasil' : 'Gagal memproses grup.'))
                .toString(),
        mode: body['mode']?.toString(),
      );
    } catch (_) {
      return _modeFailure();
    }
  }

  Future<({bool success, String message, Map<String, dynamic>? group})>
  inviteMember({
    required int userId,
    required int groupId,
    required int friendId,
    String? selectedDate,
  }) async {
    try {
      final body = await _post({
        'action': 'invite_group_member',
        'user_id': userId,
        'group_id': groupId,
        'friend_id': friendId,
        'selected_date': ?selectedDate,
      });
      final ok = _isOk(body);
      return (
        success: ok,
        message:
            (body['message'] ??
                    (ok ? 'Teman diundang' : 'Gagal mengundang teman.'))
                .toString(),
        group: ok && body['data'] is Map
            ? Map<String, dynamic>.from(body['data'] as Map)
            : null,
      );
    } catch (_) {
      return _groupFailure();
    }
  }

  Future<({bool success, String message, Map<String, dynamic>? group})>
  removeMember({
    required int userId,
    required int groupId,
    required int memberId,
    String? selectedDate,
  }) async {
    try {
      final body = await _post({
        'action': 'remove_group_member',
        'user_id': userId,
        'group_id': groupId,
        'member_id': memberId,
        'selected_date': ?selectedDate,
      });
      final ok = _isOk(body);
      return (
        success: ok,
        message:
            (body['message'] ??
                    (ok ? 'Anggota dihapus' : 'Gagal menghapus anggota.'))
                .toString(),
        group: ok && body['data'] is Map
            ? Map<String, dynamic>.from(body['data'] as Map)
            : null,
      );
    } catch (_) {
      return _groupFailure();
    }
  }

  Future<({bool success, String message, Map<String, dynamic>? group})>
  addSharedHabit({
    required int userId,
    required int groupId,
    required String title,
    String? description,
    String? startTime,
    String? endTime,
    required String startDate,
    String? endDate,
    String? selectedDate,
  }) async {
    try {
      final body = await _post({
        'action': 'add_shared_habit',
        'user_id': userId,
        'group_id': groupId,
        'title': title,
        'description': description,
        'start_time': startTime,
        'end_time': endTime,
        'start_date': startDate,
        'end_date': endDate,
        'selected_date': ?selectedDate,
      });
      final ok = _isOk(body);
      return (
        success: ok,
        message:
            (body['message'] ??
                    (ok
                        ? 'Kebiasaan ditambahkan'
                        : 'Gagal menambah kebiasaan bersama.'))
                .toString(),
        group: ok && body['data'] is Map
            ? Map<String, dynamic>.from(body['data'] as Map)
            : null,
      );
    } catch (_) {
      return _groupFailure();
    }
  }

  Future<({bool success, String message, Map<String, dynamic>? group})>
  updateSharedHabit({
    required int userId,
    required int sharedHabitId,
    required String title,
    String? description,
    String? startTime,
    String? endTime,
    String? endDate,
    String? selectedDate,
  }) async {
    try {
      final body = await _post({
        'action': 'update_shared_habit',
        'user_id': userId,
        'shared_habit_id': sharedHabitId,
        'title': title,
        'description': description,
        'start_time': startTime,
        'end_time': endTime,
        'end_date': endDate,
        'selected_date': ?selectedDate,
      });
      final ok = _isOk(body);
      return (
        success: ok,
        message:
            (body['message'] ??
                    (ok
                        ? 'Kebiasaan diperbarui'
                        : 'Gagal memperbarui kebiasaan bersama.'))
                .toString(),
        group: ok && body['data'] is Map
            ? Map<String, dynamic>.from(body['data'] as Map)
            : null,
      );
    } catch (_) {
      return _groupFailure();
    }
  }

  Future<({bool success, String message, Map<String, dynamic>? group})>
  deleteSharedHabit({
    required int userId,
    required int sharedHabitId,
    required String selectedDate,
  }) async {
    try {
      final body = await _post({
        'action': 'delete_shared_habit',
        'user_id': userId,
        'shared_habit_id': sharedHabitId,
        'selected_date': selectedDate,
      });
      final ok = _isOk(body);
      return (
        success: ok,
        message:
            (body['message'] ??
                    (ok
                        ? 'Kebiasaan dihapus'
                        : 'Gagal menghapus kebiasaan bersama.'))
                .toString(),
        group: ok && body['data'] is Map
            ? Map<String, dynamic>.from(body['data'] as Map)
            : null,
      );
    } catch (_) {
      return _groupFailure();
    }
  }

  Future<
    ({
      bool success,
      String message,
      Map<String, dynamic>? group,
      int? streakDays,
      int? totalActiveDays,
    })
  >
  checkinSharedHabit({
    required int userId,
    required int sharedHabitId,
    required String logDate,
    required String status, // 'tercapai' | 'belum_selesai'
    String? completedAt,
  }) async {
    try {
      final body = await _post({
        'action': 'checkin_shared_habit',
        'user_id': userId,
        'shared_habit_id': sharedHabitId,
        'log_date': logDate,
        'status': status,
        'completed_at': ?completedAt,
      });
      final ok = _isOk(body);
      final stats = body['stats'];
      return (
        success: ok,
        message:
            (body['message'] ??
                    (ok
                        ? 'Check-in diperbarui'
                        : 'Gagal memperbarui check-in.'))
                .toString(),
        group: ok && body['data'] is Map
            ? Map<String, dynamic>.from(body['data'] as Map)
            : null,
        streakDays: stats is Map
            ? (stats['streak_days'] as num?)?.toInt()
            : null,
        totalActiveDays: stats is Map
            ? (stats['total_active_days'] as num?)?.toInt()
            : null,
      );
    } catch (_) {
      return _checkinFailure();
    }
  }

  Future<({bool success, String message, int remindedCount})>
  remindSharedHabit({
    required int userId,
    required int sharedHabitId,
    String? selectedDate,
  }) async {
    try {
      final body = await _post({
        'action': 'remind_shared_habit',
        'user_id': userId,
        'shared_habit_id': sharedHabitId,
        'selected_date': ?selectedDate,
      });
      final ok = _isOk(body);
      return (
        success: ok,
        message:
            (body['message'] ??
                    (ok ? 'Pengingat dikirim' : 'Gagal mengirim pengingat.'))
                .toString(),
        remindedCount: (body['reminded_count'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return _reminderFailure();
    }
  }
}
