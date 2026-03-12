class AppConstants {
  // App Info
  static const String appName = 'KokoaTalk';
  static const String appVersion = '1.0.0';

  // API Endpoints (AWS API Gateway)
  static const String baseApiUrl =
      'https://your-api-gateway-id.execute-api.ap-northeast-2.amazonaws.com/prod';

  // Chat Server (GoLang UDP)
  static const String chatServerHost = 'your-chat-server-host';
  static const int chatServerPort = 9000;

  // WebSocket (for presence/status)
  static const String wsBaseUrl =
      'wss://your-api-gateway-id.execute-api.ap-northeast-2.amazonaws.com/prod';

  // DynamoDB Table Names
  static const String usersTable = 'kokoa-users';
  static const String chatRoomsTable = 'kokoa-chat-rooms';
  static const String messagesTable = 'kokoa-messages';
  static const String postsTable = 'kokoa-posts';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userDataKey = 'user_data';
  static const String themeKey = 'app_theme';

  // Chat
  static const int maxMessageLength = 10000;
  static const int udpMaxPacketSize = 65507;
  static const int udpEncryptedHeaderSize = 48; // IV(16) + HMAC(32)

  // Pagination
  static const int messagesPageSize = 50;
  static const int roomsPageSize = 30;
  static const int contactsPageSize = 50;
}
