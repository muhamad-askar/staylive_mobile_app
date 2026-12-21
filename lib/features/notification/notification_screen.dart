import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/notification/models/app_notification_item.dart';
import 'package:staylive_mobile_app/features/notification/widgets/notification_card.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _userApi = UserApiService();
  List<AppNotificationItem> notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotificationsFromApi();
  }

  Future<void> _fetchNotificationsFromApi() async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final rawData = await _userApi.getNotifications(userId);
      if (!mounted) return;

      setState(() {
        notifications = rawData
            .map<AppNotificationItem>(
              (item) => AppNotificationItem.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      });
    } catch (_) {
      // Abaikan error fetch awal
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleAction(
    AppNotificationItem item,
    String actionLabel,
  ) async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null || item.requestId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data permintaan pertemanan tidak valid.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final decision = actionLabel == 'Diterima' ? 'accept' : 'reject';
    final res = await _userApi.respondFriendRequest(
      userId: userId,
      requestId: item.requestId!,
      decision: decision,
    );

    if (!mounted) return;

    if (res['success'] == true) {
      setState(() {
        item.decisionStatus = actionLabel;
      });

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

  @override
  Widget build(BuildContext context) {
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
        child: _isLoading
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
                itemBuilder: (context, index) => NotificationCard(
                  item: notifications[index],
                  onAction: (label) =>
                      _handleAction(notifications[index], label),
                ),
              ),
      ),
    );
  }
}
