import 'package:flutter/material.dart';
import '../config/theme.dart';
import 'chat/chat_list_screen.dart';
import 'contacts/contacts_screen.dart';
import 'discover/discover_screen.dart';
import 'profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    ChatListScreen(),
    ContactsScreen(),
    DiscoverScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _KokoaBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

class _KokoaBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _KokoaBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
        border: const Border(
          top: BorderSide(color: KokoaColors.divider, width: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        elevation: 0,
        backgroundColor: Colors.transparent,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: KokoaColors.navActive,
        unselectedItemColor: KokoaColors.navInactive,
        selectedLabelStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 10),
        items: [
          _buildNavItem(
            index: 0,
            current: currentIndex,
            icon: Icons.chat_bubble_outline_rounded,
            activeIcon: Icons.chat_bubble_rounded,
            label: '채팅',
          ),
          _buildNavItem(
            index: 1,
            current: currentIndex,
            icon: Icons.people_outline_rounded,
            activeIcon: Icons.people_rounded,
            label: '대화상대',
          ),
          _buildNavItem(
            index: 2,
            current: currentIndex,
            icon: Icons.explore_outlined,
            activeIcon: Icons.explore_rounded,
            label: '발견',
          ),
          _buildNavItem(
            index: 3,
            current: currentIndex,
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: '나',
          ),
        ],
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem({
    required int index,
    required int current,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    return BottomNavigationBarItem(
      icon: Icon(icon, size: 24),
      activeIcon: Icon(activeIcon, size: 24),
      label: label,
    );
  }
}
