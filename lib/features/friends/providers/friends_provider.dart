import 'package:flutter/foundation.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';
import 'package:staylive_mobile_app/core/services/preferences_service.dart';
import 'package:staylive_mobile_app/core/services/api_error.dart';
import 'package:staylive_mobile_app/features/friends/models/friend_entry.dart';

class FriendsProvider with ChangeNotifier {
  final UserApiService _userApi;
  final PreferencesService _preferences;

  int? _currentUserId;
  List<FriendEntry> _friends = [];
  List<dynamic> _rawFriends = [];
  bool _isLoading = false;
  String? _errorMessage;

  FriendsProvider({UserApiService? userApi, PreferencesService? preferences})
    : _userApi = userApi ?? UserApiService(),
      _preferences = preferences ?? PreferencesService.instance;

  List<FriendEntry> get friends => List.unmodifiable(_friends);
  List<dynamic> get rawFriends => List.unmodifiable(_rawFriends);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Menyelaraskan state saat user login/logout tanpa memanggil `notifyListeners`
  /// di dalam fase build `ProxyProvider`.
  void syncUser(int? userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    if (userId == null) {
      _friends = [];
      _rawFriends = [];
      _isLoading = false;
      _errorMessage = null;
    }
  }

  Future<void> fetchFriends([int? userId]) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawData = await _userApi.getFriends(targetUserId);
      _rawFriends = rawData;
      _friends = rawData
          .map<FriendEntry>(
            (entry) =>
                FriendEntry.fromJson(Map<String, dynamic>.from(entry as Map)),
          )
          .toList();
      await _preferences.setCachedFriends(targetUserId, rawData);
    } catch (e) {
      _errorMessage = e is ApiException
          ? e.message
          : 'Gagal memuat daftar teman.';
      final cached = _preferences.getCachedFriends(targetUserId);
      if (cached != null) {
        _rawFriends = cached;
        _friends = cached
            .map<FriendEntry>(
              (entry) =>
                  FriendEntry.fromJson(Map<String, dynamic>.from(entry as Map)),
            )
            .toList();
        if (e is ApiException) {
          _errorMessage = '${e.message} Data tersimpan ditampilkan.';
        } else {
          _errorMessage =
              'Gagal memuat data terbaru. Data tersimpan ditampilkan.';
        }
        debugPrint(
          e is ApiException
              ? '${e.message} Menampilkan daftar teman tersimpan.'
              : 'Menampilkan daftar teman tersimpan.',
        );
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> waveFriend({
    required int receiverId,
    int? senderId,
  }) async {
    final targetSenderId = senderId ?? _currentUserId;
    if (targetSenderId == null) {
      return {'success': false, 'message': 'Sesi pengguna tidak ditemukan.'};
    }

    return _userApi.waveFriend(
      senderId: targetSenderId,
      receiverId: receiverId,
    );
  }

  Future<Map<String, dynamic>> removeFriend({
    required int friendId,
    int? userId,
  }) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) {
      return {'success': false, 'message': 'Sesi pengguna tidak ditemukan.'};
    }

    final res = await _userApi.removeFriend(
      userId: targetUserId,
      friendId: friendId,
    );

    if (res['success'] == true) {
      final friendIdStr = friendId.toString();
      _friends.removeWhere((item) => item.id == friendIdStr);
      _rawFriends.removeWhere((item) {
        if (item is Map) {
          final idVal = item['id'] ?? item['friend_id'];
          return idVal?.toString() == friendIdStr;
        }
        return false;
      });
      notifyListeners();
    }

    return res;
  }

  void clear() {
    _currentUserId = null;
    _friends = [];
    _rawFriends = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
