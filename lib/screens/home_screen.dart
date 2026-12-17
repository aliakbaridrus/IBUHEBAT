import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../models/kia_models.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';
import '../widgets/add_child_dialog.dart';
import '../widgets/health_history_sheet.dart';

/// Layar S02: Beranda Dual-Mode ('ibu hebat (hamil)' & 'ibu hebat (anak)')
/// Sesuai desain Figma (Android Compact - 6, 7, 8, & 9) + Penyempurnaan M6–M8:
/// - Segmented Toggle Dual-Mode (#EDE8DC)
/// - Tab Hamil: Kartu Dusty Pink (#E2B4BD) 32 Minggu, HPL 15 Sep 2026, Kondisi Janin Sehat
/// - Tombol Darurat 'Panggil Ambulan' WCAG 2.1 AA (#B42318) dengan Slide-to-Call (anti-balita)
/// - Tab Anak: Sub-Selector Multi-Child, Kartu adaptif gender Figma (#83C5BE / #E5989B / #B8CFB3), CTA 'Jadwal Imunisasi'
/// - Ringkasan Jadwal Terdekat & pintasan cepat menuju modul S03/S05/S06
class HomeScreen extends StatefulWidget {
  final KiaStateController controller;
  final VoidCallback onOpenSchedule;
  final VoidCallback? onOpenEducation;
  final VoidCallback? onOpenProfile;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenSchedule,
    this.onOpenEducation,
    this.onOpenProfile,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isPregnancyTab = true;
  double _ambulanceSlideValue = 0.0;

  Future<void> _openAddChildDialog() async {
    final result = await showDialog<NewChildFormResult>(
      context: context,
      builder: (_) => const AddChildDialog(),
    );
    if (!mounted || result == null) return;
    widget.controller.addChildProfile(
      name: result.name,
      ageLabel: result.ageLabel,
      phaseLabel: result.phaseLabel,
      nextVaccine: result.nextVaccine,
      gender: result.gender,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: KiaTheme.actionHighContrastTeal,
        content: Text('Profil ${result.name} berhasil ditambahkan.'),
      ),
    );
  }

  void _openHealthHistory({KiaServiceCategory? category}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HealthHistorySheet(
        controller: widget.controller,
        initialCategory: category,
      ),
    );
  }

  void _showEmergencyConfirmationDialog() {
    final p4k = widget.controller.p4kSticker;
    final bloodType = widget.controller.user.bloodType;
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
        content: Text(
          'Hubungkan segera ke layanan ${p4k.transportProvider} & IGD ${p4k.plannedFacility}?\n\n'
          'Golongan Darah Ibu: $bloodType\n'
          'Calon Pendonor P4K: ${p4k.bloodDonorName}\n'
          'Kontak Keluarga: ${p4k.emergencyFamilyContact} (${p4k.emergencyFamilyPhone})',
          style: const TextStyle(fontSize: 13.5, height: 1.4),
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
          _buildUpcomingSummaryCard(ctrl),
          const SizedBox(height: 14),
          _buildQuickActionRow(),
        ],
      ),
    );
  }

  Widget _buildUpcomingSummaryCard(KiaStateController ctrl) {
    final activeAppointments = ctrl.appointments
        .where((a) => a.status != BookingStatus.dibatalkan)
        .toList();
    final nextApt = activeAppointments.isNotEmpty
        ? activeAppointments.first
        : null;
    final accentColor = nextApt?.category == KiaServiceCategory.imunisasiAnak
        ? KiaTheme.scheduleAccentTeal
        : KiaTheme.scheduleAccentPink;

    return Container(
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
        boxShadow: KiaTheme.softCardShadow,
      ),
      child: Container(
        margin: const EdgeInsets.only(left: 7),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.event_available_rounded,
                      size: 18,
                      color: KiaTheme.actionHighContrastTeal,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Jadwal Terdekat Bunda',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: KiaTheme.textHighContrast,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: widget.onOpenSchedule,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(48, 32),
                    foregroundColor: KiaTheme.actionHighContrastTeal,
                  ),
                  child: const Text(
                    'Lihat Semua',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const Divider(height: 14),
            if (nextApt == null)
              const Text(
                'Belum ada jadwal aktif. Ketuk "Lihat Semua" untuk mendaftar kunjungan klinik.',
                style: TextStyle(fontSize: 12.5, color: KiaTheme.textMuted),
              )
            else ...[
              Text(
                nextApt.serviceTitle,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: KiaTheme.textHighContrast,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: KiaTheme.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${nextApt.dateLabel} • ${nextApt.timeLabel}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: KiaTheme.textHighContrast,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 14,
                    color: KiaTheme.errorHighContrast,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${nextApt.facilityName} • Kode ${nextApt.bookingCode}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: KiaTheme.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionRow() {
    return Row(
      children: [
        Expanded(
          child: _QuickShortcutTile(
            key: const Key('shortcut_riwayat_kia'),
            icon: Icons.monitor_heart_rounded,
            label: 'Riwayat KIA',
            bgColor: KiaTheme.inputFillPink,
            onTap: () => _openHealthHistory(
              category: _isPregnancyTab
                  ? KiaServiceCategory.kehamilan
                  : KiaServiceCategory.imunisasiAnak,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickShortcutTile(
            icon: Icons.menu_book_rounded,
            label: 'Edukasi & P4K',
            bgColor: KiaTheme.cardCreamSurface,
            onTap: widget.onOpenEducation ?? widget.onOpenSchedule,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickShortcutTile(
            icon: Icons.badge_rounded,
            label: 'Kartu BPJS',
            bgColor: KiaTheme.toggleTrackBeige,
            onTap: widget.onOpenProfile ?? widget.onOpenSchedule,
          ),
        ),
      ],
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
    final activeGender = ctrl.activeChildThemeGender;
    final heroColor = KiaTheme.childCardColorFor(activeGender);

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
          children: [
            ...List.generate(ctrl.children.length, (idx) {
              final child = ctrl.children[idx];
              final isSelected = idx == ctrl.selectedChildIndex;
              return ChoiceChip(
                key: Key('child_chip_$idx'),
                label: Text(
                  '${child.name} (${child.ageLabel})',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? Colors.white
                        : KiaTheme.textHighContrast,
                  ),
                ),
                selected: isSelected,
                selectedColor: KiaTheme.actionHighContrastTeal,
                backgroundColor: Colors.white,
                onSelected: (_) => ctrl.selectChild(idx),
              );
            }),
            ActionChip(
              key: const Key('add_child_chip_button'),
              avatar: const Icon(
                Icons.add_rounded,
                size: 16,
                color: KiaTheme.actionHighContrastTeal,
              ),
              label: const Text(
                'Tambah Anak',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: KiaTheme.actionHighContrastTeal,
                ),
              ),
              backgroundColor: KiaTheme.softCreamBg,
              side: const BorderSide(
                color: KiaTheme.actionHighContrastTeal,
                width: 1.1,
              ),
              onPressed: _openAddChildDialog,
            ),
          ],
        ),
        const SizedBox(height: 12),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: heroColor,
            borderRadius: BorderRadius.circular(KiaTheme.heroCardRadius),
            boxShadow: [
              BoxShadow(
                color: heroColor.withValues(alpha: 0.35),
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
              const SizedBox(height: 4),
              Text(
                'Target Berikutnya: ${selectedChild.nextVaccine}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    key: const Key('cta_jadwal_imunisasi'),
                    onPressed: widget.onOpenSchedule,
                    icon: const Icon(Icons.calendar_month_rounded, size: 18),
                    label: const Text(
                      'Jadwal Imunisasi',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KiaTheme.pillSurfaceNeutral,
                      foregroundColor: KiaTheme.textHighContrast,
                      elevation: 0,
                      minimumSize: const Size(48, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Pratinjau tema kartu anak sesuai 3 frame Figma (Android Compact 7, 8, 9)
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text(
              'Tema Kartu:',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: KiaTheme.textMuted,
              ),
            ),
            const SizedBox(width: 8),
            ...BabyGenderOption.values.map((opt) {
              final swatch = KiaTheme.childCardColorFor(opt);
              final selected = activeGender == opt;
              return Padding(
                padding: const EdgeInsets.only(left: 6),
                child: InkWell(
                  key: Key('child_theme_${opt.name}'),
                  onTap: () => ctrl.setChildThemeGender(opt),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: swatch,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? KiaTheme.textHighContrast
                            : Colors.transparent,
                        width: 1.8,
                      ),
                    ),
                    child: Text(
                      opt.label,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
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

class _QuickShortcutTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final VoidCallback onTap;

  const _QuickShortcutTile({
    super.key,
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: KiaTheme.softCardShadow,
        ),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: KiaTheme.actionHighContrastTeal),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: KiaTheme.textHighContrast,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
