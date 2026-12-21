import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staylive_mobile_app/core/services/preferences_service.dart';
import 'package:staylive_mobile_app/features/friends/providers/friends_provider.dart';
import 'package:staylive_mobile_app/features/habit/providers/habit_provider.dart';
import 'package:staylive_mobile_app/features/notification/providers/notification_provider.dart';
import 'package:staylive_mobile_app/features/setting/providers/settings_provider.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PreferencesService prefsService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefsService = await PreferencesService.init();
  });

  group('SettingsProvider', () {
    test('loads defaults, notifies listeners, and persists updates', () async {
      final provider = SettingsProvider(preferencesService: prefsService);
      var notifyCount = 0;
      provider.addListener(() => notifyCount++);

      expect(provider.dndSchedule, PreferencesService.defaultDndSchedule);
      expect(provider.selectedLanguageCode, 'ID');

      await provider.setDndSchedule('Nonaktif');
      expect(provider.dndSchedule, 'Nonaktif');
      expect(prefsService.getDndSchedule(), 'Nonaktif');

      await provider.setLanguage(
        code: 'EN',
        label: 'English (United States)',
      );
      expect(provider.selectedLanguageCode, 'EN');
      expect(prefsService.getLanguage().code, 'EN');

      await provider.togglePrivacyOption('Hanya Saya', true);
      expect(provider.privacyChecks['Hanya Saya'], isTrue);
      expect(
        provider.privacyChecks['Hanya Teman Disetujui (Aktif)'],
        isFalse,
      );
      expect(provider.privacySummary, 'Hanya Saya');

      await provider.togglePrivacyOption('Anggota Grup BesokAja', true);
      expect(provider.privacyChecks['Anggota Grup BesokAja'], isTrue);
      expect(provider.privacyChecks['Hanya Saya'], isFalse);

      expect(notifyCount, 4);
    });
  });

  group('SharingGroupStore', () {
    test('consumePendingSelectedGroupId returns once and clears value', () {
      final store = SharingGroupStore.forTest(prefsService);
      store.pendingSelectedGroupId = 'besok-aja';

      expect(store.consumePendingSelectedGroupId(), 'besok-aja');
      expect(store.consumePendingSelectedGroupId(), isNull);
    });
  });

  group('User-scoped providers', () {
    test('HabitProvider clears state cleanly on logout syncUser(null)', () {
      final provider = HabitProvider();
      provider.syncUser(10);
      expect(provider.habits, isEmpty);
      expect(provider.completedCount, 0);
      expect(provider.progressPercent, 0);

      provider.syncUser(null);
      expect(provider.habits, isEmpty);
      expect(provider.errorMessage, isNull);
      expect(provider.isLoading, isFalse);
    });

    test('FriendsProvider clears state cleanly on logout syncUser(null)', () {
      final provider = FriendsProvider();
      provider.syncUser(10);
      provider.syncUser(null);

      expect(provider.friends, isEmpty);
      expect(provider.rawFriends, isEmpty);
      expect(provider.isLoading, isFalse);
    });

    test(
      'NotificationProvider clears state cleanly on logout syncUser(null)',
      () {
        final provider = NotificationProvider();
        provider.syncUser(10);
        provider.syncUser(null);

        expect(provider.notifications, isEmpty);
        expect(provider.isLoading, isFalse);
      },
    );
  });
}
