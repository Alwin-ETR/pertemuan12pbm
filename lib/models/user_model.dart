class UserModel {
  final String uid;
  final String email;
  final String name;
  final String photoUrl;
  final String fcmToken;
  final DateTime lastLogin;
  final List<String> blockedUsers;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.photoUrl,
    required this.fcmToken,
    required this.lastLogin,
    required this.blockedUsers,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'fcmToken': fcmToken,
      'lastLogin': lastLogin.toIso8601String(),
      'blockedUsers': blockedUsers,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      photoUrl: json['photoUrl'] ?? '',
      fcmToken: json['fcmToken'] ?? '',
      lastLogin: json['lastLogin'] != null 
          ? DateTime.parse(json['lastLogin']) 
          : DateTime.now(),
      blockedUsers: List<String>.from(json['blockedUsers'] ?? []),
    );
  }
}