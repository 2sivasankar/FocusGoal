class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String timezone; // e.g. "Asia/Kolkata"
  final int currentStreak;
  final int longestStreak;
  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.timezone = 'UTC',
    this.currentStreak = 0,
    this.longestStreak = 0,
  });

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
    'createdAt': DateTime.now().toIso8601String(),
    'currentStreak': currentStreak,
    'longestStreak': longestStreak,
  };
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      timezone: json['timezone'] ?? 'UTC',
      currentStreak: (json['currentStreak'] ?? 0) as int,
      longestStreak: (json['longestStreak'] ?? 0) as int,
    );
  }

  UserModel copyWith({
    String? displayName,
    String? photoUrl,
    String? timezone,
    int? currentStreak,
    int? longestStreak,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      timezone: timezone ?? this.timezone,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
    );
  }
}
