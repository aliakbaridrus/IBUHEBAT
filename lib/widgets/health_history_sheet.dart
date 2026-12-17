import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';

/// Lembar Riwayat Pemeriksaan KIA (ANC Ibu Hamil) & KMS/Imunisasi Anak.
/// Menyediakan filter kategori serta form tambah catatan pemeriksaan baru secara lokal.
class HealthHistorySheet extends StatefulWidget {
  final KiaStateController controller;
  final KiaServiceCategory? initialCategory;

  const HealthHistorySheet({
    super.key,
    required this.controller,
    this.initialCategory,
  });

  @override
  State<HealthHistorySheet> createState() => _HealthHistorySheetState();
}

class _HealthHistorySheetState extends State<HealthHistorySheet> {
  KiaServiceCategory? _filter;
  bool _showAddForm = false;

  final _titleCtrl = TextEditingController();
  final _facilityCtrl = TextEditingController(text: 'RS. PUP');
  final _measureCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  KiaServiceCategory _newCategory = KiaServiceCategory.kehamilan;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialCategory;
    _newCategory = widget.initialCategory ?? KiaServiceCategory.kehamilan;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _facilityCtrl.dispose();
    _measureCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _saveRecord() {
    if (_titleCtrl.text.trim().isEmpty || _measureCtrl.text.trim().isEmpty) {
      return;
    }
    widget.controller.addHealthRecord(
      dateLabel: '17 Des 2026',
      category: _newCategory,
      title: _titleCtrl.text,
      facilityName: _facilityCtrl.text.trim().isEmpty
          ? 'Puskesmas PUP'
          : _facilityCtrl.text,
      measurementSummary: _measureCtrl.text,
      clinicalNote: _noteCtrl.text.trim().isEmpty
          ? 'Kondisi terpantau baik dan tersimpan di Buku KIA Digital.'
          : _noteCtrl.text,
    );
    _titleCtrl.clear();
    _measureCtrl.clear();
    _noteCtrl.clear();
    setState(() => _showAddForm = false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final records = widget.controller.healthRecords.where((rec) {
          if (_filter == null) return true;
          return rec.category == _filter;
        }).toList();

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
                        'Riwayat Pemeriksaan KIA & KMS',
                        style: TextStyle(
                          fontSize: 18.5,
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
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            label: const Text('Semua'),
                            selected: _filter == null,
                            selectedColor: KiaTheme.actionHighContrastTeal,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _filter == null
                                  ? Colors.white
                                  : KiaTheme.textHighContrast,
                            ),
                            onSelected: (_) => setState(() => _filter = null),
                          ),
                          ChoiceChip(
                            label: const Text('ANC Hamil'),
                            selected: _filter == KiaServiceCategory.kehamilan,
                            selectedColor: KiaTheme.actionHighContrastTeal,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _filter == KiaServiceCategory.kehamilan
                                  ? Colors.white
                                  : KiaTheme.textHighContrast,
                            ),
                            onSelected: (_) => setState(
                              () => _filter = KiaServiceCategory.kehamilan,
                            ),
                          ),
                          ChoiceChip(
                            label: const Text('KMS Anak'),
                            selected:
                                _filter == KiaServiceCategory.imunisasiAnak,
                            selectedColor: KiaTheme.actionHighContrastTeal,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _filter == KiaServiceCategory.imunisasiAnak
                                  ? Colors.white
                                  : KiaTheme.textHighContrast,
                            ),
                            onSelected: (_) => setState(
                              () => _filter = KiaServiceCategory.imunisasiAnak,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('toggle_add_health_record_button'),
                      onPressed: () =>
                          setState(() => _showAddForm = !_showAddForm),
                      icon: Icon(
                        _showAddForm ? Icons.close_rounded : Icons.add_rounded,
                        size: 18,
                      ),
                      label: Text(
                        _showAddForm ? 'Tutup' : 'Catat',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: KiaTheme.actionHighContrastTeal,
                      ),
                    ),
                  ],
                ),
                if (_showAddForm) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: KiaTheme.toggleTrackBeige),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Tambah Catatan Pemeriksaan Baru',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: KiaTheme.textHighContrast,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: KiaServiceCategory.values.map((cat) {
                            final selected = _newCategory == cat;
                            return ChoiceChip(
                              label: Text(cat.label),
                              selected: selected,
                              selectedColor: KiaTheme.actionHighContrastTeal,
                              labelStyle: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : KiaTheme.textHighContrast,
                              ),
                              onSelected: (_) =>
                                  setState(() => _newCategory = cat),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          key: const Key('health_record_title_field'),
                          controller: _titleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Judul Pemeriksaan',
                            hintText: 'Contoh: Kontrol ANC K6 / Timbang Balita',
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          key: const Key('health_record_measure_field'),
                          controller: _measureCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Hasil Pengukuran (TD / BB / DJJ)',
                            hintText: 'Contoh: TD 120/78 mmHg • BB 63 kg',
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _facilityCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Fasilitas Kesehatan',
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _noteCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Catatan Bidan / Dokter (Opsional)',
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          key: const Key('save_health_record_button'),
                          onPressed: _saveRecord,
                          icon: const Icon(Icons.save_rounded, size: 18),
                          label: const Text(
                            'Simpan Catatan KIA',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: KiaTheme.actionHighContrastTeal,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                ...records.map((rec) {
                  final accent = rec.category == KiaServiceCategory.kehamilan
                      ? KiaTheme.scheduleAccentPink
                      : KiaTheme.scheduleAccentTeal;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: KiaTheme.softCardShadow,
                    ),
                    child: Container(
                      margin: const EdgeInsets.only(left: 7),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  rec.title,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: KiaTheme.textHighContrast,
                                  ),
                                ),
                              ),
                              Text(
                                rec.dateLabel,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: KiaTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            rec.facilityName,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: KiaTheme.actionHighContrastTeal,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: KiaTheme.softCreamBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              rec.measurementSummary,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: KiaTheme.textHighContrast,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            rec.clinicalNote,
                            style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.4,
                              color: KiaTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
