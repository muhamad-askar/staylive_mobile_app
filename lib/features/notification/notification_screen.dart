import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/friends/providers/friends_provider.dart';
import 'package:staylive_mobile_app/features/notification/models/app_notification_item.dart';
import 'package:staylive_mobile_app/features/notification/providers/notification_provider.dart';
import 'package:staylive_mobile_app/features/notification/widgets/notification_card.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchNotificationsFromApi();
    });
  }

  Future<void> _fetchNotificationsFromApi() async {
    final userId = context.read<AuthProvider>().user?.id;
    final provider = context.read<NotificationProvider>();
    await provider.fetchNotifications(userId);
    if (userId != null) {
      await provider.markAllRead(userId);
    }
  }

  Future<void> _handleAction(
    AppNotificationItem item,
    String actionLabel,
  ) async {
    final userId = context.read<AuthProvider>().user?.id;
    final res = await context.read<NotificationProvider>().respondToRequest(
      userId: userId,
      item: item,
      actionLabel: actionLabel,
    );

    if (!mounted) return;

    if (res['success'] == true) {
      if (actionLabel == 'Diterima' && userId != null) {
        context.read<FriendsProvider>().fetchFriends(userId);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$actionLabel ${item.categoryLabel.toLowerCase()} dari ${item.handle}',
          ),
          backgroundColor: actionLabel == 'Diterima'
              ? AppColors.primaryBlue
              : AppColors.textMuted,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal memproses notifikasi.'),
          backgroundColor: AppColors.dangerRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openNotificationTarget(AppNotificationItem item) {
    if ((item.type == NotificationType.groupInvite ||
            item.type == NotificationType.habitReminder) &&
        item.groupId != null) {
      context.read<SharingGroupStore>().pendingSelectedGroupId = item.groupId
          .toString();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SharingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();
    final notifications = notificationProvider.notifications;
    final isLoading = notificationProvider.isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomAppBar(
        title: 'Notifikasi',
        showBack: true,
        showNotif: false,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchNotificationsFromApi,
        color: AppColors.primaryBlue,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : notifications.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 48,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Belum ada notifikasi baru.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                itemCount: notifications.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  return InkWell(
                    onTap: () => _openNotificationTarget(item),
                    borderRadius: BorderRadius.circular(20),
                    child: NotificationCard(
                      item: item,
                      onAction: (label) => _handleAction(item, label),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
