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
