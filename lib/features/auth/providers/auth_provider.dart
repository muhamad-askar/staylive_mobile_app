import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:staylive_mobile_app/core/services/auth_service.dart';
import 'package:staylive_mobile_app/core/services/preferences_service.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';
import 'package:staylive_mobile_app/models/user_model.dart';

import 'push_token_register.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  final UserApiService _apiService;
  final PushTokenRegistrar _pushRegistrar;
  final PreferencesService _preferencesService;

  UserModel? _user;
  bool _isLoading = true;
  String? _errorMessage;

  AuthProvider({
    AuthService? authService,
    UserApiService? apiService,
    FirebaseMessaging? messaging,
    PushTokenRegistrar? pushRegistrar,
    PreferencesService? preferencesService,
  }) : _authService = authService ?? AuthService(),
       _apiService = apiService ?? UserApiService(),
       _preferencesService =
           preferencesService ?? PreferencesService.instance,
       _pushRegistrar =
           pushRegistrar ??
           PushTokenRegistrar(
             apiService: apiService ?? UserApiService(),
             messaging: messaging,
           ) {
    _checkCurrentUser();
  }

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get errorMessage => _errorMessage;

  UserModel _buildInitialUser(User firebaseUser, String fallbackName) {
    return UserModel(
      firebaseUid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      name: fallbackName,
      avatarUrl: firebaseUser.photoURL,
      authProvider: 'google',
    );
  }

  Future<void> _syncAndRegisterPush(User firebaseUser) async {
    final fallbackName = firebaseUser.displayName ?? 'Pengguna StayLive';
    final initialUser = _buildInitialUser(firebaseUser, fallbackName);
    _user = await _apiService.syncUser(initialUser, fallbackName: fallbackName);
    await _preferencesService.setCachedUser(_user!);
    await _pushRegistrar.registerForUser(() => _user?.id);
  }

  Future<void> _checkCurrentUser() async {
    try {
      final firebaseUser = _authService.currentFirebaseUser;
      if (firebaseUser == null) {
        await _preferencesService.clearCachedUser();
      } else {
        final cachedUser = _preferencesService.getCachedUser();
        if (cachedUser != null && cachedUser.firebaseUid == firebaseUser.uid) {
          _user = cachedUser;
        }
        try {
          await _syncAndRegisterPush(firebaseUser);
        } catch (e) {
          if (_user == null) {
            _errorMessage = 'Gagal memuat sesi login: $e';
          } else {
            debugPrint('OFFLINE FALLBACK: menggunakan profil tersimpan ($e)');
          }
        }
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat sesi login: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true, clearError: true);
    try {
      final userCredential = await _authService.signInWithGoogle();
      final firebaseUser = userCredential?.user;

      if (firebaseUser != null) {
        await _syncAndRegisterPush(firebaseUser);
        _setLoading(false);
        return true;
      }
    } catch (e, st) {
      debugPrint('SYNC / SIGNIN ERROR: $e');
      debugPrint('$st');
      _errorMessage = 'Gagal melakukan sign-in / sinkronisasi: $e';
    }

    _setLoading(false);
    return false;
  }

  Future<bool> updateProfile({required String name, String? birthDate}) async {
    final currentUser = _user;
    if (currentUser == null) return false;

    _setLoading(true, clearError: true);
    try {
      final success = await _apiService.updateProfile(
        firebaseUid: currentUser.firebaseUid,
        name: name,
        birthDate: birthDate,
      );

      if (success) {
        _user = currentUser.copyWith(name: name, birthDate: birthDate);
        await _preferencesService.setCachedUser(_user!);
        _setLoading(false);
        return true;
      }
      _errorMessage = 'Gagal memperbarui profil.';
    } catch (e) {
      _errorMessage = 'Gagal memperbarui profil: $e';
    }

    _setLoading(false);
    return false;
  }

  Future<void> signOut() async {
    _setLoading(true, clearError: true);
    try {
      await _pushRegistrar.cancel();
      await _authService.signOut();
    } catch (_) {}

    await _preferencesService.clearCachedUser();
    _user = null;
    _setLoading(false);
  }

  @override
  void dispose() {
    _pushRegistrar.cancel();
    super.dispose();
  }

  void _setLoading(bool value, {bool clearError = false}) {
    _isLoading = value;
    if (clearError) _errorMessage = null;
    notifyListeners();
  }
}
