import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/user_model.dart';

class UserApiService {
  static const String baseUrl = 'http://192.168.1.8/backend_staylive';
  final String apiBaseUrl;

  UserApiService({this.apiBaseUrl = baseUrl});

  /// Memanggil action 'sync_user' pada backend
  Future<UserModel> syncUser(
    UserModel currentUser, {
    String? fallbackName,
  }) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/api.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'action': 'sync_user',
        'firebase_uid': currentUser.firebaseUid,
        'email': currentUser.email,
        'name': fallbackName ?? currentUser.name,
        'avatar_url': currentUser.avatarUrl,
        'auth_provider': currentUser.authProvider,
      }),
    );

    final Map<String, dynamic> body = jsonDecode(response.body);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['status'] != 'success') {
      throw Exception(body['message'] ?? 'Gagal sinkronisasi user ke server.');
    }

    final Map<String, dynamic>? data = body['data'];
    if (data == null) throw Exception('Data user dari server kosong.');

    final rawId = data['id'];
    final parsedId = rawId is int
        ? rawId
        : (rawId != null ? int.tryParse(rawId.toString()) : null);

    return UserModel(
      id: parsedId ?? currentUser.id,
      firebaseUid: (data['firebase_uid'] ?? currentUser.firebaseUid).toString(),
      publicUserCode: data['public_user_code']?.toString(),
      email: (data['email'] ?? currentUser.email).toString(),
      name: (data['name'] ?? currentUser.name).toString(),
      avatarUrl: data['avatar_url']?.toString() ?? currentUser.avatarUrl,
      birthDate: data['birth_date']?.toString(),
      authProvider: (data['auth_provider'] ?? currentUser.authProvider)
          .toString(),
      createdAt: data['created_at']?.toString() ?? currentUser.createdAt,
    );
  }

  /// Memanggil action 'update_profile' pada backend
  Future<bool> updateProfile({
    required String firebaseUid,
    required String name,
    String? birthDate,
  }) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/api.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'action': 'update_profile',
        'firebase_uid': firebaseUid,
        'name': name,
        'birth_date': birthDate,
      }),
    );

    final Map<String, dynamic> body = jsonDecode(response.body);
    return response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body['status'] == 'success';
  }

  /// Memanggil action 'update_fcm_token' pada backend
  Future<bool> updateFcmToken({
    required int userId,
    required String fcmToken,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'update_fcm_token',
          'user_id': userId,
          'fcm_token': fcmToken,
        }),
      );

      final Map<String, dynamic> body = jsonDecode(response.body);
      return response.statusCode >= 200 &&
          response.statusCode < 300 &&
          body['status'] == 'success';
    } catch (_) {
      return false;
    }
  }

  /// Statistik pencapaian nyata (total hari aktif & streak aktif)
  Future<({int totalActiveDays, int streakDays})?> getUserStats(
    int userId,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'get_user_stats', 'user_id': userId}),
      );
      final body = jsonDecode(response.body);
      if (response.statusCode == 200 && body['status'] == 'success') {
        final data = body['data'];
        if (data is Map) {
          return (
            totalActiveDays: (data['total_active_days'] as num?)?.toInt() ?? 0,
            streakDays: (data['streak_days'] as num?)?.toInt() ?? 0,
          );
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Ambil pengaturan user dari backend
  Future<Map<String, dynamic>?> getSettings(int userId) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'get_settings', 'user_id': userId}),
      );
      final body = jsonDecode(response.body);
      if (response.statusCode == 200 &&
          body['status'] == 'success' &&
          body['data'] is Map) {
        return Map<String, dynamic>.from(body['data'] as Map);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Simpan pengaturan user ke backend
  Future<bool> updateSettings({
    required int userId,
    String? dndSchedule,
    Map<String, bool>? privacyChecks,
    String? languageCode,
    String? languageLabel,
  }) async {
    try {
      final payload = <String, dynamic>{
        'action': 'update_settings',
        'user_id': userId,
      };
      if (dndSchedule != null) payload['dnd_schedule'] = dndSchedule;
      if (privacyChecks != null) payload['privacy_checks'] = privacyChecks;
      if (languageCode != null) payload['language_code'] = languageCode;
      if (languageLabel != null) payload['language_label'] = languageLabel;

      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
      final body = jsonDecode(response.body);
      return response.statusCode == 200 && body['status'] == 'success';
    } catch (_) {
      return false;
    }
  }

  // ==========================================
  // FITUR PERTEMANAN & NOTIFIKASI (FRIENDLIST)
  // ==========================================

  Future<Map<String, dynamic>> sendFriendRequest({
    required int requesterId,
    required String targetUserCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'send_friend_request',
          'requester_id': requesterId,
          'target_user_code': targetUserCode,
        }),
      );
      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 && body['status'] == 'success',
        'message': body['message'] ?? 'Gagal mengirim permintaan pertemanan.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server.'};
    }
  }

  Future<List<dynamic>> getNotifications(int userId) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'get_notifications', 'user_id': userId}),
      );
      final body = jsonDecode(response.body);
      if (response.statusCode == 200 && body['status'] == 'success') {
        return List<dynamic>.from((body['data'] as List?) ?? []);
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<bool> markNotificationsRead({
    required int userId,
    int? notificationId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'mark_notifications_read',
          'user_id': userId,
          'notification_id': ?notificationId,
        }),
      );
      final body = jsonDecode(response.body);
      return response.statusCode == 200 && body['status'] == 'success';
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> respondFriendRequest({
    required int userId,
    required int requestId,
    required String decision,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'respond_friend_request',
          'user_id': userId,
          'request_id': requestId,
          'decision': decision,
        }),
      );
      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 && body['status'] == 'success',
        'message': body['message'] ?? 'Gagal memproses permintaan.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server.'};
    }
  }

  Future<List<dynamic>> getFriends(int userId) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'get_friends', 'user_id': userId}),
      );
      final body = jsonDecode(response.body);
      if (response.statusCode == 200 && body['status'] == 'success') {
        return List<dynamic>.from((body['data'] as List?) ?? []);
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> waveFriend({
    required int senderId,
    required int receiverId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'wave_friend',
          'sender_id': senderId,
          'receiver_id': receiverId,
        }),
      );
      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 && body['status'] == 'success',
        'message': body['message'] ?? 'Gagal mengirim sapaan.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server.'};
    }
  }

  Future<Map<String, dynamic>> removeFriend({
    required int userId,
    required int friendId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'remove_friend',
          'user_id': userId,
          'friend_id': friendId,
        }),
      );
      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 && body['status'] == 'success',
        'message': body['message'] ?? 'Gagal menghapus teman.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server.'};
    }
  }
}
