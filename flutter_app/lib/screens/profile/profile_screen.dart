import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final me = User.mock;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _ProfileSliverAppBar(user: me),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // KakaoTalk Pay & Gifts
                _PaymentSection(),
                const SizedBox(height: 8),
                // Favorites
                _FavoritesSection(),
                const SizedBox(height: 8),
                // All settings & features
                _SettingsSection(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSliverAppBar extends StatelessWidget {
  final User user;

  const _ProfileSliverAppBar({required this.user});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: KokoaColors.appBar,
      title: const Text('나'),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => _showSettings(context),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: _ProfileHeader(user: user),
        collapseMode: CollapseMode.pin,
      ),
    );
  }

  void _showSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _SettingsScreen()),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final User user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFEE500), Color(0xFFFFD700)],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            // Profile image
            GestureDetector(
              onTap: () => _showProfileEdit(context),
              child: Stack(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: user.profileImageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: Image.network(user.profileImageUrl!,
                                fit: BoxFit.cover),
                          )
                        : const Center(
                            child: Text('🍫', style: TextStyle(fontSize: 44)),
                          ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3D2008),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.camera_alt,
                          color: Colors.white, size: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              user.displayName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3D2008),
              ),
            ),
            if (user.statusMessage != null && user.statusMessage!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                user.statusMessage!,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF5D3A1A),
                ),
              ),
            ],
            const SizedBox(height: 20),
            // Quick actions
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _QuickAction(
                  icon: Icons.chat_bubble_rounded,
                  label: '나와의 채팅',
                  onTap: () {},
                ),
                const SizedBox(width: 24),
                _QuickAction(
                  icon: Icons.edit_rounded,
                  label: '프로필 편집',
                  onTap: () => _showProfileEdit(context),
                ),
                const SizedBox(width: 24),
                _QuickAction(
                  icon: Icons.qr_code_rounded,
                  label: 'QR 코드',
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileEdit(BuildContext context) {}
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFF3D2008), size: 22),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF5D3A1A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '코코아페이',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _PayItem(
                icon: Icons.account_balance_wallet_rounded,
                label: '페이',
                color: const Color(0xFF007AFF),
                onTap: () {},
              ),
              _PayItem(
                icon: Icons.card_giftcard_rounded,
                label: '선물하기',
                color: const Color(0xFFFF2D55),
                onTap: () {},
              ),
              _PayItem(
                icon: Icons.shopping_bag_rounded,
                label: '쇼핑',
                color: const Color(0xFFFF9500),
                onTap: () {},
              ),
              _PayItem(
                icon: Icons.local_atm_rounded,
                label: '송금',
                color: const Color(0xFF34C759),
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PayItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PayItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: KokoaColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _FavoritesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '즐겨찾기',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('편집',
                    style: TextStyle(
                        color: KokoaColors.textSecondary, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Center(
            child: Column(
              children: [
                Icon(Icons.star_border_rounded,
                    size: 40, color: KokoaColors.textHint),
                SizedBox(height: 8),
                Text(
                  '즐겨찾기를 추가해보세요',
                  style: TextStyle(
                      color: KokoaColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              '더보기',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: KokoaColors.textSecondary),
            ),
          ),
          _SettingItem(
            icon: Icons.person_outline_rounded,
            label: '프로필 설정',
            onTap: () {},
          ),
          _SettingItem(
            icon: Icons.notifications_outlined,
            label: '알림',
            onTap: () {},
          ),
          _SettingItem(
            icon: Icons.privacy_tip_outlined,
            label: '개인정보 보호',
            onTap: () {},
          ),
          _SettingItem(
            icon: Icons.security_rounded,
            label: '보안',
            onTap: () {},
          ),
          _SettingItem(
            icon: Icons.color_lens_outlined,
            label: '테마',
            onTap: () {},
          ),
          _SettingItem(
            icon: Icons.storage_outlined,
            label: '저장소 및 데이터',
            onTap: () {},
          ),
          _SettingItem(
            icon: Icons.language_rounded,
            label: '언어',
            trailing: const Text('한국어',
                style: TextStyle(color: KokoaColors.textSecondary)),
            onTap: () {},
          ),
          _SettingItem(
            icon: Icons.help_outline_rounded,
            label: '도움말',
            onTap: () {},
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.red),
            title:
                const Text('로그아웃', style: TextStyle(color: Colors.red)),
            onTap: () => _showLogout(context),
          ),
        ],
      ),
    );
  }

  void _showLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('정말 로그아웃 하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthService>().logout();
            },
            child:
                const Text('로그아웃', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingItem({
    required this.icon,
    required this.label,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: KokoaColors.textSecondary, size: 22),
      title: Text(label, style: const TextStyle(fontSize: 14)),
      trailing: trailing ??
          const Icon(Icons.chevron_right,
              color: KokoaColors.textHint, size: 20),
      onTap: onTap,
      dense: true,
    );
  }
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('설정'),
        backgroundColor: KokoaColors.appBar,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [
          _buildSection('계정', [
            _SettingItem(icon: Icons.person_outline_rounded, label: '계정 정보', onTap: () {}),
            _SettingItem(icon: Icons.phone_outlined, label: '전화번호', onTap: () {}),
            _SettingItem(icon: Icons.email_outlined, label: '이메일', onTap: () {}),
          ]),
          _buildSection('채팅', [
            _SettingItem(icon: Icons.font_download_outlined, label: '폰트 크기', onTap: () {}),
            _SettingItem(icon: Icons.wallpaper_rounded, label: '배경화면', onTap: () {}),
          ]),
          _buildSection('알림', [
            _SettingItem(icon: Icons.notifications_outlined, label: '알림 설정', onTap: () {}),
            _SettingItem(icon: Icons.vibration_rounded, label: '진동', onTap: () {}),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: KokoaColors.textSecondary,
            ),
          ),
        ),
        Container(
          color: Colors.white,
          child: Column(children: items),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
