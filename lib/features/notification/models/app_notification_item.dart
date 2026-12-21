enum NotificationType {
  joinRequest,
  friendAccepted,
  wave,
  groupInvite,
  habitReminder,
}

class AppNotificationItem {
  final String id;
  final int? requestId;
  final int? groupId;
  final int? sharedHabitId;
  final NotificationType type;
  final String categoryLabel;
  final String handle;
  final String? subtitleQuote;
  final String? avatarUrl;
  final bool isRead;
  String? decisionStatus; // null: menunggu aksi, 'Diterima', 'Ditolak'

  AppNotificationItem({
    required this.id,
    this.requestId,
    this.groupId,
    this.sharedHabitId,
    required this.type,
    required this.categoryLabel,
    required this.handle,
    this.subtitleQuote,
    this.avatarUrl,
    this.isRead = false,
    this.decisionStatus,
  });

  factory AppNotificationItem.fromJson(Map<String, dynamic> item) {
    final typeStr = item['type']?.toString() ?? '';
    final reqStatus = item['request_status']?.toString();
    final actorName = item['actor_name']?.toString() ?? '';
    final actorCode = item['actor_code']?.toString() ?? '';
    final serverMessage = item['message']?.toString().trim();
    final groupName = item['group_name']?.toString().trim();
    final habitTitle = item['shared_habit_title']?.toString().trim();

    var notifType = NotificationType.joinRequest;
    var categoryLabel = 'PERMINTAAN PERTEMANAN';
    String? subtitleQuote =
        (serverMessage != null && serverMessage.isNotEmpty)
        ? serverMessage
        : null;

    if (typeStr == 'pertemanan_diterima') {
      notifType = NotificationType.friendAccepted;
      categoryLabel = 'PERTEMANAN DITERIMA';
      subtitleQuote ??= 'Menerima permintaan pertemananmu';
    } else if (typeStr == 'sapaan') {
      notifType = NotificationType.wave;
      categoryLabel = 'SAPAAN TEMAN';
      subtitleQuote ??= 'Menyapamu di StayLive';
    } else if (typeStr == 'undangan_grup') {
      notifType = NotificationType.groupInvite;
      categoryLabel = 'UNDANGAN GRUP';
      subtitleQuote ??= (groupName != null && groupName.isNotEmpty)
          ? 'Mengundangmu ke grup "$groupName"'
          : 'Mengundangmu ke sebuah grup';
    } else if (typeStr == 'pengingat_habit') {
      notifType = NotificationType.habitReminder;
      categoryLabel = 'PENGINGAT HABIT';
      subtitleQuote ??= (habitTitle != null && habitTitle.isNotEmpty)
          ? 'Mengingatkan "$habitTitle"'
          : 'Mengingatkan kebiasaan bersama';
    }

    String? decision;
    if (reqStatus == 'diterima') {
      decision = 'Diterima';
    } else if (reqStatus == 'ditolak') {
      decision = 'Ditolak';
    }

    int? parseNullableInt(Object? raw) {
      if (raw is int) return raw;
      if (raw != null) return int.tryParse(raw.toString());
      return null;
    }

    final displayName = actorName.isNotEmpty
        ? (actorCode.isNotEmpty ? '$actorName ($actorCode)' : actorName)
        : (actorCode.isNotEmpty ? actorCode : 'Pengguna');

    final rawRead = item['is_read'];
    final isRead = rawRead == true || rawRead == 1 || rawRead == '1';

    return AppNotificationItem(
      id: item['id'].toString(),
      requestId: parseNullableInt(item['friend_request_id']),
      groupId: parseNullableInt(item['group_id']),
      sharedHabitId: parseNullableInt(item['shared_habit_id']),
      type: notifType,
      categoryLabel: categoryLabel,
      handle: displayName,
      subtitleQuote: subtitleQuote,
      avatarUrl: item['actor_avatar_url']?.toString(),
      isRead: isRead,
      decisionStatus: decision,
    );
  }
}
