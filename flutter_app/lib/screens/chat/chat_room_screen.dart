import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/chat_room.dart';
import '../../models/message.dart';
import '../../models/user.dart';
import '../../services/chat_service.dart';
import '../../widgets/chat_bubble.dart';

class ChatRoomScreen extends StatefulWidget {
  final ChatRoom room;

  const ChatRoomScreen({super.key, required this.room});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen>
    with WidgetsBindingObserver {
  final _scrollController = ScrollController();
  final _messageController = TextEditingController();
  final _focusNode = FocusNode();
  bool _showEmoji = false;
  bool _showAttachments = false;
  bool _isTyping = false;
  List<Message> _messages = [];
  Timer? _typingTimer;

  // Current user mock
  final User _me = User.mock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadMessages();
    _messageController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    _messageController.dispose();
    _focusNode.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    // Scroll to bottom when keyboard appears
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onTextChanged() {
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () {
      setState(() => _isTyping = false);
    });
    if (!_isTyping) setState(() => _isTyping = true);
  }

  void _loadMessages() {
    setState(() {
      _messages = _generateMockMessages();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  List<Message> _generateMockMessages() {
    final other = widget.room.participants.isNotEmpty
        ? widget.room.participants.first
        : const User(id: 'u2', username: 'friend', displayName: '친구');
    final now = DateTime.now();

    return [
      Message(
        id: '1',
        roomId: widget.room.id,
        senderId: other.id,
        senderName: other.displayName,
        type: MessageType.text,
        content: '안녕! 잘 지내?',
        status: MessageStatus.read,
        createdAt: now.subtract(const Duration(hours: 2, minutes: 30)),
        readCount: 1,
      ),
      Message(
        id: '2',
        roomId: widget.room.id,
        senderId: _me.id,
        senderName: _me.displayName,
        type: MessageType.text,
        content: '응! 잘 지내. 너는?',
        status: MessageStatus.read,
        createdAt: now.subtract(const Duration(hours: 2, minutes: 25)),
        readCount: 1,
      ),
      Message(
        id: '3',
        roomId: widget.room.id,
        senderId: other.id,
        senderName: other.displayName,
        type: MessageType.text,
        content: '나도 잘 지내~ 오늘 뭐해?',
        status: MessageStatus.read,
        createdAt: now.subtract(const Duration(hours: 2, minutes: 20)),
        readCount: 1,
      ),
      Message(
        id: '4',
        roomId: widget.room.id,
        senderId: _me.id,
        senderName: _me.displayName,
        type: MessageType.text,
        content: '집에서 쉬고 있어. 저녁에 뭐 먹을지 고민 중이야 😂',
        status: MessageStatus.read,
        createdAt: now.subtract(const Duration(hours: 1, minutes: 45)),
        readCount: 1,
      ),
      Message(
        id: '5',
        roomId: widget.room.id,
        senderId: other.id,
        senderName: other.displayName,
        type: MessageType.text,
        content: '치킨 어때? 🍗',
        status: MessageStatus.delivered,
        createdAt: now.subtract(const Duration(minutes: 10)),
        readCount: 0,
      ),
      Message(
        id: '6',
        roomId: widget.room.id,
        senderId: other.id,
        senderName: other.displayName,
        type: MessageType.text,
        content: '같이 먹자!',
        status: MessageStatus.delivered,
        createdAt: now.subtract(const Duration(minutes: 9)),
        readCount: 0,
      ),
    ];
  }

  void _scrollToBottom({bool animated = false}) {
    if (!_scrollController.hasClients) return;
    if (animated) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final msg = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      roomId: widget.room.id,
      senderId: _me.id,
      senderName: _me.displayName,
      type: MessageType.text,
      content: text,
      status: MessageStatus.sending,
      createdAt: DateTime.now(),
    );

    setState(() => _messages.add(msg));
    _messageController.clear();

    // Simulate send via UDP chat service
    final chatService = context.read<ChatService>();
    chatService.sendMessage(widget.room.id, text).then((_) {
      final idx = _messages.indexWhere((m) => m.id == msg.id);
      if (idx >= 0 && mounted) {
        setState(() {
          _messages[idx] = msg.copyWith(status: MessageStatus.sent);
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToBottom(animated: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB2C8D8), // KakaoTalk default chat bg
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                _focusNode.unfocus();
                setState(() {
                  _showEmoji = false;
                  _showAttachments = false;
                });
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _messages.length,
                itemBuilder: (ctx, i) {
                  final msg = _messages[i];
                  final isMe = msg.senderId == _me.id;
                  final showDate = i == 0 ||
                      !_isSameDay(
                          _messages[i - 1].createdAt, msg.createdAt);
                  final showSender = !isMe &&
                      (i == 0 ||
                          _messages[i - 1].senderId != msg.senderId ||
                          showDate);

                  return Column(
                    children: [
                      if (showDate) _DateDivider(date: msg.createdAt),
                      ChatBubble(
                        message: msg,
                        isMe: isMe,
                        showSender: showSender,
                        showTime: i == _messages.length - 1 ||
                            _messages[i + 1].senderId != msg.senderId ||
                            !_isSameMinute(
                                msg.createdAt, _messages[i + 1].createdAt),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          if (_showAttachments) _AttachmentPanel(onSelect: (_) {}),
          _buildInputBar(),
          if (_showEmoji) _buildEmojiPanel(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final title = widget.room.displayName;
    final participantCount = widget.room.participantCount;

    return AppBar(
      backgroundColor: const Color(0xFFB2C8D8),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (participantCount > 2)
            Text(
              '$participantCount명',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded, color: Colors.white),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white),
          onPressed: () => _showRoomDrawer(),
        ),
      ],
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              icon: Icon(
                _showEmoji
                    ? Icons.keyboard_rounded
                    : Icons.sentiment_satisfied_alt_outlined,
                color: KokoaColors.textSecondary,
              ),
              onPressed: () {
                setState(() {
                  _showEmoji = !_showEmoji;
                  _showAttachments = false;
                  if (_showEmoji) _focusNode.unfocus();
                });
              },
            ),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 120),
                decoration: BoxDecoration(
                  color: KokoaColors.background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  controller: _messageController,
                  focusNode: _focusNode,
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: '메시지를 입력하세요',
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  onTap: () => setState(() {
                    _showEmoji = false;
                    _showAttachments = false;
                  }),
                ),
              ),
            ),
            IconButton(
              icon: Icon(
                _showAttachments ? Icons.close_rounded : Icons.add_circle_outline_rounded,
                color: KokoaColors.textSecondary,
              ),
              onPressed: () {
                setState(() {
                  _showAttachments = !_showAttachments;
                  _showEmoji = false;
                  if (_showAttachments) _focusNode.unfocus();
                });
              },
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _messageController,
              builder: (_, value, __) {
                final hasText = value.text.trim().isNotEmpty;
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: hasText
                      ? IconButton(
                          key: const ValueKey('send'),
                          icon: const Icon(
                            Icons.send_rounded,
                            color: KokoaColors.primary,
                          ),
                          onPressed: _sendMessage,
                        )
                      : IconButton(
                          key: const ValueKey('mic'),
                          icon: const Icon(
                            Icons.mic_outlined,
                            color: KokoaColors.textSecondary,
                          ),
                          onPressed: () {},
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmojiPanel() {
    return Container(
      height: 280,
      color: Colors.white,
      child: const Center(
        child: Text('이모티콘 패널', style: TextStyle(color: KokoaColors.textHint)),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isSameMinute(DateTime a, DateTime b) =>
      _isSameDay(a, b) && a.hour == b.hour && a.minute == b.minute;

  void _showRoomDrawer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RoomInfoSheet(room: widget.room),
    );
  }
}

class _DateDivider extends StatelessWidget {
  final DateTime date;

  const _DateDivider({required this.date});

  @override
  Widget build(BuildContext context) {
    final text =
        '${date.year}년 ${date.month}월 ${date.day}일 ${_weekday(date.weekday)}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
      ),
    );
  }

  String _weekday(int w) {
    const days = ['월', '화', '수', '목', '금', '토', '일'];
    return days[w - 1];
  }
}

class _AttachmentPanel extends StatelessWidget {
  final ValueChanged<String> onSelect;

  const _AttachmentPanel({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.image_rounded, '사진'),
      (Icons.videocam_rounded, '동영상'),
      (Icons.insert_drive_file_rounded, '파일'),
      (Icons.location_on_rounded, '위치'),
      (Icons.contacts_rounded, '연락처'),
      (Icons.calendar_today_rounded, '일정'),
      (Icons.music_note_rounded, '음악'),
      (Icons.live_tv_rounded, '라이브'),
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        physics: const NeverScrollableScrollPhysics(),
        children: items.map((item) {
          return InkWell(
            onTap: () => onSelect(item.$2),
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: KokoaColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.$1, color: KokoaColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  item.$2,
                  style: const TextStyle(
                      fontSize: 11, color: KokoaColors.textSecondary),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RoomInfoSheet extends StatelessWidget {
  final ChatRoom room;

  const _RoomInfoSheet({required this.room});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (_, controller) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: KokoaColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              room.displayName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '${room.participantCount}명',
              style: const TextStyle(color: KokoaColors.textSecondary),
            ),
            const Divider(height: 32),
            Expanded(
              child: ListView(
                controller: controller,
                children: [
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('알림 설정'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_library_outlined),
                    title: const Text('사진/동영상'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.search_rounded),
                    title: const Text('대화 검색'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.exit_to_app_rounded,
                        color: Colors.red),
                    title: const Text('채팅방 나가기',
                        style: TextStyle(color: Colors.red)),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
