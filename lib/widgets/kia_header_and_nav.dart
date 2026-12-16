import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../theme/kia_theme.dart';

/// Header permanen seluruh layar utama (S02–S06) sesuai desain Figma:
/// - Sapaan personal: "Halo, Ibu Zahra!" + "Semoga sehat selalu hari ini."
/// - Ikon lonceng emas dengan Badge Counter merah (M6 WCAG AA & TC-01 tindak lanjut)
/// - Avatar profil ibu yang langsung mengarah ke Profil (S06)
class KiaTopHeader extends StatelessWidget {
  final KiaUserProfile user;
  final int unreadCount;
  final bool isOfflineMode;
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;
  final ValueChanged<bool> onToggleOffline;

  const KiaTopHeader({
    super.key,
    required this.user,
    required this.unreadCount,
    required this.isOfflineMode,
    required this.onNotificationTap,
    required this.onProfileTap,
    required this.onToggleOffline,
  });

  @override
  Widget build(BuildContext context) {
    final firstName = user.fullName.trim().split(' ').first;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(KiaTheme.cardCornerRadius),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, Ibu $firstName!',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: KiaTheme.textHighContrast,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Semoga sehat selalu hari ini.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: KiaTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              // Tombol simulasi Offline cepat (uji TC02/TC03)
              Tooltip(
                message: isOfflineMode
                    ? 'Mode Luring (Offline) aktif — ketuk untuk Online'
                    : 'Mode Online — ketuk untuk simulasi Offline klinik',
                child: InkWell(
                  onTap: () => onToggleOffline(!isOfflineMode),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isOfflineMode
                          ? KiaTheme.offlineAmberBg
                          : KiaTheme.softCreamBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isOfflineMode
                            ? KiaTheme.offlineAmberBorder
                            : Colors.transparent,
                      ),
                    ),
                    child: Icon(
                      isOfflineMode
                          ? Icons.wifi_off_rounded
                          : Icons.wifi_rounded,
                      size: 18,
                      color: isOfflineMode
                          ? KiaTheme.offlineAmberText
                          : KiaTheme.actionHighContrastTeal,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Ikon Lonceng Emas dengan Badge Counter Merah (touch target >= 48x48 dp)
              SizedBox(
                width: 48,
                height: 48,
                child: IconButton(
                  key: const Key('header_notification_button'),
                  onPressed: onNotificationTap,
                  tooltip: 'Buka Notifikasi Pengingat H-1',
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_active_rounded,
                        color: KiaTheme.badgeGoldAccent,
                        size: 27,
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            key: const Key('notification_badge_counter'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: KiaTheme.errorHighContrast,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.white,
                                width: 1.4,
                              ),
                            ),
                            child: Text(
                              '$unreadCount',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Avatar profil (Ellipse 1 pada Figma dengan cincin pastel)
              InkWell(
                key: const Key('header_profile_avatar'),
                onTap: onProfileTap,
                borderRadius: BorderRadius.circular(26),
                child: Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: KiaTheme.pregnancyCardPink,
                      width: 2,
                    ),
                  ),
                  child: const CircleAvatar(
                    radius: 20,
                    backgroundColor: KiaTheme.inputFillPink,
                    child: Icon(
                      Icons.face_3_rounded,
                      size: 24,
                      color: KiaTheme.actionHighContrastTeal,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (isOfflineMode) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: KiaTheme.offlineAmberBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: KiaTheme.offlineAmberBorder),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 16,
                    color: KiaTheme.offlineAmberText,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mode Luring (Offline): Menampilkan Kode Booking, Jadwal & Artikel dari penyimpanan perangkat.',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: KiaTheme.offlineAmberText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bottom Navigation Bar 4 menu sesuai desain Figma (🏠 Beranda, 📅 Jadwal, 📖 Edukasi, 👤 Profil)
/// dengan touch target >= 48x48 dp standar WCAG 2.1 AA.
class KiaBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const KiaBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: KiaTheme.inputFillPink,
        height: 70,
        destinations: const [
          NavigationDestination(
            key: Key('nav_tab_beranda'),
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(
              Icons.home_rounded,
              color: KiaTheme.actionHighContrastTeal,
            ),
            label: 'Beranda',
          ),
          NavigationDestination(
            key: Key('nav_tab_jadwal'),
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(
              Icons.calendar_month_rounded,
              color: KiaTheme.actionHighContrastTeal,
            ),
            label: 'Jadwal',
          ),
          NavigationDestination(
            key: Key('nav_tab_edukasi'),
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(
              Icons.menu_book_rounded,
              color: KiaTheme.actionHighContrastTeal,
            ),
            label: 'Edukasi',
          ),
          NavigationDestination(
            key: Key('nav_tab_profil'),
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(
              Icons.person_rounded,
              color: KiaTheme.actionHighContrastTeal,
            ),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
