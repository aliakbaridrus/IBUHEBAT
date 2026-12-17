import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';
import '../widgets/bpjs_pin_view_dialog.dart';
import '../widgets/edit_profile_dialog.dart';
import '../widgets/p4k_sticker_sheet.dart';
import '../widgets/pin_lock_dialog.dart';

/// Layar S06: Profil Ibu Hebat, Kartu BPJS Digital & Kontrol Keamanan
/// Sesuai Frame `Profile` pada Figma + Arsitektur Keamanan M7–M8:
/// - Avatar melingkar besar di tengah, nama `ZAHRA AULIA PUTRI`, subtitle `Ibu Hebat`
/// - Kartu putih `r=20` berisi Golongan Darah (`A+`), No. BPJS (`09874434167`), & NIK adaptif RBAC
/// - Mode Pin View Loket (Kartu BPJS Digital + Offline QR Code)
/// - Keamanan Perangkat: Biometric / PIN App Lock (AES-256) & Kontrol Akses RBAC 3 Peran
/// - Tombol Logout kartu putih `r=20` sesuai Figma dengan dialog konfirmasi
class ProfileScreen extends StatelessWidget {
  final KiaStateController controller;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.controller,
    required this.onLogout,
  });

  String _formatNikByRole(String nik, RbacViewerRole role) {
    if (role == RbacViewerRole.adminLoket ||
        role == RbacViewerRole.tenagaKesehatan) {
      return nik;
    }
    if (nik.length >= 8) {
      return '${nik.substring(0, 6)}••••••${nik.substring(nik.length - 4)}';
    }
    return nik;
  }

  String _rbacSummary(RbacViewerRole role) {
    return switch (role) {
      RbacViewerRole.pasien =>
        'Mode Pasien (Ibu): NIK disamarkan di layar utama, akses penuh buku KIA & booking mandiri.',
      RbacViewerRole.adminLoket =>
        'Mode Admin Loket: NIK & No. BPJS terbuka untuk verifikasi antrean tanpa akses catatan klinis.',
      RbacViewerRole.tenagaKesehatan =>
        'Mode Tenaga Kesehatan: Akses identitas lengkap, golongan darah P4K, & riwayat kehamilan.',
    };
  }

  Future<void> _openPinView(BuildContext context) async {
    if (controller.isAppLockEnabled && controller.isPinLocked) {
      final unlocked = await _promptPinUnlock(context);
      if (!unlocked || !context.mounted) return;
    }

    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (_) => BpjsPinViewDialog(
        user: controller.user,
        role: controller.rbacRole,
        lastSyncedAt: controller.lastSyncedAt,
      ),
    );
  }

  Future<bool> _promptPinUnlock(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PinLockDialog(
        onVerifyPin: controller.verifyPin,
        hintPin: controller.appLockPin,
      ),
    );
    return result ?? false;
  }

  Future<void> _openEditProfile(BuildContext context) async {
    final result = await showDialog<EditProfileResult>(
      context: context,
      builder: (_) => EditProfileDialog(currentProfile: controller.user),
    );
    if (result == null || !context.mounted) return;
    controller.updateUserProfile(
      fullName: result.fullName,
      bloodType: result.bloodType,
      bpjsNumber: result.bpjsNumber,
      pregnancyWeeks: result.pregnancyWeeks,
      hplDate: result.hplDate,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: KiaTheme.actionHighContrastTeal,
        content: Text('Profil Ibu Hebat berhasil diperbarui.'),
      ),
    );
  }

  void _openP4kSticker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => P4kStickerSheet(controller: controller),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Keluar dari Akun?',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: KiaTheme.textHighContrast,
          ),
        ),
        content: const Text(
          'Sesi aktif Ibu akan ditutup. Data cache luring tetap terlindungi enkripsi perangkat.',
          style: TextStyle(fontSize: 13.5, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            key: const Key('confirm_logout_dialog_button'),
            onPressed: () {
              Navigator.of(ctx).pop();
              onLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: KiaTheme.errorHighContrast,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = controller.user;
    final role = controller.rbacRole;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar besar sesuai Figma Ellipse 2 (151x151 proporsional)
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: KiaTheme.pregnancyCardPink,
                width: 3,
              ),
              boxShadow: KiaTheme.softCardShadow,
            ),
            child: const CircleAvatar(
              radius: 54,
              backgroundColor: KiaTheme.inputFillPink,
              child: Icon(
                Icons.face_3_rounded,
                size: 62,
                color: KiaTheme.actionHighContrastTeal,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            user.fullName.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
              color: KiaTheme.textHighContrast,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            user.roleLabel,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: KiaTheme.textMuted,
            ),
          ),
          const SizedBox(height: 20),
          // Kartu Info Utama persis Figma Rectangle 2 (r=20, Golongan Darah & No. BPJS)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
              boxShadow: KiaTheme.softCardShadow,
            ),
            child: Column(
              children: [
                _ProfileInfoRow(
                  label: 'Golongan Darah',
                  value: user.bloodType,
                ),
                const Divider(height: 20, color: KiaTheme.softCreamBg),
                _ProfileInfoRow(
                  label: 'No. BPJS',
                  value: user.bpjsNumber,
                ),
                const Divider(height: 20, color: KiaTheme.softCreamBg),
                _ProfileInfoRow(
                  label: 'NIK (${role.label})',
                  value: _formatNikByRole(user.nik, role),
                ),
                if (role == RbacViewerRole.tenagaKesehatan) ...[
                  const Divider(height: 20, color: KiaTheme.softCreamBg),
                  _ProfileInfoRow(
                    label: 'Status Kehamilan',
                    value: '${user.pregnancyWeeks} • ${user.fetalCondition}',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Aksi Cepat Profil: Edit Profil & Stiker P4K Digital
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('open_edit_profile_button'),
                  onPressed: () => _openEditProfile(context),
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text(
                    'Edit Profil',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: KiaTheme.actionHighContrastTeal,
                    backgroundColor: Colors.white,
                    side: const BorderSide(
                      color: KiaTheme.actionHighContrastTeal,
                    ),
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  key: const Key('open_p4k_sticker_button'),
                  onPressed: () => _openP4kSticker(context),
                  icon: const Icon(Icons.assignment_ind_rounded, size: 18),
                  label: const Text(
                    'Stiker P4K',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KiaTheme.pregnancyCardPink,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Tombol Mode Pin View Loket (Kartu BPJS Digital + Offline QR)
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              key: const Key('open_pin_view_button'),
              onPressed: () => _openPinView(context),
              icon: Icon(
                controller.isPinLocked
                    ? Icons.lock_rounded
                    : Icons.qr_code_scanner_rounded,
              ),
              label: Text(
                controller.isPinLocked
                    ? 'Buka Mode Pin View (Terkunci PIN)'
                    : 'Buka Kartu BPJS & Mode Pin View Loket',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: KiaTheme.actionHighContrastTeal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    KiaTheme.cardCornerRadius,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Panel Keamanan Perangkat: AES-256 App Lock & RBAC 3 Peran
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
              boxShadow: KiaTheme.softCardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.shield_rounded,
                      size: 18,
                      color: KiaTheme.actionHighContrastTeal,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Keamanan & Kontrol Akses (RBAC)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: KiaTheme.textHighContrast,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile.adaptive(
                    key: const Key('app_lock_switch'),
                    contentPadding: EdgeInsets.zero,
                    value: controller.isAppLockEnabled,
                    onChanged: controller.toggleAppLock,
                    activeTrackColor: KiaTheme.actionHighContrastTeal,
                    title: const Text(
                      'Biometric / PIN App Lock',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: KiaTheme.textHighContrast,
                      ),
                    ),
                    subtitle: const Text(
                      'Enkripsi lokal AES-256 aktif untuk data NIK & BPJS.',
                      style: TextStyle(fontSize: 11.5, color: KiaTheme.textMuted),
                    ),
                  ),
                ),
                if (controller.isAppLockEnabled) ...[
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      key: const Key('toggle_pin_lock_button'),
                      onPressed: () async {
                        if (controller.isPinLocked) {
                          final unlocked = await _promptPinUnlock(context);
                          if (unlocked && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: KiaTheme.actionHighContrastTeal,
                                content: Text(
                                  'Kunci PIN 6-digit berhasil dibuka.',
                                ),
                              ),
                            );
                          }
                        } else {
                          controller.lockWithPin();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: KiaTheme.textHighContrast,
                              content: Text(
                                'Data sensitif dikunci dengan PIN 6-digit.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        controller.isPinLocked
                            ? Icons.lock_open_rounded
                            : Icons.lock_outline_rounded,
                        size: 17,
                      ),
                      label: Text(
                        controller.isPinLocked
                            ? 'Buka Kunci PIN 6-Digit Sekarang'
                            : 'Kunci Data Sensitif dengan PIN 6-Digit',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: KiaTheme.actionHighContrastTeal,
                        side: const BorderSide(
                          color: KiaTheme.actionHighContrastTeal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
                const Divider(height: 16),
                const Text(
                  'Simulasi Tampilan Peran (RBAC 3 Aktor):',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: KiaTheme.textHighContrast,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: RbacViewerRole.values.map((item) {
                    final selected = role == item;
                    return ChoiceChip(
                      key: Key('rbac_chip_${item.name}'),
                      label: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : KiaTheme.textHighContrast,
                        ),
                      ),
                      selected: selected,
                      selectedColor: KiaTheme.actionHighContrastTeal,
                      backgroundColor: KiaTheme.softCreamBg,
                      onSelected: (_) => controller.setRbacRole(item),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: KiaTheme.softCreamBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _rbacSummary(role),
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: KiaTheme.textHighContrast,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Tombol Logout kartu putih r=20 persis Figma Rectangle 3
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              key: const Key('profile_logout_button'),
              onPressed: () => _confirmLogout(context),
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text(
                'Logout',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: KiaTheme.errorHighContrast,
                elevation: 1,
                shadowColor: Colors.black.withValues(alpha: 0.1),
                side: BorderSide(
                  color: KiaTheme.linkDustyPink.withValues(alpha: 0.65),
                  width: 1.2,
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

class _ProfileInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: KiaTheme.textHighContrast,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: KiaTheme.textHighContrast,
            ),
          ),
        ),
      ],
    );
  }
}
