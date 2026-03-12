import 'user.dart';
import 'message.dart';

enum ChatRoomType { direct, group, openChat }

class ChatRoom {
  final String id;
  final String name;
  final ChatRoomType type;
  final List<User> participants;
  final String? thumbnailUrl;
  final Message? lastMessage;
  final int unreadCount;
  final DateTime updatedAt;
  final bool isMuted;
  final bool isPinned;
  final bool isHidden;
  final String? encryptionKeyId;

  const ChatRoom({
    required this.id,
    required this.name,
    required this.type,
    required this.participants,
    this.thumbnailUrl,
    this.lastMessage,
    this.unreadCount = 0,
    required this.updatedAt,
    this.isMuted = false,
    this.isPinned = false,
    this.isHidden = false,
    this.encryptionKeyId,
  });

  String get displayName {
    if (name.isNotEmpty) return name;
    if (type == ChatRoomType.direct && participants.isNotEmpty) {
      return participants.first.displayName;
    }
    return participants.map((p) => p.displayName).join(', ');
  }

  String? get displayThumbnail {
    if (thumbnailUrl != null) return thumbnailUrl;
    if (type == ChatRoomType.direct && participants.isNotEmpty) {
      return participants.first.profileImageUrl;
    }
    return null;
  }

  int get participantCount => participants.length;

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    return ChatRoom(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      type: ChatRoomType.values.firstWhere(
        (e) => e.name == (json['type'] as String? ?? 'direct'),
        orElse: () => ChatRoomType.direct,
      ),
      participants: (json['participants'] as List<dynamic>? ?? [])
          .map((p) => User.fromJson(p as Map<String, dynamic>))
          .toList(),
      thumbnailUrl: json['thumbnailUrl'] as String?,
      lastMessage: json['lastMessage'] != null
          ? Message.fromJson(json['lastMessage'] as Map<String, dynamic>)
          : null,
      unreadCount: json['unreadCount'] as int? ?? 0,
      updatedAt: DateTime.parse(
        json['updatedAt'] as String? ?? DateTime.now().toIso8601String(),
      ),
      isMuted: json['isMuted'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
      isHidden: json['isHidden'] as bool? ?? false,
      encryptionKeyId: json['encryptionKeyId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'participants': participants.map((p) => p.toJson()).toList(),
      'thumbnailUrl': thumbnailUrl,
      'lastMessage': lastMessage?.toJson(),
      'unreadCount': unreadCount,
      'updatedAt': updatedAt.toIso8601String(),
      'isMuted': isMuted,
      'isPinned': isPinned,
      'isHidden': isHidden,
      'encryptionKeyId': encryptionKeyId,
    };
  }

  static List<ChatRoom> get mockList => [
        ChatRoom(
          id: 'room_001',
          name: '',
          type: ChatRoomType.direct,
          participants: [
            const User(
              id: 'u2',
              username: 'minsu',
              displayName: '김민수',
              statusMessage: '오늘도 화이팅!',
            ),
          ],
          unreadCount: 3,
          updatedAt: DateTime.now().subtract(const Duration(minutes: 5)),
          lastMessage: Message(
            id: 'm1',
            roomId: 'room_001',
            senderId: 'u2',
            senderName: '김민수',
            type: MessageType.text,
            content: '오늘 저녁 어때? 😄',
            status: MessageStatus.read,
            createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
        ),
        ChatRoom(
          id: 'room_002',
          name: '개발팀 채팅방',
          type: ChatRoomType.group,
          participants: [
            const User(id: 'u3', username: 'jiyeon', displayName: '박지연'),
            const User(id: 'u4', username: 'hyunwoo', displayName: '이현우'),
            const User(id: 'u5', username: 'soyeon', displayName: '최소연'),
          ],
          unreadCount: 12,
          updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
          lastMessage: Message(
            id: 'm2',
            roomId: 'room_002',
            senderId: 'u3',
            senderName: '박지연',
            type: MessageType.text,
            content: 'PR 리뷰 부탁드려요!',
            status: MessageStatus.delivered,
            createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ),
        ChatRoom(
          id: 'room_003',
          name: '가족방 ❤️',
          type: ChatRoomType.group,
          participants: [
            const User(id: 'u6', username: 'mom', displayName: '엄마'),
            const User(id: 'u7', username: 'dad', displayName: '아빠'),
          ],
          unreadCount: 0,
          updatedAt: DateTime.now().subtract(const Duration(days: 1)),
          lastMessage: Message(
            id: 'm3',
            roomId: 'room_003',
            senderId: 'u6',
            senderName: '엄마',
            type: MessageType.text,
            content: '밥은 먹었어?',
            status: MessageStatus.read,
            createdAt: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ),
      ];
}
