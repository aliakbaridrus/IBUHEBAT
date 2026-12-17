import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../theme/kia_theme.dart';

/// Hasil penyimpanan perubahan data profil Ibu pada layar S06.
class EditProfileResult {
  final String fullName;
  final String bloodType;
  final String bpjsNumber;
  final String pregnancyWeeks;
  final String hplDate;

  const EditProfileResult({
    required this.fullName,
    required this.bloodType,
    required this.bpjsNumber,
    required this.pregnancyWeeks,
    required this.hplDate,
  });
}

/// Dialog Edit Profil Ibu (Nama Lengkap, Golongan Darah, No. BPJS, Usia Kehamilan, & HPL).
class EditProfileDialog extends StatefulWidget {
  final KiaUserProfile currentProfile;

  const EditProfileDialog({super.key, required this.currentProfile});

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  static const List<String> _bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _bpjsCtrl;
  late final TextEditingController _weeksCtrl;
  late final TextEditingController _hplCtrl;
  late String _bloodType;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.currentProfile.fullName);
    _bpjsCtrl = TextEditingController(text: widget.currentProfile.bpjsNumber);
    _weeksCtrl = TextEditingController(
      text: widget.currentProfile.pregnancyWeeks,
    );
    _hplCtrl = TextEditingController(text: widget.currentProfile.hplDate);
    _bloodType = _bloodTypes.contains(widget.currentProfile.bloodType)
        ? widget.currentProfile.bloodType
        : 'A+';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bpjsCtrl.dispose();
    _weeksCtrl.dispose();
    _hplCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty || _bpjsCtrl.text.trim().length < 8) {
      setState(
        () => _errorText =
            'Nama lengkap wajib diisi dan No. BPJS minimal 8 digit.',
      );
      return;
    }
    Navigator.of(context).pop(
      EditProfileResult(
        fullName: _nameCtrl.text.trim(),
        bloodType: _bloodType,
        bpjsNumber: _bpjsCtrl.text.trim(),
        pregnancyWeeks: _weeksCtrl.text.trim().isEmpty
            ? widget.currentProfile.pregnancyWeeks
            : _weeksCtrl.text.trim(),
        hplDate: _hplCtrl.text.trim().isEmpty
            ? widget.currentProfile.hplDate
            : _hplCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: KiaTheme.scaffoldBgFigma,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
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
                    Icons.edit_rounded,
                    color: KiaTheme.actionHighContrastTeal,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Edit Profil Ibu Hebat',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: KiaTheme.textHighContrast,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _EditField(
                fieldKey: const Key('edit_profile_name_field'),
                controller: _nameCtrl,
                label: 'Nama Lengkap',
              ),
              const SizedBox(height: 10),
              _EditField(
                fieldKey: const Key('edit_profile_bpjs_field'),
                controller: _bpjsCtrl,
                label: 'Nomor BPJS',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              const Text(
                'Golongan Darah (P4K):',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: KiaTheme.textHighContrast,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _bloodTypes.map((bt) {
                  final selected = _bloodType == bt;
                  return ChoiceChip(
                    key: Key('blood_chip_$bt'),
                    label: Text(
                      bt,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? Colors.white
                            : KiaTheme.textHighContrast,
                      ),
                    ),
                    selected: selected,
                    selectedColor: KiaTheme.actionHighContrastTeal,
                    backgroundColor: Colors.white,
                    onSelected: (_) => setState(() => _bloodType = bt),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              _EditField(
                fieldKey: const Key('edit_profile_weeks_field'),
                controller: _weeksCtrl,
                label: 'Usia Kehamilan',
              ),
              const SizedBox(height: 10),
              _EditField(
                fieldKey: const Key('edit_profile_hpl_field'),
                controller: _hplCtrl,
                label: 'Hari Perkiraan Lahir (HPL)',
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorText!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: KiaTheme.errorHighContrast,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  key: const Key('save_edit_profile_button'),
                  onPressed: _save,
                  icon: const Icon(Icons.save_rounded),
                  label: const Text(
                    'Simpan Perubahan Profil',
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
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final TextInputType keyboardType;

  const _EditField({
    required this.fieldKey,
    required this.controller,
    required this.label,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: KiaTheme.inputFillPink.withValues(alpha: 0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
