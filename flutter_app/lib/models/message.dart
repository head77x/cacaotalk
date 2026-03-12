enum MessageType { text, image, video, audio, file, sticker, emoji, system }

enum MessageStatus { sending, sent, delivered, read, failed }

class Message {
  final String id;
  final String roomId;
  final String senderId;
  final String senderName;
  final String? senderProfileUrl;
  final MessageType type;
  final String content;
  final String? mediaUrl;
  final MessageStatus status;
  final DateTime createdAt;
  final int? readCount;
  final bool isDeleted;
  final String? replyToId;
  final Message? replyTo;

  const Message({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.senderName,
    this.senderProfileUrl,
    required this.type,
    required this.content,
    this.mediaUrl,
    required this.status,
    required this.createdAt,
    this.readCount,
    this.isDeleted = false,
    this.replyToId,
    this.replyTo,
  });

  bool get isSystem => type == MessageType.system;

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      roomId: json['roomId'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      senderProfileUrl: json['senderProfileUrl'] as String?,
      type: MessageType.values.firstWhere(
        (e) => e.name == (json['type'] as String? ?? 'text'),
        orElse: () => MessageType.text,
      ),
      content: json['content'] as String,
      mediaUrl: json['mediaUrl'] as String?,
      status: MessageStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String? ?? 'sent'),
        orElse: () => MessageStatus.sent,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      readCount: json['readCount'] as int?,
      isDeleted: json['isDeleted'] as bool? ?? false,
      replyToId: json['replyToId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomId': roomId,
      'senderId': senderId,
      'senderName': senderName,
      'senderProfileUrl': senderProfileUrl,
      'type': type.name,
      'content': content,
      'mediaUrl': mediaUrl,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'readCount': readCount,
      'isDeleted': isDeleted,
      'replyToId': replyToId,
    };
  }

  Message copyWith({MessageStatus? status, int? readCount}) {
    return Message(
      id: id,
      roomId: roomId,
      senderId: senderId,
      senderName: senderName,
      senderProfileUrl: senderProfileUrl,
      type: type,
      content: content,
      mediaUrl: mediaUrl,
      status: status ?? this.status,
      createdAt: createdAt,
      readCount: readCount ?? this.readCount,
      isDeleted: isDeleted,
      replyToId: replyToId,
      replyTo: replyTo,
    );
  }
}
