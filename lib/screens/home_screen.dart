import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';

/// Layar S02: Beranda Dual-Mode ('ibu hebat (hamil)' & 'ibu hebat (anak)')
/// Sesuai desain Figma (Android Compact - 6 & 7) + Penyempurnaan M6/M7:
/// - Segmented Toggle Dual-Mode (#EDE8DC)
/// - Tab Hamil: Kartu Dusty Pink (#E2B4BD) 32 Minggu, HPL 15 Sep 2026, Kondisi Janin Sehat
/// - Tombol Darurat 'Panggil Ambulan' WCAG 2.1 AA (#B42318) dengan Slide-to-Call (anti-balita)
/// - Tab Anak: Sub-Selector Multi-Child (Peer Review #1), Kartu Toska (#83C5BE) 9 Bulan, Fase Aktif Merangkak, CTA 'Jadwal Imunisasi'
class HomeScreen extends StatefulWidget {
  final KiaStateController controller;
  final VoidCallback onOpenSchedule;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenSchedule,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isPregnancyTab = true;
  double _ambulanceSlideValue = 0.0;

  void _showEmergencyConfirmationDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(
              Icons.emergency_rounded,
              color: KiaTheme.errorHighContrast,
              size: 28,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Konfirmasi Panggilan Darurat',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: KiaTheme.errorHighContrast,
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'Hubungkan segera ke layanan Ambulan Siaga P4K & IGD RS. PUP terdekat?\n\n'
          'Catatan: Fitur panggilan darurat masih dalam mode simulasi (Progres 40%).',
          style: TextStyle(fontSize: 13.5, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _ambulanceSlideValue = 0.0);
              Navigator.of(ctx).pop();
            },
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              setState(() => _ambulanceSlideValue = 0.0);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: KiaTheme.errorHighContrast,
                  content: Text(
                    'Simulasi Panggilan Darurat diteruskan ke Ambulan IGD RS. PUP.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.call_rounded),
            label: const Text('Hubungi Sekarang'),
            style: ElevatedButton.styleFrom(
              backgroundColor: KiaTheme.errorHighContrast,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final user = ctrl.user;
    final selectedChild = ctrl.selectedChild;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Segmented Toggle Dual-Mode sesuai Figma (Rectangle 7: #EDE8DC, r=15)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: KiaTheme.toggleTrackBeige,
              borderRadius: BorderRadius.circular(KiaTheme.figmaCornerRadius),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SegmentButton(
                    key: const Key('toggle_hamil'),
                    label: 'ibu hebat (hamil)',
                    isActive: _isPregnancyTab,
                    activeColor: KiaTheme.pregnancyCardPink,
                    onTap: () => setState(() => _isPregnancyTab = true),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _SegmentButton(
                    key: const Key('toggle_anak'),
                    label: 'ibu hebat (anak)',
                    isActive: !_isPregnancyTab,
                    activeColor: KiaTheme.chipBoyTeal,
                    onTap: () => setState(() => _isPregnancyTab = false),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _isPregnancyTab
                ? _buildPregnancyView(
                    weeks: user.pregnancyWeeks,
                    hplDate: user.hplDate,
                    fetalCondition: user.fetalCondition,
                  )
                : _buildChildView(ctrl, selectedChild),
          ),

          const SizedBox(height: 18),
          // Status Progres Implementasi (Tahap M7 — ~40%)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
              border: Border.all(
                color: KiaTheme.dustyRosePregnancy.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progres Pengembangan Aplikasi',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: KiaTheme.textHighContrast,
                      ),
                    ),
                    Text(
                      '40%',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: KiaTheme.actionHighContrastTeal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(
                    value: 0.40,
                    minHeight: 8,
                    backgroundColor: KiaTheme.toggleTrackBeige,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      KiaTheme.actionHighContrastTeal,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Selesai: Autentikasi (S01/S01b), Beranda Dual-Mode (S02), & Notifikasi H-1 (S04).\n'
                  'Tahap M8–M9: Booking Faskes (S03), Edukasi Offline (S05), & Profil BPJS/RBAC (S06).',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    color: KiaTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPregnancyView({
    required String weeks,
    required String hplDate,
    required String fetalCondition,
  }) {
    return Column(
      key: const ValueKey('pregnancy_tab_view'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: KiaTheme.pregnancyCardPink,
            borderRadius: BorderRadius.circular(KiaTheme.heroCardRadius),
            boxShadow: [
              BoxShadow(
                color: KiaTheme.pregnancyCardPink.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    weeks,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const Icon(
                    Icons.pregnant_woman_rounded,
                    size: 38,
                    color: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'HPL : $hplDate',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: KiaTheme.pillSurfaceNeutral,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  fetalCondition,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: KiaTheme.textHighContrast,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Tombol Darurat 'Panggil Ambulan' WCAG 2.1 AA (#B42318) + Slide-to-Call
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          decoration: BoxDecoration(
            color: KiaTheme.errorHighContrast,
            borderRadius: BorderRadius.circular(KiaTheme.heroCardRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.local_hospital_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Panggil Ambulan (Darurat P4K)',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const Key('emergency_quick_confirm_button'),
                    onPressed: _showEmergencyConfirmationDialog,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      minimumSize: const Size(48, 36),
                    ),
                    child: const Text(
                      '1-Tap',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Geser ke kanan untuk memanggil (aman dari sentuhan tidak sengaja balita):',
                style: TextStyle(fontSize: 11.5, color: Colors.white70),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: Colors.white,
                  inactiveTrackColor: Colors.white30,
                  thumbColor: Colors.white,
                  overlayColor: Colors.white24,
                  trackHeight: 6,
                ),
                child: Slider(
                  key: const Key('ambulance_slide_to_call'),
                  value: _ambulanceSlideValue,
                  onChanged: (val) =>
                      setState(() => _ambulanceSlideValue = val),
                  onChangeEnd: (val) {
                    if (val >= 0.85) {
                      _showEmergencyConfirmationDialog();
                    } else {
                      setState(() => _ambulanceSlideValue = 0.0);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChildView(KiaStateController ctrl, ChildProfile selectedChild) {
    return Column(
      key: const ValueKey('child_tab_view'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Icon(
              Icons.child_care_rounded,
              size: 18,
              color: KiaTheme.actionHighContrastTeal,
            ),
            SizedBox(width: 6),
            Text(
              'Pilih Profil Anak:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: KiaTheme.textHighContrast,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: List.generate(ctrl.children.length, (idx) {
            final child = ctrl.children[idx];
            final isSelected = idx == ctrl.selectedChildIndex;
            return ChoiceChip(
              key: Key('child_chip_$idx'),
              label: Text(
                '${child.name} (${child.ageLabel})',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : KiaTheme.textHighContrast,
                ),
              ),
              selected: isSelected,
              selectedColor: KiaTheme.actionHighContrastTeal,
              backgroundColor: Colors.white,
              onSelected: (_) => ctrl.selectChild(idx),
            );
          }),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: KiaTheme.chipBoyTeal,
            borderRadius: BorderRadius.circular(KiaTheme.heroCardRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedChild.ageLabel,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const Icon(
                    Icons.child_care_rounded,
                    size: 38,
                    color: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                selectedChild.phaseLabel,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                key: const Key('cta_jadwal_imunisasi'),
                onPressed: widget.onOpenSchedule,
                icon: const Icon(Icons.calendar_month_rounded, size: 18),
                label: const Text(
                  'Jadwal Imunisasi',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: KiaTheme.actionHighContrastTeal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(48, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _SegmentButton({
    super.key,
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
            color: isActive ? Colors.white : KiaTheme.textHighContrast,
          ),
        ),
      ),
    );
  }
}
