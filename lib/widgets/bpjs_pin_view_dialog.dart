import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../models/kia_models.dart';
import '../theme/kia_theme.dart';
import 'offline_qr_card.dart';

/// Dialog Mode Pin View Loket (S06 — M7/M8):
/// Menampilkan Kartu BPJS Digital & identitas KIA kontras tinggi beserta Offline QR Code
/// yang dapat dipindai petugas loket faskes meski perangkat sedang offline.
class BpjsPinViewDialog extends StatelessWidget {
  final KiaUserProfile user;
  final RbacViewerRole role;
  final String lastSyncedAt;

  const BpjsPinViewDialog({
    super.key,
    required this.user,
    required this.role,
    required this.lastSyncedAt,
  });

  String get _displayedNik {
    if (role == RbacViewerRole.adminLoket ||
        role == RbacViewerRole.tenagaKesehatan) {
      return user.nik;
    }
    if (user.nik.length >= 8) {
      return '${user.nik.substring(0, 6)}••••••${user.nik.substring(user.nik.length - 4)}';
    }
    return user.nik;
  }

  @override
  Widget build(BuildContext context) {
    final qrPayload =
        '{"type":"KIA_BPJS_PIN_VIEW","name":"${user.fullName}",'
        '"bpjs":"${user.bpjsNumber}","blood":"${user.bloodType}",'
        '"role":"${role.label}","synced_at":"$lastSyncedAt"}';

    return Dialog(
      backgroundColor: KiaTheme.textHighContrast,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_rounded,
                    color: KiaTheme.chipBoyTeal,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Mode Pin View Loket',
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: KiaTheme.actionHighContrastTeal,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'KARTU BPJS & KIA DIGITAL',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: Colors.white70,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            role.label,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user.fullName.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _PinInfoLine(label: 'No. BPJS', value: user.bpjsNumber),
                    _PinInfoLine(label: 'NIK', value: _displayedNik),
                    _PinInfoLine(
                      label: 'Golongan Darah',
                      value: user.bloodType,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              OfflineQrCard(
                title: 'Tunjukkan QR ke Petugas Loket',
                codeLabel: 'BPJS • ${user.bpjsNumber}',
                payload: qrPayload,
                syncedAtLabel: lastSyncedAt,
                qrSize: 138,
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  key: const Key('close_pin_view_button'),
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: KiaTheme.textHighContrast,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Tutup Mode Pin View',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinInfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _PinInfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
