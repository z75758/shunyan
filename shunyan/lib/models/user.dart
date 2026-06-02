class AppUser {
  final String uid;
  final String account;
  final String? email;
  final String username;
  final String? avatarUrl;
  final String? bio;
  final DateTime createdAt;
  final DateTime lastSeen;

  /// Alias for uid — used by screens that call `currentUser.id`.
  String get id => uid;

  AppUser({
    required this.uid,
    required this.account,
    this.email,
    required this.username,
    this.avatarUrl,
    this.bio,
    required this.createdAt,
    required this.lastSeen,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] as String,
      account: map['account'] as String,
      email: map['email'] as String?,
      username: map['username'] as String,
      avatarUrl: map['avatar_url'] as String?,
      bio: map['bio'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      lastSeen: DateTime.parse(map['last_seen'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'account': account,
      'email': email,
      'username': username,
      'avatar_url': avatarUrl,
      'bio': bio,
      'created_at': createdAt.toIso8601String(),
      'last_seen': lastSeen.toIso8601String(),
    };
  }

  AppUser copyWith({
    String? username,
    String? avatarUrl,
    String? bio,
    DateTime? lastSeen,
  }) {
    return AppUser(
      uid: uid,
      account: account,
      email: email,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      createdAt: createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}
