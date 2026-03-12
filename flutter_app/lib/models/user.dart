class User {
  final String id;
  final String username;
  final String displayName;
  final String? profileImageUrl;
  final String? statusMessage;
  final String? backgroundImageUrl;
  final bool isOnline;
  final DateTime? lastSeen;
  final String? phoneNumber;
  final String? email;

  const User({
    required this.id,
    required this.username,
    required this.displayName,
    this.profileImageUrl,
    this.statusMessage,
    this.backgroundImageUrl,
    this.isOnline = false,
    this.lastSeen,
    this.phoneNumber,
    this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      username: json['username'] as String,
      displayName: json['displayName'] as String,
      profileImageUrl: json['profileImageUrl'] as String?,
      statusMessage: json['statusMessage'] as String?,
      backgroundImageUrl: json['backgroundImageUrl'] as String?,
      isOnline: json['isOnline'] as bool? ?? false,
      lastSeen: json['lastSeen'] != null
          ? DateTime.parse(json['lastSeen'] as String)
          : null,
      phoneNumber: json['phoneNumber'] as String?,
      email: json['email'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'displayName': displayName,
      'profileImageUrl': profileImageUrl,
      'statusMessage': statusMessage,
      'backgroundImageUrl': backgroundImageUrl,
      'isOnline': isOnline,
      'lastSeen': lastSeen?.toIso8601String(),
      'phoneNumber': phoneNumber,
      'email': email,
    };
  }

  User copyWith({
    String? displayName,
    String? profileImageUrl,
    String? statusMessage,
    String? backgroundImageUrl,
    bool? isOnline,
    DateTime? lastSeen,
  }) {
    return User(
      id: id,
      username: username,
      displayName: displayName ?? this.displayName,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      statusMessage: statusMessage ?? this.statusMessage,
      backgroundImageUrl: backgroundImageUrl ?? this.backgroundImageUrl,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      phoneNumber: phoneNumber,
      email: email,
    );
  }

  static User get mock => const User(
        id: 'user_001',
        username: 'kokoa_user',
        displayName: '코코아',
        profileImageUrl: null,
        statusMessage: '안녕하세요 👋',
        isOnline: true,
      );
}
