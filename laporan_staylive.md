# LAPORAN AUDIT IMPLEMENTASI PROYEK STAYLIVE

## 1. Ringkasan Ruang Lingkup

Laporan ini disusun dari hasil pembacaan dan penelusuran alur kode pada proyek:

- `staylive_mobile_app`, khususnya `pubspec.yaml` dan seluruh berkas di `lib/`
- `backend_staylive`, khususnya `api.php`, seluruh berkas `handlers/`, `helpers/fcm.php`, dan `config/db.php`

Dokumen `assets/draft.md` digunakan sebagai kerangka struktur laporan. Berkas `service-account.json` tidak dibaca atau dilampirkan.

StayLive adalah aplikasi pelacak kebiasaan pribadi dan berbagi kebiasaan dalam grup. Fitur utamanya meliputi autentikasi Google/Firebase, profil pengguna, kebiasaan pribadi, check-in, statistik streak, pertemanan dan notifikasi, pengaturan pengguna, serta grup berbagi dan kebiasaan bersama.

## 2. Arsitektur dan Alur Umum

Alur aplikasi bergerak melalui lapisan berikut:

1. Widget/UI memanggil `ChangeNotifier` dari package Provider.
2. Provider memanggil service dari `lib/core/services/`.
3. Service mengirim HTTP POST JSON ke `http://192.168.1.8/backend_staylive/api.php`.
4. `api.php` membaca `$_REQUEST` dan JSON `php://input`, menggabungkan keduanya, lalu memilih handler berdasarkan field `action`.
5. Handler memvalidasi input, menjalankan query PDO ke MySQL, dan mengembalikan JSON melalui helper respons.
6. Dart menguraikan respons, memperbarui provider/model, lalu memanggil `notifyListeners()` agar UI membangun ulang.

## 3. Dependensi Utama dari `pubspec.yaml`

| Pustaka | Versi | Peran |
|---|---|---|
| `firebase_core` | `^5.2.0` | Inisialisasi Firebase |
| `firebase_auth` | `^7.1.0` | Pengguna dan credential Firebase |
| `google_sign_in` | `^7.2.0` | Autentikasi akun Google |
| `provider` | `^6.1.6` | Global state management |
| `http` | `^1.7.0` | Komunikasi REST/JSON ke PHP |
| `firebase_messaging` | `^17.1.0` | Registrasi dan token FCM |
| `flutter_local_notifications` | `^23.0.4` | Dinyatakan sebagai dependency, tetapi tidak memiliki implementasi yang ditemukan |
| `shared_preferences` | `^2.5.6` | Penyimpanan nilai dan cache lokal |
| `table_calendar` | `^3.3.0` | Pemilihan tanggal |
| `intl` | `^0.20.3` | Format tanggal/lokal Indonesia |
| `flutter_map` dan `latlong2` | - | Dinyatakan sebagai dependency; tidak ada penggunaan yang ditemukan pada audit `lib/` |

Tidak ada package WebSocket dan tidak ada import atau implementasi `WebSocket`, `dart:io` socket, atau `ws/wss` pada kode Dart yang diaudit.

# A. PENDAHULUAN

Aplikasi ini mengelola siklus kebiasaan harian pengguna. Pengguna dapat membuat kebiasaan, memilih tanggal, melakukan atau membatalkan check-in, mengubah atau mengakhiri kebiasaan, serta melihat streak dan jumlah hari aktif. Pengguna dapat menambah teman, menerima atau menolak permintaan pertemanan, mengirim sapaan, membuat grup berbagi, mengundang anggota, menambah kebiasaan bersama, menghapus atau mengeluarkan anggota, dan mengirim pengingat.

Aktor utama adalah pengguna yang telah login dan pengguna tamu yang belum memiliki sesi. Backend MySQL menyimpan profil, habit, check-in, pertemanan, notifikasi, pengaturan, grup, anggota grup, kebiasaan bersama, dan token FCM.

# B. LANGKAH PEMBUATAN DAN STRUKTUR KODE

## Inisialisasi aplikasi

Berikut implementasi di `lib/main.dart`:

- `main()` memastikan binding Flutter dengan `WidgetsFlutterBinding.ensureInitialized()`.
- `initializeDateFormatting('id_ID', null)` menginisialisasi format Indonesia.
- `PreferencesService.init()` membuat instance Shared Preferences sebelum `runApp`.
- `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` menginisialisasi Firebase.
- `MultiProvider` mendaftarkan:
  - `AuthProvider`
  - `SettingsProvider`
  - `SharingGroupStore`
  - `HabitProvider`
  - `FriendsProvider`
  - `NotificationProvider`
- `ChangeNotifierProxyProvider<AuthProvider, T>` menyinkronkan ID pengguna ke provider terkait melalui `syncUser(auth.user?.id)`.
- `Main.build()` memeriksa `AuthProvider.isLoading`, `AuthProvider.isAuthenticated`, lalu menampilkan `HabitTrackerScreen` atau `LoginScreen`.

## Navigasi utama

Berikut file dan alur navigasinya:

- `lib/core/widgets/navigation_bar.dart`
  - `CustomBottomNavBar` berisi menu Habit, Sharing, dan Settings.
  - `_navigateTo()` menggunakan `Navigator.pushReplacement` dengan transisi nol.
- `lib/core/widgets/app_bar.dart`
  - Membuka `NotificationsScreen` dan `ProfileScreen`.
- `lib/features/habit/habit_screen.dart`
  - Layar utama habit dan kalender.
- `lib/features/sharing/sharing_screen.dart`
  - Layar grup berbagi.
- `lib/features/setting/setting_screen.dart`
  - Layar pengaturan DND, privasi, dan bahasa.
- `lib/features/profile/profile_screen.dart`
  - Profil, statistik, logout, dan akses daftar teman.
- `lib/features/friends/friendlist_screen.dart`
  - Daftar teman dan aksi pertemanan.
- `lib/features/notification/notification_screen.dart`
  - Notifikasi dan respons permintaan pertemanan.

# C. IMPLEMENTASI SHARED PREFERENCES

## File implementasi utama

Implementasi utama berada di `lib/core/services/preferences_service.dart`.

### Class, key, dan nilai bawaan

- `PreferencesService`
- `_prefs`: instance `SharedPreferences?`
- `_ensurePrefs()`: mengambil instance `SharedPreferences` jika masih belum tersedia.
- `static init()`: memanggil `SharedPreferences.getInstance()` dan menyimpan instance pada singleton `_instance`.
- `isInitialized`: memeriksa `_prefs != null`.
- `setInstanceForTest()`: mengganti singleton untuk kebutuhan test.

Key yang digunakan:

- `settings_dnd_schedule`
- `settings_privacy_checks`
- `settings_language_code`
- `settings_language_label`
- `auth_cached_user`
- `sharing_groups`

## Penyimpanan dan pengambilan pengaturan

- `getDndSchedule()` membaca string DND dan mengembalikan nilai default jika belum ada.
- `setDndSchedule()` menyimpan string melalui `prefs.setString`.
- `getPrivacyChecks()` membaca JSON string dan mengonversinya menjadi `Map<String, bool>`.
- `setPrivacyChecks()` melakukan `jsonEncode(checks)` lalu menyimpannya.
- `getLanguage()` mengambil kode dan label bahasa.
- `setLanguage()` menyimpan dua nilai string secara terpisah.

Nilai DND, privasi, dan bahasa dimuat lokal oleh `SettingsProvider._load()`:

1. `SettingsProvider` mengambil instance `PreferencesService`.
2. Constructor memanggil `_load()`.
3. `_load()` membaca DND, privasi, dan bahasa, lalu mengisi state.
4. Perubahan melalui `setDndSchedule()`, `setLanguage()`, atau `togglePrivacyOption()` langsung memperbarui state dan `notifyListeners()`.
5. Nilai disimpan ke Shared Preferences.
6. `_pushSettingsToBackend()` mengirim nilai yang sama ke `get_settings`/`update_settings` melalui `UserApiService`.

## Cache sesi pengguna

Di `AuthProvider`:

- `_checkCurrentUser()` memeriksa `FirebaseAuth.currentUser`.
- Jika tidak ada pengguna Firebase, `clearCachedUser()` menghapus cache.
- Jika ada, `getCachedUser()` membaca cache; cache hanya dipakai jika `firebaseUid` cocok.
- `_syncAndRegisterPush()` menyinkronkan profil ke backend, lalu menyimpan hasil `UserModel` ke `setCachedUser()`.
- `updateProfile()` menyimpan profil terbaru ke cache.
- `signOut()` menghapus cache.

Method cache di `PreferencesService`:

- `getCachedUser()` melakukan `jsonDecode` dan memanggil `UserModel.fromJson()`.
- `setCachedUser()` memanggil `jsonEncode(user.toJson())`.
- `clearCachedUser()` menjalankan `prefs.remove(keyCachedUser)`.

Alur ini memberi fallback profil lokal saat sinkronisasi backend gagal, tetapi tetap membutuhkan Firebase untuk mengetahui sesi aktif.

## Cache grup berbagi

Di `SharingGroupStore`:

- `loadFromPreferences()` memanggil `getSharingGroups()` dan mengisi `_groups`.
- `_persistGroups()` memanggil `setSharingGroups(_groups)`.
- `_upsertGroup()`, `createGroup()`, `inviteMember()`, `addHabit()`, `fetchGroups()`, dan penghapusan/pembaruan grup memicu `_persistGroups()`.
- `PreferencesService.getSharingGroups()` melakukan parsing JSON menjadi objek `SharingGroup`.

## Kesimpulan Shared Preferences

Shared Preferences sudah memiliki alur inisialisasi, penyimpanan, pengambilan, pemutakhiran, fallback cache, dan penghapusan cache pengguna. Fitur ini dinyatakan **terimplementasi**.

# D. IMPLEMENTASI CRUD MYSQL

## Lapisan backend

`config/db.php`:

- Membaca environment `DB_HOST`, `DB_NAME`, `DB_USER`, dan `DB_PASS`.
- Default: `localhost`, `staylive_db`, `root`, password kosong.
- Membuat koneksi PDO MySQL dengan charset `utf8mb4`.
- Mengaktifkan exception mode, associative fetch mode, dan prepared statements non-emulated.
- Mengembalikan HTTP 500 JSON jika koneksi gagal.

`api.php`:

- Memuat `config/db.php`, `helpers/response.php`, `helpers/fcm.php`, dan empat handler.
- Membaca request melalui `php://input`.
- Menggabungkan JSON request dengan `$_REQUEST`.
- Menentukan `action` dan memanggil handler.
- Menangani action pengguna, habit, pertemanan/notifikasi, dan sharing.
- Action tidak dikenal menghasilkan HTTP/JSON error.

## Ringkasan CRUD aplikasi

| Entitas | Create | Read | Update | Delete |
|---|---|---|---|---|
| User/profile | `sync_user` menggunakan insert atau duplicate update | `sync_user` dan `get_user_stats` | `update_profile` | Tidak ada endpoint penghapusan akun |
| Pengaturan | `update_settings` insert/upsert | `get_settings` | `update_settings` upsert | Tidak ada endpoint reset/hapus |
| Habit pribadi | `add_habit` | `get_habits` | `update_habit` | `delete_habit` atau terminate berdasarkan rentang tanggal |
| Friendships | `send_friend_request`, kemudian `respond_friend_request accept` | `get_friends` | Status permintaan di-update | `remove_friend` |
| Notifications | Insert saat permintaan, sapaan, undangan, dan pengingat | `get_notifications` | `mark_notifications_read`, perubahan status request | Tidak ada endpoint hapus notifikasi |
| Sharing groups | `create_sharing_group` | `get_sharing_groups` | `update_sharing_group` | Owner delete atau member leave |
| Shared habits | `add_shared_habit` | Bagian dari `get_sharing_groups` dan `fetch_group_payload` | `update_shared_habit` | `delete_shared_habit` atau terminate |
| Check-in | Insert/upsert log | Dibaca sebagai status dalam habit dan sharing payload | `ON DUPLICATE KEY UPDATE` | Dibatalkan menjadi `belum_selesai`, bukan hard delete |

## CRUD user dan pengaturan

File: `handlers/user_handler.php`

- `default_user_settings()` menghasilkan nilai bawaan.
- `compute_user_habit_stats()` menghitung hari aktif dan streak.
- `handle_sync_user()` melakukan `INSERT ... ON DUPLICATE KEY UPDATE` pada tabel `users`, lalu membaca profil terbaru.
- `handle_update_profile()` menjalankan `UPDATE users`.
- `handle_update_fcm_token()` menjalankan `UPDATE users SET fcm_token`.
- `handle_get_user_stats()` menghitung statistik dari data habit.
- `handle_get_settings()` membaca `user_settings` dan mengembalikan default jika belum ada baris.
- `handle_update_settings()` melakukan insert/upsert `user_settings`.

Alur client:

- `UserApiService.syncUser()` memanggil action `sync_user`.
- `AuthProvider._syncAndRegisterPush()` menyimpan hasil ke cache dan mendaftarkan FCM.
- `SettingsProvider.fetchSettings()` memanggil `get_settings`.
- `SettingsProvider.set...()/toggle...()` memanggil `_pushSettingsToBackend()` yang mengeksekusi `update_settings`.

## CRUD habit pribadi

File Dart: `lib/core/services/habit_service.dart`

- `getHabitsWithStats()` → action `get_habits`
- `addHabit()` → action `add_habit`
- `checkinTercapai()` → action `checkin_tercapai`
- `checkinBatal()` → action `checkin_batal`
- `editHabit()` → action `update_habit`
- `deleteHabit()` → action `delete_habit`

Provider/UI:

- `HabitProvider.fetchHabits()` memanggil `HabitService.getHabitsWithStats()`.
- `HabitProvider.toggleHabitStatus()` memilih check-in tercapai/batal berdasarkan status saat ini.
- `add_habit_dialog.dart` membuat habit dan mengirim input ke `HabitService.addHabit()`.
- `habit_detail_dialog.dart` menjalankan edit dan hapus.
- Hasilnya dikonversi ke `HabitItem` dan disimpan pada `_habits`.

Handler PHP: `handlers/habit_handler.php`

- `normalize_nullable_date()`, `normalize_nullable_time()`, dan `normalize_nullable_text()` normalisasi input.
- `handle_get_habits()` mengambil habit pribadi dan shared, status pada tanggal dipilih, serta statistik.
- `handle_add_habit()` memvalidasi dan menjalankan `INSERT INTO habits`.
- `handle_checkin_tercapai()` memvalidasi kepemilikan habit, lalu `INSERT ... ON DUPLICATE KEY UPDATE` ke `habit_logs`.
- `handle_checkin_batal()` menyimpan status `belum_selesai`.
- `handle_update_habit()` menjalankan `UPDATE habits`.
- `handle_delete_habit()` mencoba hard delete jika habit dimulai pada atau sesudah tanggal terpilih; jika habit sudah dimulai sebelumnya, mengakhiri dengan perubahan `end_date`.

## CRUD pertemanan dan notifikasi

File Dart:

- `UserApiService.sendFriendRequest()`
- `getNotifications()`
- `markNotificationsRead()`
- `respondFriendRequest()`
- `getFriends()`
- `waveFriend()`
- `removeFriend()`

Handler PHP: `handlers/friend_handler.php`

- `handle_send_friend_request()` melakukan validasi kode pengguna, mengecek permintaan terbalik/duplikat/friendship lama, lalu membuat atau memperbarui `friend_requests` dan notifikasi.
- `handle_get_notifications()` melakukan join dengan pengguna, permintaan, grup, dan kebiasaan bersama.
- `handle_mark_notifications_read()` mengubah `is_read`.
- `handle_respond_friend_request()` menerima atau menolak permintaan; accept menjalankan insert `friendships`.
- `handle_get_friends()` melakukan join pada tabel `friendships`.
- `handle_wave_friend()` menyimpan `friend_waves` dan notifikasi, kemudian mengirim FCM ke penerima dan pengirim.
- `handle_remove_friend()` menjalankan `DELETE FROM friendships`.

Provider:

- `FriendsProvider.fetchFriends()` mengisi `_friends`.
- `FriendsProvider.waveFriend()` dan `removeFriend()` memperbarui state dari respons backend.
- `NotificationProvider.fetchNotifications()` mengubah list JSON menjadi `AppNotificationItem`.
- `NotificationProvider.respondToRequest()` meneruskan accept/reject lalu mengubah status item.

## CRUD grup dan kebiasaan bersama

File Dart:

- `lib/core/services/sharing_service.dart`
  - `_post()` mengirim semua action sebagai POST JSON.
  - `_isOk()` memvalidasi HTTP 2xx dan `status == success`.
- `lib/features/sharing/sharing_group_store.dart`
  - `fetchGroups()`
  - `createGroupRemote()`
  - `updateGroupRemote()`
  - `deleteOrLeaveGroupRemote()`
  - `inviteMemberRemote()`
  - `addSharedHabitRemote()`
  - `updateSharedHabitRemote()`
  - `deleteSharedHabitRemote()`
  - `toggleSharedHabitCheckin()`
  - `remindSharedHabit()`

Handler PHP: `handlers/sharing_handler.php`

- Helper: `get_group_member_role()`, `are_users_friends()`, `compute_group_streak()`, dan `fetch_group_payload()`.
- `handle_get_sharing_groups()` membaca semua grup anggota dan memanggil `fetch_group_payload()` untuk setiap grup.
- `handle_create_sharing_group()` menjalankan insert grup dan anggota dalam transaksi.
- `handle_update_sharing_group()` menjalankan `UPDATE sharing_groups`.
- `handle_delete_sharing_group()` menghapus grup jika owner atau menghapus membership jika member.
- `handle_invite_group_member()` memeriksa friendship dan role, lalu menambah anggota serta notifikasi/FCM.
- `handle_remove_group_member()` menghapus anggota dan memvalidasi owner untuk pengeluaran anggota lain.
- `handle_add_shared_habit()` menjalankan `INSERT INTO shared_habits`.
- `handle_update_shared_habit()` menjalankan `UPDATE shared_habits`.
- `handle_delete_shared_habit()` hard delete atau mengubah `end_date`.
- `handle_checkin_shared_habit()` menjalankan insert/upsert `shared_habit_logs`.
- `handle_remind_shared_habit()` mencari anggota yang belum mencapai status target pada tanggal dipilih dan membuat notifikasi plus FCM.

## Alur CRUD lengkap contoh

Contoh create personal habit:

1. `AddHabitDialog` membaca input dan `AuthProvider.user.id`.
2. `HabitService.addHabit()` mengirim action `add_habit`.
3. `api.php` memanggil `handle_add_habit()`.
4. Handler memvalidasi dan `INSERT INTO habits`.
5. Respons JSON kembali ke Dart.
6. UI memanggil refresh provider sehingga `get_habits` dijalankan kembali.

Contoh delete sharing habit:

1. UI memanggil `SharingGroupStore.deleteSharedHabitRemote()`.
2. `SharingService.deleteSharedHabit()` mengirim `delete_shared_habit`.
3. Handler memilih hard delete atau termination melalui `end_date`.
4. `fetch_group_payload()` menghasilkan state grup terbaru.
5. Store menyimpan objek grup ke cache Shared Preferences dan memanggil `notifyListeners()`.

CRUD MySQL dinyatakan **terimplementasi** untuk create, read, update, dan delete pada entitas utama, meskipun penghapusan beberapa entitas dirancang sebagai terminasi/status supaya riwayat tetap terjaga.

# E. IMPLEMENTASI AUTENTIKASI GOOGLE SIGN IN

## File Firebase dan Google

- `lib/firebase_options.dart`: konfigurasi platform Firebase.
- `lib/core/services/auth_service.dart`: implementasi Google dan Firebase Auth.
- `lib/features/auth/providers/auth_provider.dart`: sinkronisasi sesi, backend, cache, dan FCM.
- `lib/features/auth/login_screen.dart`: trigger UI.
- `lib/features/auth/register_screen.dart`: UI Google yang juga menggunakan `AuthProvider`.
- `lib/features/auth/google_icon.dart`: ikon UI, bukan mekanisme autentikasi.

## Implementasi `AuthService`

- `_googleSignIn = GoogleSignIn.instance`
- `_firebaseAuth = FirebaseAuth.instance`
- `_ensureInitialized()` memanggil `GoogleSignIn.initialize()`.
- `signInWithGoogle()`:
  1. Memanggil `_ensureInitialized()`.
  2. Memanggil `_googleSignIn.authenticate()`.
  3. Mengambil `googleUser.authentication`.
  4. Meminta scope `email` dan `profile`.
  5. Membuat `GoogleAuthProvider.credential(idToken, accessToken)`.
  6. Memanggil `_firebaseAuth.signInWithCredential()`.
  7. Mengembalikan `null` jika status Google adalah canceled.
- `signOut()` menjalankan Google sign-out dan Firebase sign-out.

## Implementasi `AuthProvider`

- `_checkCurrentUser()` memulihkan sesi Firebase dan cache profil.
- `_buildInitialUser()` membuat `UserModel` dengan fallback data Firebase.
- `_syncAndRegisterPush()`:
  1. Memanggil `UserApiService.syncUser()`.
  2. Menyimpan `UserModel` ke Shared Preferences.
  3. Mendaftarkan FCM dengan `_pushRegistrar.registerForUser()`.
- `signInWithGoogle()` memanggil `AuthService.signInWithGoogle()` dan sinkronisasi backend.
- `updateProfile()` memanggil `update_profile`, lalu memperbarui cache.
- `signOut()` membatalkan listener FCM, logout Google/Firebase, menghapus cache, dan mengubah `_user` menjadi `null`.

## Alur UI

- `_handleGoogleSignIn()` pada `LoginScreen` memanggil `AuthProvider.signInWithGoogle()`.
- `context.watch<AuthProvider>()` menampilkan status loading.
- Setelah sukses, `AuthProvider.isAuthenticated` mengubah `Main` ke `HabitTrackerScreen`.
- `RegisterScreen` menggunakan proses Google yang sama.

Email/password dinyatakan sebagai fitur UI, tetapi `_handleEmailLogin()` hanya menampilkan pesan `Fitur Sign-In email belum tersedia`; fitur email/password **not implemented**.

# F. IMPLEMENTASI REALTIME PUSH NOTIFICATION FCM

## Implementasi client

- `PushTokenRegistrar` di `lib/features/auth/providers/push_token_register.dart`
- `PushNotificationService` di `lib/core/services/push_notification_service.dart`
- `AuthProvider` mengintegrasikan registrar ke alur login dan sinkronisasi profil.

Alur registrasi FCM:

1. Pengguna berhasil login dan backend mengembalikan `UserModel.id`.
2. `AuthProvider` memanggil `PushTokenRegistrar.registerForUser(() => _user?.id)`.
3. `requestPermission()` meminta izin alert, badge, dan sound.
4. Listener `FirebaseMessaging.onRegistered` disiapkan.
5. `_messaging.register()` memulai registrasi.
6. Installation ID diterima sebagai token.
7. `_syncToken()` memanggil `UserApiService.updateFcmToken()`.
8. `UserApiService` mengirim action `update_fcm_token` beserta `user_id` dan `fcm_token`.
9. `handle_update_fcm_token()` menyimpan token pada kolom `users.fcm_token`.

Ada dua registrar:

- `PushTokenRegistrar` dipakai oleh `AuthProvider`.
- `PushNotificationService` menyediakan alur serupa, tetapi tidak ditemukan sebagai service utama yang diinstansiasi pada `main.dart`.

## Implementasi backend FCM

Backend FCM berada di `helpers/fcm.php`.

- `base64UrlEncode()` membuat encoding JWT.
- `getFcmAccessToken()`:
  - Membuat header dan claim JWT.
  - Menandatangani JWT dengan private key credential.
  - Menukar JWT dengan OAuth access token.
- `sendFcmPush()`:
  - Membaca `fcm_token` milik penerima.
  - Membaca credential dari environment atau fallback ke `service-account.json` tanpa membaca isi credential pada laporan.
  - Membuat access token.
  - Membuat payload FCM HTTP v1 dengan `notification` dan `data`.
  - Mengirim ke endpoint `https://fcm.googleapis.com/v1/projects/{projectId}/messages:send`.
  - Menangani kegagalan tanpa menggagalkan transaksi database utama.

## Event pengirim push

`sendFcmPush()` dipanggil dari handler untuk:

- Permintaan pertemanan baru: `friend_handler.handle_send_friend_request()`
- Sapaan: `friend_handler.handle_wave_friend()`
- Undangan grup: `sharing_handler.handle_create_sharing_group()` dan `handle_invite_group_member()`
- Pengingat kebiasaan bersama: `sharing_handler.handle_remind_shared_habit()`

## Keterbatasan implementasi

- Registrasi token dan pengiriman server-side FCM **terimplementasi**.
- Penerimaan pesan foreground/background melalui handler Dart belum ditemukan.
- Tidak ditemukan `FirebaseMessaging.onMessage`, `onMessageOpenedApp`, atau `getInitialMessage`.
- Tidak ditemukan konfigurasi atau inisialisasi handler dari `flutter_local_notifications`.
- Penyimpanan notifikasi aplikasi tetap tersedia melalui tabel `notifications`; UI mengambilnya lewat `get_notifications`.

Dengan batasan tersebut, FCM token dan pengiriman server otomatis **terimplementasi**, sedangkan penanganan event pesan lokal secara eksplisit di client **not implemented**.

# G. IMPLEMENTASI GLOBAL STATE MANAGEMENT PROVIDER

## Registrasi provider

Di `lib/main.dart`, `MultiProvider` mendaftarkan enam `ChangeNotifier`:

| Provider | Peran |
|---|---|
| `AuthProvider` | Sesi Firebase, cache user, sinkronisasi profil, Google sign-in, FCM |
| `SettingsProvider` | DND, privasi, bahasa |
| `SharingGroupStore` | Grup berbagi dan shared habit |
| `HabitProvider` | Habit pribadi/shared, tanggal dipilih, streak, loading/error |
| `FriendsProvider` | Daftar teman, sapaan, hapus teman |
| `NotificationProvider` | Daftar notifikasi, unread count, respons permintaan |

Ketiga hingga keenam dipasangkan dengan `ChangeNotifierProxyProvider<AuthProvider, T>` agar sinkron user berlangsung saat auth berubah.

## Pola pembaruan state

Semua provider utama menggunakan `with ChangeNotifier` atau `extends ChangeNotifier`, menyimpan state privat, menyediakan getter, mengubah state melalui method async, dan memanggil `notifyListeners()`.

Contoh:

- `AuthProvider._setLoading()` mengubah `_isLoading` dan memanggil `notifyListeners()`.
- `HabitProvider.fetchHabits()` mengubah loading/error/habits/streak lalu memanggil `notifyListeners()`.
- `FriendsProvider.removeFriend()` menghapus item dari `_friends`/`_rawFriends` lalu memanggil `notifyListeners()`.
- `NotificationProvider.respondToRequest()` mengubah `decisionStatus` item.
- `SettingsProvider.togglePrivacyOption()` mengubah map dan memanggil `notifyListeners()`.
- `SharingGroupStore._upsertGroup()` memutakhirkan daftar grup, menyimpan cache, dan memanggil `notifyListeners()`.

Widget memakai `context.watch<T>()` untuk rebuild dan `context.read<T>()` untuk memanggil aksi:

- `LoginScreen` membaca Google sign-in dari `AuthProvider`.
- `HabitTrackerScreen` membaca `AuthProvider` dan `HabitProvider`.
- `SettingScreen` memanggil dan mengamati `SettingsProvider`.
- `FriendlistScreen` memanggil `FriendsProvider`.
- `NotificationsScreen` mengamati `NotificationProvider`.
- `SharingScreen` mengamati `SharingGroupStore`.

Provider dinyatakan **terimplementasi secara modular**.

# H. (BONUS) REALTIME UI WEBSOCKET

## Status: not implemented

Tidak ada dependency WebSocket pada `pubspec.yaml`, tidak ada koneksi WebSocket pada seluruh `lib/`, dan tidak ada handler WebSocket pada `api.php` atau directory `handlers/`.

Perubahan lintas perangkat saat ini diperoleh melalui pengambilan ulang data HTTP setelah aksi, misalnya:

- `fetchHabits()` setelah check-in
- `fetchGroups()` saat membuka sharing
- `getNotifications()` saat membuka notifikasi
- Refresh UI pada provider setelah respons backend

Notifikasi FCM dapat memberi tahu pengguna secara push, tetapi tidak ada WebSocket yang memperbarui UI secara langsung. Karena itu fitur realtime UI lintas perangkat memakai WebSocket **not implemented**.

# I. HASIL AUDIT TAMBAHAN

## Dependency yang tidak memiliki implementasi pada `lib/`

- `flutter_local_notifications`: not implemented sebagai sistem notifikasi lokal meskipun dependency terdaftar.
- `flutter_map` dan `latlong2`: not implemented pada kode yang diaudit.
- Sign-In email/password: not implemented.
- Penghapusan akun: not implemented.
- Penghapusan notifikasi: no dedicated delete action ditemukan; hanya aksi mark read.

## Catatan keamanan dan operasional

- `api.php` dan handler mengaktifkan `PDO::ERRMODE_EXCEPTION` dengan prepared statements.
- Validasi kepemilikan dilakukan pada banyak operasi habit dan role pada operasi grup.
- Backend FCM gagal diamankan sebagai error opsional agar transaksi utama tidak gagal.
- `service-account.json` tidak dibaca; laporan tidak menyertakan isi credential.

## Kesimpulan

Berdasarkan audit kode aktual:

- Shared Preferences: **implemented**
- CRUD MySQL: **implemented**
- Google Sign-In: **implemented**
- FCM token registration/server push: **implemented**
- Provider global state: **implemented**
- WebSocket realtime UI: **not implemented**

## J. PENANGANAN OFFLINE DAN DATABASE TIDAK TERSEDIA

Implementasi penanganan gangguan koneksi ditambahkan pada lapisan HTTP dan Shared Preferences:

- `lib/core/services/api_error.dart`
  - `ApiException.fromTransport()` mengklasifikasikan timeout, `SocketException`, dan kegagalan koneksi sebagai gangguan internet.
  - `ApiException.fromResponse()` mengklasifikasikan respons server yang menyebut database/MySQL/PDO atau HTTP 503 sebagai gangguan database.
- `lib/core/services/api_client.dart`
  - Semua permintaan JSON HTTP memiliki timeout 12 detik.
  - Respons HTTP dan JSON divalidasi sebelum diproses.
- `lib/core/services/preferences_service.dart`
  - Menyimpan cache teman berdasarkan ID pengguna.
  - Menyimpan cache notifikasi berdasarkan ID pengguna.
  - Menyimpan cache habit berdasarkan ID pengguna dan tanggal dipilih.
  - Tetap mempertahankan cache profil, pengaturan, dan grup berbagi.
- `HabitProvider.fetchHabits()`, `FriendsProvider.fetchFriends()`, `NotificationProvider.fetchNotifications()`, dan `SharingGroupStore.fetchGroups()`
  - Menampilkan data cache sebagai fallback saat server/internet/database tidak tersedia.
  - Menyimpan pesan kesalahan yang dapat ditampilkan kepada pengguna melalui `errorMessage`.
