import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/user.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final List<User> _contacts = _mockContacts;
  bool _isSearching = false;
  final _searchController = TextEditingController();
  List<User> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = _contacts;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static List<User> get _mockContacts => [
        const User(
            id: 'u1',
            username: 'minsu',
            displayName: '김민수',
            statusMessage: '오늘도 화이팅 💪',
            isOnline: true),
        const User(
            id: 'u2',
            username: 'jiyeon',
            displayName: '박지연',
            statusMessage: '커피 한잔 ☕',
            isOnline: false),
        const User(
            id: 'u3',
            username: 'hyunwoo',
            displayName: '이현우',
            statusMessage: '코딩 중...💻',
            isOnline: true),
        const User(
            id: 'u4',
            username: 'soyeon',
            displayName: '최소연',
            statusMessage: '운동 갔다옴 🏃',
            isOnline: false),
        const User(
            id: 'u5',
            username: 'seojun',
            displayName: '강서준',
            statusMessage: '',
            isOnline: true),
        const User(
            id: 'u6',
            username: 'dahye',
            displayName: '윤다혜',
            statusMessage: '음악 듣는 중 🎵',
            isOnline: false),
        const User(
            id: 'u7',
            username: 'junhyuk',
            displayName: '정준혁',
            statusMessage: '맛있는 거 먹고싶다 🍜',
            isOnline: true),
        const User(
            id: 'u8',
            username: 'yuna',
            displayName: '한유나',
            statusMessage: '주말 반가워 🎉',
            isOnline: false),
      ];

  Map<String, List<User>> get _groupedContacts {
    final Map<String, List<User>> groups = {};
    for (final contact in _filtered) {
      final key = _getGroupKey(contact.displayName);
      groups.putIfAbsent(key, () => []).add(contact);
    }
    return Map.fromEntries(
      groups.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  String _getGroupKey(String name) {
    if (name.isEmpty) return '#';
    final code = name.codeUnitAt(0);
    // Korean characters range
    if (code >= 0xAC00 && code <= 0xD7A3) {
      const initials = [
        'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ',
        'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ'
      ];
      final idx = (code - 0xAC00) ~/ 588;
      return initials[idx];
    }
    if (code >= 65 && code <= 90) return name[0].toUpperCase();
    if (code >= 97 && code <= 122) return name[0].toUpperCase();
    return '#';
  }

  void _onSearch(String query) {
    setState(() {
      _filtered = query.isEmpty
          ? _contacts
          : _contacts
              .where((c) =>
                  c.displayName.contains(query) ||
                  c.username.contains(query.toLowerCase()))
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
            child: ListView(
              children: [
                // Top shortcuts
                _TopShortcuts(),
                // My profile
                _MyProfileCard(),
                // Contacts section header
                const _SectionHeader(title: '친구'),
                // Grouped contacts
                ..._groupedContacts.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _GroupHeader(label: entry.key),
                      ...entry.value.map((c) => _ContactTile(user: c)),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('대화상대'),
      backgroundColor: KokoaColors.appBar,
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded),
          onPressed: () => setState(() => _isSearching = !_isSearching),
        ),
        IconButton(
          icon: const Icon(Icons.person_add_outlined),
          onPressed: _showAddFriend,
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
          hintText: '친구 검색',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {
              _searchController.clear();
              setState(() {
                _isSearching = false;
                _filtered = _contacts;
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

  void _showAddFriend() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddFriendSheet(),
    );
  }
}

class _TopShortcuts extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Shortcut(
            icon: Icons.person_add_rounded,
            label: '친구 추가',
            color: const Color(0xFF5AC8FA),
            onTap: () {},
          ),
          _Shortcut(
            icon: Icons.group_add_rounded,
            label: '그룹 채팅',
            color: const Color(0xFF34C759),
            onTap: () {},
          ),
          _Shortcut(
            icon: Icons.qr_code_scanner_rounded,
            label: 'QR 코드',
            color: const Color(0xFFFF9500),
            onTap: () {},
          ),
          _Shortcut(
            icon: Icons.recommend_rounded,
            label: '추천 친구',
            color: const Color(0xFFFF2D55),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _Shortcut({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: KokoaColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyProfileCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final me = User.mock;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: KokoaColors.primary,
            ),
            child: const Center(child: Text('🍫', style: TextStyle(fontSize: 28))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  me.displayName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                if (me.statusMessage != null && me.statusMessage!.isNotEmpty)
                  Text(
                    me.statusMessage!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: KokoaColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              _ProfileActionButton(
                icon: Icons.chat_bubble_outline_rounded,
                onTap: () {},
              ),
              _ProfileActionButton(
                icon: Icons.video_call_outlined,
                onTap: () {},
              ),
              _ProfileActionButton(
                icon: Icons.more_horiz_rounded,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ProfileActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 22, color: KokoaColors.textSecondary),
      onPressed: onTap,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      padding: const EdgeInsets.all(4),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: KokoaColors.background,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: KokoaColors.textSecondary,
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String label;

  const _GroupHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 8, bottom: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: KokoaColors.textSecondary,
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final User user;

  const _ContactTile({required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Stack(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: KokoaColors.background,
            ),
            child: Center(
              child: Text(
                user.displayName.isNotEmpty ? user.displayName[0] : '?',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: KokoaColors.textSecondary,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          if (user.isOnline)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: KokoaColors.online,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        user.displayName,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      subtitle: user.statusMessage != null && user.statusMessage!.isNotEmpty
          ? Text(
              user.statusMessage!,
              style: const TextStyle(
                  fontSize: 12, color: KokoaColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded,
                size: 20, color: KokoaColors.textSecondary),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.call_outlined,
                size: 20, color: KokoaColors.textSecondary),
            onPressed: () {},
          ),
        ],
      ),
      onTap: () => _showProfile(context),
    );
  }

  void _showProfile(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UserProfileSheet(user: user),
    );
  }
}

class _UserProfileSheet extends StatelessWidget {
  final User user;

  const _UserProfileSheet({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF5AC8FA), Color(0xFF007AFF)],
              ),
            ),
          ),
          // Content
          Column(
            children: [
              const SizedBox(height: 60),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white,
                ),
                child: Center(
                  child: Text(
                    user.displayName.isNotEmpty ? user.displayName[0] : '?',
                    style: const TextStyle(
                        fontSize: 36, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.displayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (user.statusMessage != null && user.statusMessage!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    user.statusMessage!,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
              const Spacer(),
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ActionBtn(
                        icon: Icons.chat_bubble_rounded, label: '채팅', onTap: () {}),
                    _ActionBtn(
                        icon: Icons.call_rounded, label: '음성', onTap: () {}),
                    _ActionBtn(
                        icon: Icons.video_call_rounded, label: '영상', onTap: () {}),
                    _ActionBtn(
                        icon: Icons.more_horiz_rounded, label: '더보기', onTap: () {}),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionBtn(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: KokoaColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: KokoaColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: KokoaColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _AddFriendSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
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
          const Text(
            '친구 추가',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            decoration: InputDecoration(
              hintText: '전화번호 또는 ID 검색',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: KokoaColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.qr_code_scanner_rounded),
            title: const Text('QR 코드로 추가'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.contacts_rounded),
            title: const Text('연락처에서 친구 찾기'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
