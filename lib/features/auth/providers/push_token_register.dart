import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../core/services/user_api_service.dart';

class PushTokenRegistrar {
  final FirebaseMessaging _messaging;
  final UserApiService _apiService;
  StreamSubscription<String>? _registeredSub;

  PushTokenRegistrar({required this._apiService, FirebaseMessaging? messaging})
    : _messaging = messaging ?? FirebaseMessaging.instance;

  Future<void> _syncToken(int? userId, String? token) async {
    if (userId == null || userId <= 0 || token == null || token.isEmpty) {
      return;
    }

    final ok = await _apiService.updateFcmToken(
      userId: userId,
      fcmToken: token,
    );
    if (!ok) {
      debugPrint('FCM SYNC FAILED: gagal menyimpan token ke backend.');
    }
  }

  Future<void> registerForUser(int? Function() getUserId) async {
    final userId = getUserId();
    if (userId == null || userId <= 0) return;

    try {
      await _messaging.requestPermission(alert: true, badge: true, sound: true);
      await cancel();

      _registeredSub = _messaging.onRegistered.listen(
        (token) => _syncToken(getUserId() ?? userId, token),
        onError: (err) => debugPrint('FCM ON_REGISTERED ERROR: $err'),
      );

      await _messaging.register();
    } catch (e, st) {
      debugPrint('FCM REGISTER ERROR: $e');
      debugPrint('$st');
    }
  }

  Future<void> cancel() async {
    await _registeredSub?.cancel();
    _registeredSub = null;
  }
}
