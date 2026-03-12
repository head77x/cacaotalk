import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/message.dart';

class ChatBubble extends StatelessWidget {
  final Message message;
  final bool isMe;
  final bool showSender;
  final bool showTime;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.showSender = false,
    this.showTime = true,
  });

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) return _SystemMessage(content: message.content);

    return Padding(
      padding: EdgeInsets.only(
        left: isMe ? 60 : 12,
        right: isMe ? 12 : 60,
        top: showSender ? 8 : 2,
        bottom: 2,
      ),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            if (showSender)
              _Avatar(
                name: message.senderName,
                imageUrl: message.senderProfileUrl,
              )
            else
              const SizedBox(width: 40),
            const SizedBox(width: 8),
          ],
          Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (!isMe && showSender)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4, left: 2),
                  child: Text(
                    message.senderName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: KokoaColors.textPrimary,
                    ),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (isMe && showTime)
                    _TimeAndStatus(message: message, isMe: isMe),
                  if (isMe) const SizedBox(width: 4),
                  _BubbleContent(message: message, isMe: isMe),
                  if (!isMe) const SizedBox(width: 4),
                  if (!isMe && showTime)
                    _TimeAndStatus(message: message, isMe: isMe),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final String? imageUrl;

  const _Avatar({required this.name, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: KokoaColors.background,
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null
          ? Image.network(imageUrl!, fit: BoxFit.cover)
          : Center(
              child: Text(
                name.isNotEmpty ? name[0] : '?',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: KokoaColors.textSecondary,
                ),
              ),
            ),
    );
  }
}

class _BubbleContent extends StatelessWidget {
  final Message message;
  final bool isMe;

  const _BubbleContent({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    switch (message.type) {
      case MessageType.image:
        return _ImageBubble(message: message, isMe: isMe);
      case MessageType.sticker:
        return _StickerBubble(message: message);
      default:
        return _TextBubble(message: message, isMe: isMe);
    }
  }
}

class _TextBubble extends StatelessWidget {
  final Message message;
  final bool isMe;

  const _TextBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.65,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isMe ? KokoaColors.bubbleMine : KokoaColors.bubbleOther,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(4),
          bottomRight:
              isMe ? const Radius.circular(4) : const Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        message.content,
        style: TextStyle(
          fontSize: 14,
          color: isMe ? KokoaColors.bubbleMineText : KokoaColors.bubbleOtherText,
          height: 1.4,
        ),
      ),
    );
  }
}

class _ImageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;

  const _ImageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        message.mediaUrl ?? '',
        width: 200,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 200,
          height: 200,
          color: KokoaColors.background,
          child: const Icon(Icons.broken_image_outlined,
              color: KokoaColors.textHint),
        ),
      ),
    );
  }
}

class _StickerBubble extends StatelessWidget {
  final Message message;

  const _StickerBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Text(message.content, style: const TextStyle(fontSize: 60));
  }
}

class _TimeAndStatus extends StatelessWidget {
  final Message message;
  final bool isMe;

  const _TimeAndStatus({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final time = message.createdAt;
    final timeStr =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    return Column(
      crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isMe && message.readCount != null && message.readCount == 0)
          const Text('1', style: TextStyle(fontSize: 10, color: KokoaColors.primary)),
        Text(
          timeStr,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white70,
          ),
        ),
        if (isMe) _buildStatus(),
      ],
    );
  }

  Widget _buildStatus() {
    switch (message.status) {
      case MessageStatus.sending:
        return const SizedBox(
          width: 10,
          height: 10,
          child: CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white70),
        );
      case MessageStatus.sent:
        return const Icon(Icons.check, size: 12, color: Colors.white70);
      case MessageStatus.delivered:
        return const Icon(Icons.done_all, size: 12, color: Colors.white70);
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 12, color: KokoaColors.primary);
      case MessageStatus.failed:
        return const Icon(Icons.error_outline, size: 12, color: Colors.red);
    }
  }
}

class _SystemMessage extends StatelessWidget {
  final String content;

  const _SystemMessage({required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            content,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
      ),
    );
  }
}
