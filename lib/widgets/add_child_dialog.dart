import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../theme/kia_theme.dart';

/// Data hasil isian form Tambah Profil Anak.
class NewChildFormResult {
  final String name;
  final String ageLabel;
  final String phaseLabel;
  final String nextVaccine;
  final BabyGenderOption gender;

  const NewChildFormResult({
    required this.name,
    required this.ageLabel,
    required this.phaseLabel,
    required this.nextVaccine,
    required this.gender,
  });
}

/// Dialog Tambah Profil Anak (Multi-Child Support pada S02 Beranda Anak).
class AddChildDialog extends StatefulWidget {
  const AddChildDialog({super.key});

  @override
  State<AddChildDialog> createState() => _AddChildDialogState();
}

class _AddChildDialogState extends State<AddChildDialog> {
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController(text: '6 Bulan');
  final _phaseCtrl = TextEditingController(text: 'Fase Mulai MPASI');
  final _vaccineCtrl = TextEditingController(text: 'Imunisasi DPT-HB-Hib 3');
  BabyGenderOption _gender = BabyGenderOption.belumTahu;
  String? _errorText;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _phaseCtrl.dispose();
    _vaccineCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty || _ageCtrl.text.trim().isEmpty) {
      setState(() => _errorText = 'Nama anak dan usia wajib diisi.');
      return;
    }
    Navigator.of(context).pop(
      NewChildFormResult(
        name: _nameCtrl.text.trim(),
        ageLabel: _ageCtrl.text.trim(),
        phaseLabel: _phaseCtrl.text.trim().isEmpty
            ? 'Fase Tumbuh Kembang Aktif'
            : _phaseCtrl.text.trim(),
        nextVaccine: _vaccineCtrl.text.trim().isEmpty
            ? 'Kontrol Tumbuh Kembang Posyandu'
            : _vaccineCtrl.text.trim(),
        gender: _gender,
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
                    Icons.child_care_rounded,
                    color: KiaTheme.actionHighContrastTeal,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Tambah Profil Anak',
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
              _DialogInput(
                fieldKey: const Key('add_child_name_field'),
                controller: _nameCtrl,
                label: 'Nama Anak',
                hint: 'Contoh: Nadira (Anak ke-3)',
              ),
              const SizedBox(height: 10),
              _DialogInput(
                fieldKey: const Key('add_child_age_field'),
                controller: _ageCtrl,
                label: 'Usia Anak',
                hint: 'Contoh: 6 Bulan / 2 Tahun',
              ),
              const SizedBox(height: 10),
              _DialogInput(
                fieldKey: const Key('add_child_phase_field'),
                controller: _phaseCtrl,
                label: 'Fase Tumbuh Kembang',
                hint: 'Contoh: Fase Mulai MPASI',
              ),
              const SizedBox(height: 10),
              _DialogInput(
                fieldKey: const Key('add_child_vaccine_field'),
                controller: _vaccineCtrl,
                label: 'Target Imunisasi / Kontrol',
                hint: 'Contoh: Imunisasi Campak (MR-1)',
              ),
              const SizedBox(height: 12),
              const Text(
                'Jenis Kelamin (Tema Kartu Figma):',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: KiaTheme.textHighContrast,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: BabyGenderOption.values.map((opt) {
                  final selected = _gender == opt;
                  final bg = KiaTheme.childCardColorFor(opt);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        key: Key('add_child_gender_${opt.name}'),
                        onTap: () => setState(() => _gender = opt),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? KiaTheme.textHighContrast
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            opt.label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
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
                  key: const Key('save_new_child_button'),
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text(
                    'Simpan Profil Anak',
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

class _DialogInput extends StatelessWidget {
  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String hint;

  const _DialogInput({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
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
