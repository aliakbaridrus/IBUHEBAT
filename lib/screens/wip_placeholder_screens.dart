import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../theme/kia_theme.dart';

/// Layar placeholder terstruktur untuk modul yang dijadwalkan pada Milestone berikutnya (M8–M9).
/// Menjaga proyek berada pada progres ~40% sambil memastikan navigasi 4-tab berjalan mulus tanpa error.

class SchedulePlaceholderScreen extends StatelessWidget {
  const SchedulePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _WipModuleCard(
      icon: Icons.calendar_month_rounded,
      accentColor: KiaTheme.chipBoyTeal,
      title: 'Jadwal Mendatang & Booking Klinik (S03)',
      milestoneTag: 'Dalam Pengembangan • Target Tahap M8',
      plannedFeatures: [
        'Kalender jadwal Cek Kandungan Rutin (RS. PUP) & Imunisasi Campak (Puskesmas PUP).',
        'Form Booking Auto-Fill NIK 16 digit & No. BPJS + Soft-Hold kuota 3 menit.',
        'Penanganan Conflict slot penuh (rekomendasi jadwal pengganti 1-ketukan).',
        'Kode Booking resmi, Offline QR Code & tombol Cek Status Server.',
      ],
    );
  }
}

class EducationPlaceholderScreen extends StatelessWidget {
  const EducationPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _WipModuleCard(
      icon: Icons.menu_book_rounded,
      accentColor: KiaTheme.pregnancyCardPink,
      title: 'Edukasi dan Tips Terverifikasi (S05)',
      milestoneTag: 'Dalam Pengembangan • Target Tahap M8',
      plannedFeatures: [
        'Nutrisi Trimester 3 — Persiapan menjelang HPL.',
        'Resep MPASI Pertama si Kecil — Menu anti-GTM.',
        'Checklist Tas Bersalin — Persiapan P4K.',
        'Dukungan penyimpanan cache lokal SQLite (100% dapat dibaca offline).',
      ],
    );
  }
}

/// Layar Profil dasar (S06 — Progres 40%):
/// Menampilkan identitas dasar akun aktif & tombol Logout 1-ketukan,
/// sedangkan Kartu BPJS Digital, Mode Pin View Loket, & RBAC dijadwalkan di M8–M9.
class ProfileBasicScreen extends StatelessWidget {
  final KiaUserProfile user;
  final VoidCallback onLogout;

  const ProfileBasicScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 44,
            backgroundColor: KiaTheme.inputFillPink,
            child: Icon(
              Icons.face_3_rounded,
              size: 48,
              color: KiaTheme.actionHighContrastTeal,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.fullName.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: KiaTheme.textHighContrast,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            user.roleLabel,
            style: const TextStyle(fontSize: 13.5, color: KiaTheme.textMuted),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data Dasar Sesi Aktif',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: KiaTheme.textHighContrast,
                  ),
                ),
                const Divider(height: 18),
                _BasicRow(label: 'Golongan Darah', value: user.bloodType),
                _BasicRow(label: 'No. BPJS', value: user.bpjsNumber),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: KiaTheme.softCreamBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'TODO (Tahap M8–M9): Integrasi FlutterSecureStorage AES-256, Mode Pin View Loket, Biometric/PIN App Lock, & Kontrol Akses RBAC 3 Peran.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: KiaTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              key: const Key('profile_logout_button'),
              onPressed: onLogout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Logout',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: KiaTheme.errorHighContrast,
                backgroundColor: Colors.white,
                side: const BorderSide(
                  color: KiaTheme.errorHighContrast,
                  width: 1.4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    KiaTheme.cardCornerRadius,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BasicRow extends StatelessWidget {
  final String label;
  final String value;
  const _BasicRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: KiaTheme.textMuted),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: KiaTheme.textHighContrast,
            ),
          ),
        ],
      ),
    );
  }
}

class _WipModuleCard extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String milestoneTag;
  final List<String> plannedFeatures;

  const _WipModuleCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.milestoneTag,
    required this.plannedFeatures,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: KiaTheme.textHighContrast, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: KiaTheme.textHighContrast,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: KiaTheme.offlineAmberBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          milestoneTag,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: KiaTheme.offlineAmberText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            const Text(
              'Rencana Implementasi Berikutnya:',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: KiaTheme.textHighContrast,
              ),
            ),
            const SizedBox(height: 10),
            ...plannedFeatures.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: KiaTheme.actionHighContrastTeal,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: KiaTheme.textHighContrast,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
