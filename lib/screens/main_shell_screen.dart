import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';
import '../widgets/kia_header_and_nav.dart';
import '../widgets/notification_dialog.dart';
import 'home_screen.dart';
import 'wip_placeholder_screens.dart';

/// Shell Navigasi Utama tahap 40% (S02 Beranda Dual-Mode + S04 Notifikasi H-1 aktif;
/// Tab S03 Jadwal, S05 Edukasi, & S06 Profil Lanjutan berupa placeholder untuk Milestone M8–M9).
class MainShellScreen extends StatefulWidget {
  final KiaUserProfile user;
  final bool initialOfflineMode;
  final VoidCallback onLogout;

  const MainShellScreen({
    super.key,
    required this.user,
    required this.initialOfflineMode,
    required this.onLogout,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late final KiaStateController _controller;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = KiaStateController(
      user: widget.user,
      initialOfflineMode: widget.initialOfflineMode,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openNotificationPopup() {
    showDialog<void>(
      context: context,
      builder: (_) => NotificationDialog(
        notifications: _controller.notifications,
        onMarkAllRead: _controller.markAllNotificationsRead,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final screens = [
          HomeScreen(
            controller: _controller,
            onOpenSchedule: () => setState(() => _currentTabIndex = 1),
          ),
          const SchedulePlaceholderScreen(),
          const EducationPlaceholderScreen(),
          ProfileBasicScreen(
            user: widget.user,
            onLogout: widget.onLogout,
          ),
        ];

        return Scaffold(
          backgroundColor: KiaTheme.appBgLight,
          body: SafeArea(
            child: Column(
              children: [
                KiaTopHeader(
                  user: widget.user,
                  unreadCount: _controller.unreadNotificationCount,
                  isOfflineMode: _controller.isOfflineMode,
                  onNotificationTap: _openNotificationPopup,
                  onProfileTap: () => setState(() => _currentTabIndex = 3),
                  onToggleOffline: _controller.setOfflineMode,
                ),
                Expanded(
                  child: IndexedStack(
                    index: _currentTabIndex,
                    children: screens,
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: KiaBottomNavBar(
            currentIndex: _currentTabIndex,
            onTap: (idx) => setState(() => _currentTabIndex = idx),
          ),
        );
      },
    );
  }
}
