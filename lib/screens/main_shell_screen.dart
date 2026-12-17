import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';
import '../widgets/kia_header_and_nav.dart';
import '../widgets/notification_dialog.dart';
import 'education_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';

/// Shell Navigasi Utama IBUHEBAT menghubungkan seluruh layar Figma (S02–S06):
/// - Tab 0: Beranda Dual-Mode (S02)
/// - Tab 1: Jadwal Mendatang & Booking Klinik (S03)
/// - Tab 2: Edukasi dan Tips Terverifikasi Offline (S05)
/// - Tab 3: Profil, Kartu BPJS Pin View & RBAC (S06)
/// - Pop-up Header: Notifikasi Pengingat H-1 (S04)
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
            onOpenEducation: () => setState(() => _currentTabIndex = 2),
            onOpenProfile: () => setState(() => _currentTabIndex = 3),
          ),
          ScheduleScreen(controller: _controller),
          EducationScreen(controller: _controller),
          ProfileScreen(
            controller: _controller,
            onLogout: widget.onLogout,
          ),
        ];

        return Scaffold(
          backgroundColor: KiaTheme.appBgLight,
          body: SafeArea(
            child: Column(
              children: [
                KiaTopHeader(
                  user: _controller.user,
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
