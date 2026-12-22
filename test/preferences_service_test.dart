import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staylive_mobile_app/core/services/preferences_service.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';
import 'package:staylive_mobile_app/models/user_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PreferencesService prefsService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefsService = await PreferencesService.init();
  });

  group('PreferencesService settings', () {
    test('returns defaults when no values are saved', () {
      expect(
        prefsService.getDndSchedule(),
        PreferencesService.defaultDndSchedule,
      );
      expect(
        prefsService.getPrivacyChecks(),
        PreferencesService.defaultPrivacyChecks,
      );
      final lang = prefsService.getLanguage();
      expect(lang.code, PreferencesService.defaultLanguageCode);
      expect(lang.label, PreferencesService.defaultLanguageLabel);
    });

    test('persists DND schedule, privacy checks, and language', () async {
      await prefsService.setDndSchedule('Nonaktif');
      await prefsService.setPrivacyChecks({
        'Hanya Teman Disetujui (Aktif)': false,
        'Anggota Grup BesokAja': false,
        'Hanya Saya': true,
      });
      await prefsService.setLanguage(
        code: 'EN',
        label: 'English (United States)',
      );

      final reloaded = PreferencesService(
        prefs: await SharedPreferences.getInstance(),
      );
      expect(reloaded.getDndSchedule(), 'Nonaktif');
      expect(reloaded.getPrivacyChecks(), {
        'Hanya Teman Disetujui (Aktif)': false,
        'Anggota Grup BesokAja': false,
        'Hanya Saya': true,
      });
      final lang = reloaded.getLanguage();
      expect(lang.code, 'EN');
      expect(lang.label, 'English (United States)');
    });

    test('falls back to defaults on corrupted privacy JSON', () async {
      SharedPreferences.setMockInitialValues({
        PreferencesService.keyPrivacyChecks: '{invalid json',
      });
      final service = await PreferencesService.init();
      expect(
        service.getPrivacyChecks(),
        PreferencesService.defaultPrivacyChecks,
      );
    });
  });

  group('PreferencesService user cache', () {
    test('caches, restores, and clears UserModel', () async {
      expect(prefsService.getCachedUser(), isNull);

      final user = UserModel(
        id: 42,
        firebaseUid: 'uid-123',
        publicUserCode: '#SL-000042',
        email: 'user@staylive.app',
        name: 'Budi Santoso',
        avatarUrl: 'https://example.com/avatar.png',
        birthDate: '2000-05-12',
        authProvider: 'google',
        createdAt: '2026-01-01 08:00:00',
      );

      await prefsService.setCachedUser(user);
      final restored = prefsService.getCachedUser();

      expect(restored, isNotNull);
      expect(restored!.id, 42);
      expect(restored.firebaseUid, 'uid-123');
      expect(restored.publicUserCode, '#SL-000042');
      expect(restored.email, 'user@staylive.app');
      expect(restored.name, 'Budi Santoso');
      expect(restored.avatarUrl, 'https://example.com/avatar.png');
      expect(restored.birthDate, '2000-05-12');
      expect(restored.authProvider, 'google');
      expect(restored.createdAt, '2026-01-01 08:00:00');

      await prefsService.clearCachedUser();
      expect(prefsService.getCachedUser(), isNull);
    });
  });

  group('PreferencesService connection status', () {
    test('persists internet, database, and last API error status', () async {
      await prefsService.setInternetAvailable(false);
      await prefsService.setDatabaseAvailable(false);
      await prefsService.setLastApiError(
        type: 'noInternet',
        message: 'Tidak ada koneksi internet.',
      );

      expect(prefsService.isInternetAvailable(), isFalse);
      expect(prefsService.isDatabaseAvailable(), isFalse);
      expect(prefsService.getLastApiError()?.type, 'noInternet');
      expect(
        prefsService.getLastApiError()?.message,
        'Tidak ada koneksi internet.',
      );

      await prefsService.setInternetAvailable(true);
      await prefsService.setDatabaseAvailable(true);
      await prefsService.clearLastApiError();

      expect(prefsService.isInternetAvailable(), isTrue);
      expect(prefsService.isDatabaseAvailable(), isTrue);
      expect(prefsService.getLastApiError(), isNull);
    });
  });

  group('PreferencesService offline data cache', () {
    test('caches and restores habits, friends, and notifications', () async {
      await prefsService.setCachedFriends(42, [
        {'id': 7, 'name': 'Rina'},
      ]);
      await prefsService.setCachedNotifications(42, [
        {'id': 3, 'type': 'sapaan', 'is_read': false},
      ]);
      await prefsService.setCachedHabits(42, '2026-12-22', [
        {
          'id': '1',
          'title': 'Olahraga',
          'status': 'tercapai',
          'is_shared': false,
        },
      ]);

      expect(prefsService.getCachedFriends(42), [
        {'id': 7, 'name': 'Rina'},
      ]);
      expect(prefsService.getCachedNotifications(42), [
        {'id': 3, 'type': 'sapaan', 'is_read': false},
      ]);
      expect(prefsService.getCachedHabits(42, '2026-12-22'), [
        {
          'id': '1',
          'title': 'Olahraga',
          'status': 'tercapai',
          'is_shared': false,
        },
      ]);
    });
  });

  group('SharingGroupStore persistence', () {
    test(
      'persists created groups, invited members, and added habits',
      () async {
        final store = SharingGroupStore.forTest(prefsService);
        final group = store.createGroup(
          name: 'Lari Pagi',
          initialInvite: const GroupMember(
            id: 'u-1',
            name: 'Rina',
            handle: '@rina',
            completedTasks: 1,
            totalTasks: 2,
          ),
        );

        store.inviteMember(
          groupId: group.id,
          member: const GroupMember(
            id: 'u-2',
            name: 'Dika',
            handle: '@dika',
            completedTasks: 2,
            totalTasks: 2,
          ),
        );

        store.addHabit(
          group.id,
          const SharedHabit(
            id: 'h-1',
            title: 'Jogging 20 Menit',
            timeRange: '06:00 - 06:20 WIB',
            isHighlighted: true,
          ),
        );

        // Tunggu penyimpanan async selesai
        await Future<void>.delayed(Duration.zero);

        final reloadedStore = SharingGroupStore.forTest(prefsService);
        reloadedStore.loadFromPreferences();

        final restoredGroup = reloadedStore.findById(group.id);
        expect(restoredGroup, isNotNull);
        expect(restoredGroup!.name, 'Lari Pagi');
        expect(restoredGroup.totalMembers, 3);
        expect(restoredGroup.members.length, 2);
        expect(
          restoredGroup.members.map((m) => m.name),
          containsAll(['Rina', 'Dika']),
        );
        expect(restoredGroup.habits.length, 1);
        expect(restoredGroup.habits.first.title, 'Jogging 20 Menit');
        expect(restoredGroup.habits.first.isHighlighted, isTrue);
      },
    );
  });
}
