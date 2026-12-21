import 'package:flutter/foundation.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';
import 'package:staylive_mobile_app/features/notification/models/app_notification_item.dart';

class NotificationProvider with ChangeNotifier {
  final UserApiService _userApi;

  int? _currentUserId;
  List<AppNotificationItem> _notifications = [];
  bool _isLoading = false;

  NotificationProvider({UserApiService? userApi})
    : _userApi = userApi ?? UserApiService();

  List<AppNotificationItem> get notifications =>
      List.unmodifiable(_notifications);
  bool get isLoading => _isLoading;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// Menyelaraskan state saat user login/logout tanpa memanggil `notifyListeners`
  /// di dalam fase build `ProxyProvider`.
  void syncUser(int? userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    if (userId == null) {
      _notifications = [];
      _isLoading = false;
    }
  }

  Future<void> fetchNotifications([int? userId]) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final rawData = await _userApi.getNotifications(targetUserId);
      _notifications = rawData
          .map<AppNotificationItem>(
            (item) => AppNotificationItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (_) {
      // Abaikan error fetch awal
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAllRead([int? userId]) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) return;

    await _userApi.markNotificationsRead(userId: targetUserId);
  }

  Future<Map<String, dynamic>> respondToRequest({
    required AppNotificationItem item,
    required String actionLabel,
    int? userId,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null || item.requestId == null) {
      return {
        'success': false,
        'message': 'Data permintaan pertemanan tidak valid.',
      };
    }

    final decision = actionLabel == 'Diterima' ? 'accept' : 'reject';
    final res = await _userApi.respondFriendRequest(
      userId: targetUserId,
      requestId: item.requestId!,
      decision: decision,
    );

    if (res['success'] == true) {
      item.decisionStatus = actionLabel;
      notifyListeners();
    }

    return res;
  }

  void clear() {
    _currentUserId = null;
    _notifications = [];
    _isLoading = false;
    notifyListeners();
  }
}
