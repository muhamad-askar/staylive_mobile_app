/// Model data `users`
class UserModel {
  final int? id;
  final String firebaseUid;
  final String? publicUserCode;
  final String email;
  final String name;
  final String? avatarUrl;
  final String? birthDate;
  final String authProvider;
  final String? createdAt;

  UserModel({
    this.id,
    required this.firebaseUid,
    this.publicUserCode,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.birthDate,
    this.authProvider = 'google',
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final parsedId = rawId is int
        ? rawId
        : (rawId != null ? int.tryParse(rawId.toString()) : null);

    return UserModel(
      id: parsedId,
      firebaseUid: (json['firebase_uid'] ?? '').toString(),
      publicUserCode: json['public_user_code']?.toString(),
      email: (json['email'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      avatarUrl: json['avatar_url']?.toString(),
      birthDate: json['birth_date']?.toString(),
      authProvider: (json['auth_provider'] ?? 'google').toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firebase_uid': firebaseUid,
      'public_user_code': publicUserCode,
      'email': email,
      'name': name,
      'avatar_url': avatarUrl,
      'birth_date': birthDate,
      'auth_provider': authProvider,
      'created_at': createdAt,
    };
  }

  UserModel copyWith({
    int? id,
    String? firebaseUid,
    String? publicUserCode,
    String? email,
    String? name,
    String? avatarUrl,
    String? birthDate,
    String? authProvider,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      publicUserCode: publicUserCode ?? this.publicUserCode,
      email: email ?? this.email,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      birthDate: birthDate ?? this.birthDate,
      authProvider: authProvider ?? this.authProvider,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
