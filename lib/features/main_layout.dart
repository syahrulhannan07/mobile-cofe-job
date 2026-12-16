// lib/features/home/main_layout.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/constants/colors.dart';
import 'auth/services/auth_service.dart';
import 'chatbot/widgets/floating_chatbot.dart';
import 'home/screens/beranda_screen.dart';
import 'jobs/screens/lowongan_screen.dart';
import 'application_status/screens/status_screen.dart';
import 'settings/screens/pengaturan_screen.dart';

class MainLayout extends StatefulWidget {
  /// Gunakan [initialIndex] untuk membuka tab tertentu saat pertama kali masuk.
  /// 0 = Beranda, 1 = Lowongan, 2 = Status, 3 = Pengaturan
  final int initialIndex;
  const MainLayout({super.key, this.initialIndex = 0});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> with WidgetsBindingObserver {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentIndex = widget.initialIndex; // pakai initialIndex dari constructor
    AuthService.ensureValidToken();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AuthService.ensureValidToken();
    }
  }

  // Daftar halaman yang akan ditampilkan
  final List<Widget> _screens = [
    const BerandaScreen(),
    const LowonganScreen(),
    const StatusScreen(),
    const PengaturanScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.03, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey<int>(_currentIndex),
              child: _screens[_currentIndex],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              height: 70,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.brownLight,
                borderRadius: BorderRadius.circular(15),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const itemCount = 4;
                  final itemWidth = constraints.maxWidth / itemCount;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        left: _currentIndex * itemWidth + (itemWidth - 70) / 2,
                        top: 10,
                        child: Container(
                          width: 70,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.brownDark,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          _buildNavItem(index: 0, icon: Icons.home_filled),
                          _buildNavItem(
                            index: 1,
                            icon: Icons.business_center_rounded,
                          ),
                          _buildNavItem(
                            index: 2,
                            icon: Icons.person_search_rounded,
                          ),
                          _buildNavItem(index: 3, icon: Icons.settings_rounded),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        const FloatingChatbot(),
      ],
    );
  }

  Widget _buildNavItem({required int index, required IconData icon}) {
    final bool isActive = _currentIndex == index;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_currentIndex == index) return;
          HapticFeedback.selectionClick();
          setState(() {
            _currentIndex = index;
          });
        },
        child: SizedBox(
          height: 70,
          child: Center(
            child: AnimatedScale(
              scale: isActive ? 1.0 : 0.94,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              child: Icon(
                icon,
                size: 30,
                color: isActive ? Colors.white : AppColors.textMain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}