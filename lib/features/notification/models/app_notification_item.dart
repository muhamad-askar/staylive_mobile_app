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

  factory AppNotificationItem.fromJson(Map<String, dynamic> item) {
    final typeStr = item['type']?.toString() ?? '';
    final reqStatus = item['request_status']?.toString();
    final actorName = item['actor_name']?.toString() ?? '';
    final actorCode = item['actor_code']?.toString() ?? '';

    var notifType = NotificationType.joinRequest;
    var categoryLabel = 'PERMINTAAN PERTEMANAN';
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
  }
}
