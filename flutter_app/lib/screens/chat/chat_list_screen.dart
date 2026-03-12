import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../config/theme.dart';
import '../../models/chat_room.dart';
import '../../models/message.dart';
import 'chat_room_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final List<ChatRoom> _rooms = ChatRoom.mockList;
  bool _isSearching = false;
  final _searchController = TextEditingController();
  List<ChatRoom> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = _rooms;
    timeago.setLocaleMessages('ko', timeago.KoMessages());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() {
      _filtered = query.isEmpty
          ? _rooms
          : _rooms
              .where((r) =>
                  r.displayName.toLowerCase().contains(query.toLowerCase()))
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          if (_isSearching) _buildSearchBar(),
          Expanded(
            child: _filtered.isEmpty
                ? _buildEmpty()
                : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (ctx, i) => _ChatRoomTile(room: _filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('채팅'),
      backgroundColor: KokoaColors.appBar,
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded),
          onPressed: () => setState(() => _isSearching = !_isSearching),
        ),
        IconButton(
          icon: const Icon(Icons.add_comment_outlined),
          onPressed: _showNewChatOptions,
        ),
        IconButton(
          icon: const Icon(Icons.more_vert_rounded),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: '채팅방 검색',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {
              _searchController.clear();
              setState(() {
                _isSearching = false;
                _filtered = _rooms;
              });
            },
          ),
          filled: true,
          fillColor: KokoaColors.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
        onChanged: _onSearch,
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline_rounded,
              size: 64, color: KokoaColors.textHint),
          SizedBox(height: 16),
          Text(
            '채팅방이 없습니다',
            style: TextStyle(color: KokoaColors.textSecondary, fontSize: 16),
          ),
        ],
      ),
    );
  }

  void _showNewChatOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NewChatSheet(),
    );
  }
}

class _ChatRoomTile extends StatelessWidget {
  final ChatRoom room;

  const _ChatRoomTile({required this.room});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ChatRoomScreen(room: room)),
        );
      },
      onLongPress: () => _showRoomOptions(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _buildAvatar(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                room.displayName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (room.participantCount > 2) ...[
                              const SizedBox(width: 4),
                              Text(
                                '${room.participantCount}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: KokoaColors.textSecondary,
                                ),
                              ),
                            ],
                            if (room.isMuted) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.volume_off_outlined,
                                  size: 14, color: KokoaColors.textHint),
                            ],
                          ],
                        ),
                      ),
                      Text(
                        _formatTime(room.updatedAt),
                        style: const TextStyle(
                          fontSize: 11,
                          color: KokoaColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          room.lastMessage?.isDeleted == true
                              ? '삭제된 메시지입니다'
                              : (room.lastMessage?.content ?? ''),
                          style: const TextStyle(
                            fontSize: 13,
                            color: KokoaColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (room.unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: KokoaColors.unread,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            room.unreadCount > 999
                                ? '999+'
                                : '${room.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    if (room.type == ChatRoomType.group && room.participants.length > 1) {
      return _GroupAvatar(participants: room.participants);
    }
    return _SingleAvatar(
      imageUrl: room.displayThumbnail,
      name: room.displayName,
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return '방금';
    if (diff.inHours < 1) return '${diff.inMinutes}분 전';
    if (diff.inDays < 1) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
    if (diff.inDays < 7) return '${diff.inDays}일 전';
    return '${time.month}/${time.day}';
  }

  void _showRoomOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RoomOptionsSheet(room: room),
    );
  }
}

class _SingleAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;

  const _SingleAvatar({this.imageUrl, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: KokoaColors.background,
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null
          ? Image.network(imageUrl!, fit: BoxFit.cover)
          : Center(
              child: Text(
                name.isNotEmpty ? name[0] : '?',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: KokoaColors.textSecondary,
                ),
              ),
            ),
    );
  }
}

class _GroupAvatar extends StatelessWidget {
  final List<dynamic> participants;

  const _GroupAvatar({required this.participants});

  @override
  Widget build(BuildContext context) {
    final shown = participants.take(4).toList();
    return SizedBox(
      width: 52,
      height: 52,
      child: GridView.count(
        crossAxisCount: shown.length <= 2 ? 2 : 2,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        children: shown.map((p) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: KokoaColors.background,
            ),
            child: Center(
              child: Text(
                p.displayName.isNotEmpty ? p.displayName[0] : '?',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NewChatSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: KokoaColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          _SheetItem(
            icon: Icons.people_rounded,
            label: '일반 채팅',
            onTap: () => Navigator.pop(context),
          ),
          _SheetItem(
            icon: Icons.group_add_rounded,
            label: '그룹 채팅',
            onTap: () => Navigator.pop(context),
          ),
          _SheetItem(
            icon: Icons.public_rounded,
            label: '오픈 채팅',
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SheetItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SheetItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: KokoaColors.primary.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF3D2008)),
      ),
      title: Text(label),
      onTap: onTap,
    );
  }
}

class _RoomOptionsSheet extends StatelessWidget {
  final ChatRoom room;

  const _RoomOptionsSheet({required this.room});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
          ListTile(
            leading: const Icon(Icons.push_pin_outlined),
            title: Text(room.isPinned ? '상단 고정 해제' : '상단 고정'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(
                room.isMuted ? Icons.volume_up_outlined : Icons.volume_off_outlined),
            title: Text(room.isMuted ? '알림 켜기' : '알림 끄기'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.exit_to_app_rounded, color: Colors.red),
            title: const Text('채팅방 나가기',
                style: TextStyle(color: Colors.red)),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
