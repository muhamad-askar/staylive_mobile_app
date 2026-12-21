import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'package:staylive_mobile_app/core/services/preferences_service.dart';
import 'package:staylive_mobile_app/features/auth/login_screen.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/friends/providers/friends_provider.dart';
import 'package:staylive_mobile_app/features/habit/habit_screen.dart';
import 'package:staylive_mobile_app/features/habit/providers/habit_provider.dart';
import 'package:staylive_mobile_app/features/notification/providers/notification_provider.dart';
import 'package:staylive_mobile_app/features/setting/providers/settings_provider.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await PreferencesService.init();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, SettingsProvider>(
          create: (_) => SettingsProvider(),
          update: (_, auth, settings) =>
              (settings ?? SettingsProvider())..syncUser(auth.user?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, SharingGroupStore>(
          create: (_) => SharingGroupStore(),
          update: (_, auth, sharing) =>
              (sharing ?? SharingGroupStore())..syncUser(auth.user?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, HabitProvider>(
          create: (_) => HabitProvider(),
          update: (_, auth, habits) =>
              (habits ?? HabitProvider())..syncUser(auth.user?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, FriendsProvider>(
          create: (_) => FriendsProvider(),
          update: (_, auth, friends) =>
              (friends ?? FriendsProvider())..syncUser(auth.user?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, NotificationProvider>(
          create: (_) => NotificationProvider(),
          update: (_, auth, notifications) =>
              (notifications ?? NotificationProvider())..syncUser(auth.user?.id),
        ),
      ],
      child: const Main(),
    ),
  );
}

class Main extends StatelessWidget {
  const Main({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StayLive',
      debugShowCheckedModeBanner: false,
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (auth.isAuthenticated) {
            return const HabitTrackerScreen();
          }

          return const LoginScreen();
        },
      ),
    );
  }
}
