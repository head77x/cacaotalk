import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/post.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _DiscoverMenu(),
          const Divider(height: 1),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _FeedTab(),
                _LiveTab(),
                _MusicTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: KokoaColors.primary,
        foregroundColor: KokoaColors.textPrimary,
        onPressed: _showNewPost,
        child: const Icon(Icons.edit_rounded),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('발견'),
      backgroundColor: KokoaColors.appBar,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.search_rounded),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: KokoaColors.textPrimary,
        unselectedLabelColor: KokoaColors.textSecondary,
        indicatorColor: KokoaColors.primary,
        indicatorWeight: 3,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        tabs: const [
          Tab(text: '피드'),
          Tab(text: '라이브'),
          Tab(text: '음악'),
        ],
      ),
    );
  }

  void _showNewPost() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _NewPostSheet(),
    );
  }
}

class _DiscoverMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      (_LiveIcon(), '라이브', Colors.red),
      (_MusicIcon(), '음악', const Color(0xFF5AC8FA)),
      (const Icon(Icons.local_offer_rounded, color: Colors.white), '쇼핑',
          const Color(0xFFFF9500)),
      (const Icon(Icons.games_rounded, color: Colors.white), '게임',
          const Color(0xFF34C759)),
      (const Icon(Icons.newspaper_rounded, color: Colors.white), '뉴스',
          const Color(0xFF007AFF)),
      (const Icon(Icons.local_movies_rounded, color: Colors.white), '영상',
          const Color(0xFF5856D6)),
      (const Icon(Icons.restaurant_rounded, color: Colors.white), '음식',
          const Color(0xFFFF2D55)),
      (const Icon(Icons.more_horiz_rounded, color: Colors.white), '더보기',
          KokoaColors.textSecondary),
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: items.map((item) {
          return _DiscoverMenuItem(
            icon: item.$1,
            label: item.$2,
            color: item.$3,
          );
        }).toList(),
      ),
    );
  }
}

class _DiscoverMenuItem extends StatelessWidget {
  final Widget icon;
  final String label;
  final Color color;

  const _DiscoverMenuItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: icon),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 10, color: KokoaColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.live_tv_rounded, color: Colors.white);
  }
}

class _MusicIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.music_note_rounded, color: Colors.white);
  }
}

class _FeedTab extends StatefulWidget {
  @override
  State<_FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<_FeedTab> {
  final List<Post> _posts = _mockPosts;

  static List<Post> get _mockPosts => [
        Post(
          id: 'p1',
          authorId: 'u2',
          authorName: '김민수',
          type: PostType.text,
          content: '오늘 날씨 너무 좋다 ☀️ 한강 나와있어요~',
          likeCount: 42,
          commentCount: 8,
          isLiked: false,
          createdAt: DateTime.now().subtract(const Duration(minutes: 20)),
        ),
        Post(
          id: 'p2',
          authorId: 'u3',
          authorName: '박지연',
          type: PostType.image,
          content: '오늘 점심 먹은 파스타 🍝',
          mediaUrls: ['https://picsum.photos/400/300?random=1'],
          likeCount: 89,
          commentCount: 15,
          isLiked: true,
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        Post(
          id: 'p3',
          authorId: 'u4',
          authorName: '이현우',
          type: PostType.text,
          content: '새 프로젝트 시작했어요! 열심히 해보겠습니다 💻🔥',
          likeCount: 23,
          commentCount: 5,
          isLiked: false,
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: _posts.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 8, thickness: 8, color: KokoaColors.background),
      itemBuilder: (ctx, i) => _PostCard(post: _posts[i]),
    );
  }
}

class _PostCard extends StatefulWidget {
  final Post post;

  const _PostCard({required this.post});

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  late bool _isLiked;
  late int _likeCount;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.isLiked;
    _likeCount = widget.post.likeCount;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: KokoaColors.background,
                ),
                child: Center(
                  child: Text(
                    widget.post.authorName[0],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.post.authorName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _formatTime(widget.post.createdAt),
                      style: const TextStyle(
                          fontSize: 11, color: KokoaColors.textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_horiz_rounded),
                onPressed: () {},
              ),
            ],
          ),
          // Content
          if (widget.post.content != null) ...[
            const SizedBox(height: 12),
            Text(widget.post.content!, style: const TextStyle(fontSize: 14)),
          ],
          // Media
          if (widget.post.mediaUrls.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                widget.post.mediaUrls.first,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
          ],
          // Actions
          const SizedBox(height: 12),
          Row(
            children: [
              InkWell(
                onTap: () => setState(() {
                  _isLiked = !_isLiked;
                  _likeCount += _isLiked ? 1 : -1;
                }),
                child: Row(
                  children: [
                    Icon(
                      _isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20,
                      color: _isLiked ? Colors.red : KokoaColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$_likeCount',
                      style: const TextStyle(
                          fontSize: 13, color: KokoaColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              InkWell(
                onTap: () {},
                child: Row(
                  children: [
                    const Icon(Icons.chat_bubble_outline_rounded,
                        size: 20, color: KokoaColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.post.commentCount}',
                      style: const TextStyle(
                          fontSize: 13, color: KokoaColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.share_outlined,
                    size: 20, color: KokoaColors.textSecondary),
                onPressed: () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return '방금';
    if (diff.inMinutes < 60) return '${diff.inMinutes}분 전';
    if (diff.inHours < 24) return '${diff.inHours}시간 전';
    return '${diff.inDays}일 전';
  }
}

class _LiveTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          '지금 라이브 중',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.75,
          ),
          itemCount: 6,
          itemBuilder: (ctx, i) => _LiveCard(index: i),
        ),
      ],
    );
  }
}

class _LiveCard extends StatelessWidget {
  final int index;

  const _LiveCard({required this.index});

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFF5856D6),
      const Color(0xFFFF2D55),
      const Color(0xFF34C759),
      const Color(0xFFFF9500),
      const Color(0xFF5AC8FA),
      const Color(0xFF007AFF),
    ];
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: colors[index % colors.length],
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        Positioned(
          top: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'LIVE',
              style: TextStyle(
                  color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withOpacity(0.7), Colors.transparent],
              ),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '라이브 방송 ${index + 1}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
                Row(
                  children: [
                    const Icon(Icons.visibility, color: Colors.white, size: 12),
                    const SizedBox(width: 2),
                    Text(
                      '${(index + 1) * 234}명',
                      style: const TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MusicTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final songs = [
      ('Dynamite', 'BTS', '3:19'),
      ('Celebrity', 'IU', '3:25'),
      ('Love Dive', 'IVE', '3:00'),
      ('Antifragile', 'LE SSERAFIM', '2:59'),
      ('After LIKE', 'IVE', '3:14'),
      ('Attention', 'NewJeans', '3:00'),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Now playing card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF5856D6), Color(0xFF007AFF)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Row(
                children: [
                  Icon(Icons.music_note_rounded, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    '지금 듣는 음악',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.music_note_rounded,
                        color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dynamite',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                        Text('BTS',
                            style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_previous_rounded,
                        color: Colors.white),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.play_circle_filled_rounded,
                        color: Colors.white, size: 36),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next_rounded, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          '인기 차트',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...songs.asMap().entries.map((entry) {
          final idx = entry.key;
          final song = entry.value;
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Text(
              '${idx + 1}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: idx < 3 ? KokoaColors.primary : KokoaColors.textSecondary,
              ),
            ),
            title: Text(song.$1),
            subtitle: Text(song.$2,
                style: const TextStyle(color: KokoaColors.textSecondary)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(song.$3,
                    style: const TextStyle(color: KokoaColors.textSecondary)),
                const SizedBox(width: 8),
                const Icon(Icons.more_vert_rounded,
                    color: KokoaColors.textSecondary),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _NewPostSheet extends StatelessWidget {
  const _NewPostSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('취소'),
                ),
                const Text(
                  '새 포스트',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('게시',
                      style: TextStyle(
                          color: KokoaColors.primary,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const TextField(
              maxLines: 5,
              decoration: InputDecoration(
                hintText: '무슨 생각을 하고 있나요?',
                border: InputBorder.none,
              ),
            ),
            const Divider(),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.image_outlined),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.location_on_outlined),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.music_note_outlined),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.people_outline_rounded),
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
