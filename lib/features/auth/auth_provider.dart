import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../models/user_model.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/user_api_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  final UserApiService _apiService;
  final FirebaseMessaging _messaging;

  UserModel? _user;
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription<String>? _registeredSub;

  AuthProvider({
    AuthService? authService,
    UserApiService? apiService,
    FirebaseMessaging? messaging,
  }) : _authService = authService ?? AuthService(),
       _apiService = apiService ?? UserApiService(),
       _messaging = messaging ?? FirebaseMessaging.instance {
    _checkCurrentUser();
  }

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get errorMessage => _errorMessage;

  Future<void> _syncInstallationIdToBackend(
    int? userId,
    String? installationId,
  ) async {
    if (userId == null || userId <= 0) return;
    if (installationId == null || installationId.isEmpty) return;

    final ok = await _apiService.updateFcmToken(
      userId: userId,
      fcmToken: installationId,
    );
    if (!ok) {
      debugPrint('FCM SYNC FAILED: gagal menyimpan token ke backend.');
    }
  }

  Future<void> _registerPushTarget(int? userId) async {
    if (userId == null || userId <= 0) return;

    try {
      await _messaging.requestPermission(alert: true, badge: true, sound: true);

      await _registeredSub?.cancel();
      _registeredSub = _messaging.onRegistered.listen(
        (installationId) {
          _syncInstallationIdToBackend(_user?.id ?? userId, installationId);
        },
        onError: (err) {
          debugPrint('FCM ON_REGISTERED ERROR: $err');
        },
      );

      await _messaging.register();
    } catch (e, st) {
      debugPrint('FCM REGISTER ERROR: $e');
      debugPrint('$st');
    }
  }

  Future<void> _checkCurrentUser() async {
    try {
      final firebaseUser = _authService.currentFirebaseUser;
      if (firebaseUser != null) {
        final fallbackName = firebaseUser.displayName ?? 'Pengguna StayLive';
        final initialUser = UserModel(
          firebaseUid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: fallbackName,
          avatarUrl: firebaseUser.photoURL,
          authProvider: 'google',
        );

        _user = await _apiService.syncUser(
          initialUser,
          fallbackName: fallbackName,
        );
        await _registerPushTarget(_user?.id);
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat sesi login: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    try {
      final userCredential = await _authService.signInWithGoogle();
      final firebaseUser = userCredential?.user;

      if (firebaseUser != null) {
        final fallbackName = firebaseUser.displayName ?? 'Pengguna StayLive';
        final initialUser = UserModel(
          firebaseUid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: fallbackName,
          avatarUrl: firebaseUser.photoURL,
          authProvider: 'google',
        );

        _user = await _apiService.syncUser(
          initialUser,
          fallbackName: fallbackName,
        );
        await _registerPushTarget(_user?.id);

        _setLoading(false);
        return true;
      }
    } catch (e, st) {
      debugPrint('SYNC / SIGNIN ERROR: $e');
      debugPrint('$st');
      _errorMessage = 'Gagal melakukan sign-in / sinkronisasi: ${e.toString()}';
    }

    _setLoading(false);
    return false;
  }

  Future<bool> updateProfile({required String name, String? birthDate}) async {
    final currentUser = _user;
    if (currentUser == null) return false;

    _setLoading(true);
    try {
      final success = await _apiService.updateProfile(
        firebaseUid: currentUser.firebaseUid,
        name: name,
        birthDate: birthDate,
      );

      if (success) {
        _user = currentUser.copyWith(name: name, birthDate: birthDate);
        _setLoading(false);
        return true;
      } else {
        _errorMessage = 'Gagal memperbarui profil.';
      }
    } catch (e) {
      _errorMessage = 'Gagal memperbarui profil: ${e.toString()}';
    }

    _setLoading(false);
    return false;
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _registeredSub?.cancel();
      _registeredSub = null;
      await _authService.signOut();
    } catch (_) {}

    _user = null;
    _setLoading(false);
  }

  @override
  void dispose() {
    _registeredSub?.cancel();
    super.dispose();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (!value) _errorMessage = null;
    notifyListeners();
  }
}
