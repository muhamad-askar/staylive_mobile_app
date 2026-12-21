import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';

enum NotificationType { joinRequest, friendAccepted, wave }

class AppNotificationItem {
  final String id;
  final int? requestId;
  final NotificationType type;
  final String categoryLabel;
  final String handle;
  final String? subtitleQuote;
  final String? avatarUrl;
  String? decisionStatus; // null: menunggu aksi, 'Diterima', 'Ditolak'

  AppNotificationItem({
    required this.id,
    this.requestId,
    required this.type,
    required this.categoryLabel,
    required this.handle,
    this.subtitleQuote,
    this.avatarUrl,
    this.decisionStatus,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotificationItem> notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotificationsFromApi();
  }

  Future<void> _fetchNotificationsFromApi() async {
    final currentUser = context.read<AuthProvider>().user;
    if (currentUser?.id == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final rawData = await UserApiService().getNotifications(currentUser!.id!);
      if (!mounted) return;

      setState(() {
        notifications = rawData.map((item) {
          final typeStr = item['type']?.toString() ?? '';
          final reqStatus = item['request_status']?.toString();
          final actorName = item['actor_name']?.toString() ?? '';
          final actorCode = item['actor_code']?.toString() ?? '';

          NotificationType notifType = NotificationType.joinRequest;
          String categoryLabel = 'PERMINTAAN PERTEMANAN';
          String? subtitleQuote;

          if (typeStr == 'pertemanan_diterima') {
            notifType = NotificationType.friendAccepted;
            categoryLabel = 'PERTEMANAN DITERIMA';
            subtitleQuote = 'Menerima permintaan pertemananmu';
          } else if (typeStr == 'sapaan') {
            notifType = NotificationType.wave;
            categoryLabel = 'SAPAAN TEMAN';
            subtitleQuote = 'Menyapamu di StayLive';
          }

          String? decision;
          if (reqStatus == 'diterima') {
            decision = 'Diterima';
          } else if (reqStatus == 'ditolak') {
            decision = 'Ditolak';
          }

          final reqIdRaw = item['friend_request_id'];
          final parsedReqId = reqIdRaw is int
              ? reqIdRaw
              : (reqIdRaw != null ? int.tryParse(reqIdRaw.toString()) : null);

          final displayName = actorName.isNotEmpty
              ? (actorCode.isNotEmpty ? '$actorName ($actorCode)' : actorName)
              : (actorCode.isNotEmpty ? actorCode : 'Pengguna');

          return AppNotificationItem(
            id: item['id'].toString(),
            requestId: parsedReqId,
            type: notifType,
            categoryLabel: categoryLabel,
            handle: displayName,
            subtitleQuote: subtitleQuote,
            avatarUrl: item['actor_avatar_url']?.toString(),
            decisionStatus: decision,
          );
        }).toList();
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
    final currentUser = context.read<AuthProvider>().user;
    if (currentUser?.id == null || item.requestId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data permintaan pertemanan tidak valid.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final decision = actionLabel == 'Diterima' ? 'accept' : 'reject';
    final res = await UserApiService().respondFriendRequest(
      userId: currentUser!.id!,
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
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  return _buildNotificationCard(item);
                },
              ),
      ),
    );
  }

  Widget _buildNotificationCard(AppNotificationItem item) {
    final hasSubtitle =
        item.subtitleQuote != null && item.subtitleQuote!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: hasSubtitle
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: hasSubtitle ? 4 : 0),
            child: CircleAvatar(
              radius: 25,
              backgroundColor: AppColors.softBlueBg,
              backgroundImage:
                  (item.avatarUrl != null && item.avatarUrl!.isNotEmpty)
                  ? NetworkImage(item.avatarUrl!)
                  : null,
              child: (item.avatarUrl == null || item.avatarUrl!.isEmpty)
                  ? const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.primaryBlue,
                      size: 25,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.categoryLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.handle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                if (hasSubtitle) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.subtitleQuote!,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (item.decisionStatus != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: item.decisionStatus == 'Diterima'
                    ? AppColors.primaryBlue.withValues(alpha: 0.12)
                    : AppColors.neutralButtonBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                item.decisionStatus!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: item.decisionStatus == 'Diterima'
                      ? AppColors.primaryBlue
                      : AppColors.textMuted,
                ),
              ),
            )
          else if (item.type == NotificationType.joinRequest)
            Padding(
              padding: EdgeInsets.only(top: hasSubtitle ? 8 : 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 38,
                    child: ElevatedButton(
                      onPressed: () => _handleAction(item, 'Diterima'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Terima',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 38,
                    child: ElevatedButton(
                      onPressed: () => _handleAction(item, 'Ditolak'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.neutralButtonBg,
                        foregroundColor: AppColors.textMuted,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Tolak',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
