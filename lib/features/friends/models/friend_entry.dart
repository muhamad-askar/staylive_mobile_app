import 'package:staylive_mobile_app/features/sharing/sharing_group_store.dart';

class FriendEntry {
  final String id;
  final String name;
  final String handle;
  final String avatarUrl;

  const FriendEntry({
    required this.id,
    required this.name,
    required this.handle,
    required this.avatarUrl,
  });

  factory FriendEntry.fromJson(Map<String, dynamic> item) {
    return FriendEntry(
      id: item['id'].toString(),
      name: (item['name'] ?? 'Pengguna').toString(),
      handle: (item['public_user_code'] ?? '').toString(),
      avatarUrl: item['avatar_url']?.toString() ?? '',
    );
  }

  GroupMember toGroupMember() => GroupMember(
    id: id,
    name: name,
    handle: handle,
    avatarUrl: avatarUrl.isEmpty ? null : avatarUrl,
    completedTasks: 0,
    totalTasks: 3,
  );
}
