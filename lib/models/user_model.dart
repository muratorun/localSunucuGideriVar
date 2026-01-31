class UserModel {
  UserModel({
    required this.id,
    required this.firebaseUid,
    required this.email,
    required this.displayName,
    required this.avatarUrl,
  });

  final int id;
  final String firebaseUid;
  final String email;
  final String? displayName;
  final String? avatarUrl;

  factory UserModel.fromJson(
    Map<
      String,
      dynamic
    >
    json,
  ) {
    return UserModel(
      id:
          json['id']
              as int,
      firebaseUid:
          json['firebase_uid']
              as String,
      email:
          json['email']
              as String,
      displayName:
          json['display_name']
              as String?,
      avatarUrl:
          json['avatar_url']
              as String?,
    );
  }

  Map<
    String,
    dynamic
  >
  toJson() {
    return {
      'id': id,
      'firebase_uid': firebaseUid,
      'email': email,
      'display_name': displayName,
      'avatar_url': avatarUrl,
    };
  }
}
