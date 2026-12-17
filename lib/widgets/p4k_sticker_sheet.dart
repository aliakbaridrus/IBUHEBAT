import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';

/// Lembar Stiker P4K Digital (Program Perencanaan Persalinan dan Pencegahan Komplikasi):
/// Menampilkan & mengedit data Penolong Persalinan, Tempat Bersalin, Calon Pendonor Darah,
/// Kendaraan Siaga, dan Kontak Darurat Keluarga secara luring.
class P4kStickerSheet extends StatefulWidget {
  final KiaStateController controller;

  const P4kStickerSheet({super.key, required this.controller});

  @override
  State<P4kStickerSheet> createState() => _P4kStickerSheetState();
}

class _P4kStickerSheetState extends State<P4kStickerSheet> {
  bool _isEditing = false;

  late final TextEditingController _helperCtrl;
  late final TextEditingController _facilityCtrl;
  late final TextEditingController _donorNameCtrl;
  late final TextEditingController _donorPhoneCtrl;
  late final TextEditingController _transportCtrl;
  late final TextEditingController _familyNameCtrl;
  late final TextEditingController _familyPhoneCtrl;

  @override
  void initState() {
    super.initState();
    final p4k = widget.controller.p4kSticker;
    _helperCtrl = TextEditingController(text: p4k.birthHelperName);
    _facilityCtrl = TextEditingController(text: p4k.plannedFacility);
    _donorNameCtrl = TextEditingController(text: p4k.bloodDonorName);
    _donorPhoneCtrl = TextEditingController(text: p4k.bloodDonorPhone);
    _transportCtrl = TextEditingController(text: p4k.transportProvider);
    _familyNameCtrl = TextEditingController(text: p4k.emergencyFamilyContact);
    _familyPhoneCtrl = TextEditingController(text: p4k.emergencyFamilyPhone);
  }

  @override
  void dispose() {
    _helperCtrl.dispose();
    _facilityCtrl.dispose();
    _donorNameCtrl.dispose();
    _donorPhoneCtrl.dispose();
    _transportCtrl.dispose();
    _familyNameCtrl.dispose();
    _familyPhoneCtrl.dispose();
    super.dispose();
  }

  void _saveP4k() {
    widget.controller.updateP4kSticker(
      P4kStickerData(
        birthHelperName: _helperCtrl.text.trim(),
        plannedFacility: _facilityCtrl.text.trim(),
        bloodDonorName: _donorNameCtrl.text.trim(),
        bloodDonorPhone: _donorPhoneCtrl.text.trim(),
        transportProvider: _transportCtrl.text.trim(),
        emergencyFamilyContact: _familyNameCtrl.text.trim(),
        emergencyFamilyPhone: _familyPhoneCtrl.text.trim(),
      ),
    );
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final user = widget.controller.user;
        final p4k = widget.controller.p4kSticker;

        return Container(
          decoration: const BoxDecoration(
            color: KiaTheme.appBgLight,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: KiaTheme.pillSurfaceNeutral,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Stiker P4K Digital',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: KiaTheme.textHighContrast,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('toggle_edit_p4k_button'),
                      onPressed: () => setState(() => _isEditing = !_isEditing),
                      icon: Icon(
                        _isEditing ? Icons.visibility_rounded : Icons.edit_rounded,
                        size: 18,
                      ),
                      label: Text(
                        _isEditing ? 'Pratinjau' : 'Ubah Data',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: KiaTheme.actionHighContrastTeal,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (!_isEditing) ...[
                  // Desain Stiker P4K Digital (Header Pink Maternal + Kartu Putih Kontras Tinggi)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: KiaTheme.pregnancyCardPink,
                        width: 2,
                      ),
                      boxShadow: KiaTheme.softCardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: const BoxDecoration(
                            color: KiaTheme.pregnancyCardPink,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'PROGRAM PERENCANAAN PERSALINAN & PENCEGAHAN KOMPLIKASI (P4K)',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.4,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                user.fullName.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'HPL: ${user.hplDate} • Golongan Darah: ${user.bloodType}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _P4kRow(
                                icon: Icons.medical_services_rounded,
                                label: 'Penolong Persalinan',
                                value: p4k.birthHelperName,
                              ),
                              _P4kRow(
                                icon: Icons.local_hospital_rounded,
                                label: 'Tempat Persalinan',
                                value: p4k.plannedFacility,
                              ),
                              _P4kRow(
                                icon: Icons.bloodtype_rounded,
                                label: 'Calon Pendonor Darah',
                                value:
                                    '${p4k.bloodDonorName}\nTelp: ${p4k.bloodDonorPhone}',
                              ),
                              _P4kRow(
                                icon: Icons.airport_shuttle_rounded,
                                label: 'Kendaraan / Ambulan Siaga',
                                value: p4k.transportProvider,
                              ),
                              _P4kRow(
                                icon: Icons.contact_phone_rounded,
                                label: 'Kontak Darurat Keluarga',
                                value:
                                    '${p4k.emergencyFamilyContact}\nTelp: ${p4k.emergencyFamilyPhone}',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _P4kInput(
                          fieldKey: const Key('p4k_helper_field'),
                          controller: _helperCtrl,
                          label: 'Penolong Persalinan (Bidan / Dokter)',
                        ),
                        const SizedBox(height: 10),
                        _P4kInput(
                          fieldKey: const Key('p4k_facility_field'),
                          controller: _facilityCtrl,
                          label: 'Rencana Tempat Persalinan',
                        ),
                        const SizedBox(height: 10),
                        _P4kInput(
                          fieldKey: const Key('p4k_donor_field'),
                          controller: _donorNameCtrl,
                          label: 'Calon Pendonor Darah',
                        ),
                        const SizedBox(height: 10),
                        _P4kInput(
                          fieldKey: const Key('p4k_donor_phone_field'),
                          controller: _donorPhoneCtrl,
                          label: 'No. HP Calon Pendonor',
                        ),
                        const SizedBox(height: 10),
                        _P4kInput(
                          fieldKey: const Key('p4k_transport_field'),
                          controller: _transportCtrl,
                          label: 'Kendaraan / Ambulan Siaga',
                        ),
                        const SizedBox(height: 10),
                        _P4kInput(
                          fieldKey: const Key('p4k_family_field'),
                          controller: _familyNameCtrl,
                          label: 'Kontak Darurat Keluarga',
                        ),
                        const SizedBox(height: 10),
                        _P4kInput(
                          fieldKey: const Key('p4k_family_phone_field'),
                          controller: _familyPhoneCtrl,
                          label: 'No. HP Kontak Keluarga',
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            key: const Key('save_p4k_button'),
                            onPressed: _saveP4k,
                            icon: const Icon(Icons.save_rounded),
                            label: const Text(
                              'Simpan Stiker P4K Digital',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: KiaTheme.actionHighContrastTeal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _P4kRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _P4kRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: KiaTheme.softCreamBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: KiaTheme.actionHighContrastTeal),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: KiaTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: KiaTheme.textHighContrast,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _P4kInput extends StatelessWidget {
  final Key fieldKey;
  final TextEditingController controller;
  final String label;

  const _P4kInput({
    required this.fieldKey,
    required this.controller,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        filled: true,
        fillColor: KiaTheme.softCreamBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
