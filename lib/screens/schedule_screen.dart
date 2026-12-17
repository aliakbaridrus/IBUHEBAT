import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';
import '../widgets/appointment_detail_sheet.dart';
import '../widgets/booking_form_sheet.dart';
import '../widgets/reschedule_dialog.dart';
import '../widgets/schedule_appointment_card.dart';

/// Layar S03: Jadwal Mendatang & Booking Klinik
/// Mengikuti Frame `Android Compact - 3` pada Figma:
/// - Judul "Jadwal Mendatang"
/// - Kartu putih dengan pita aksen samping pink (#E5989B) & toska (#83C5BE)
/// - Tombol "Cek Status Server" (Idempotent Sync) & tombol "Daftar Kunjungan Baru"
class ScheduleScreen extends StatefulWidget {
  final KiaStateController controller;

  const ScheduleScreen({super.key, required this.controller});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  KiaServiceCategory? _selectedCategory;
  bool _isSyncing = false;

  Future<void> _openBookingForm() async {
    final outcome = await showModalBottomSheet<BookingSubmitOutcome>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BookingFormSheet(controller: widget.controller),
    );

    if (!mounted || outcome == null) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: outcome.state == BookingFlowState.offline
            ? KiaTheme.offlineAmberText
            : KiaTheme.actionHighContrastTeal,
        content: Text(outcome.message),
      ),
    );
  }

  Future<void> _handleSyncServer() async {
    setState(() => _isSyncing = true);
    final result = await widget.controller.checkServerStatus();
    if (!mounted) return;
    setState(() => _isSyncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: widget.controller.isOfflineMode
            ? KiaTheme.offlineAmberText
            : KiaTheme.actionHighContrastTeal,
        content: Text(result),
      ),
    );
  }

  Future<void> _openReschedule(KiaAppointment apt) async {
    final chosenSlot = await showDialog<ClinicSlot>(
      context: context,
      builder: (_) => RescheduleDialog(
        appointment: apt,
        availableSlots: widget.controller.slots,
      ),
    );
    if (!mounted || chosenSlot == null) return;
    final updated = widget.controller.rescheduleAppointment(
      appointmentId: apt.id,
      newSlot: chosenSlot,
    );
    if (updated != null) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: KiaTheme.actionHighContrastTeal,
          content: Text(
            'Jadwal ${updated.bookingCode} dipindahkan ke ${chosenSlot.facilityName} (${chosenSlot.dateLabel} • ${chosenSlot.timeLabel}).',
          ),
        ),
      );
    }
  }

  void _openDetail(KiaAppointment apt) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AppointmentDetailSheet(
        appointment: apt,
        patientNik: widget.controller.user.nik,
        bpjsNumber: widget.controller.user.bpjsNumber,
        onRescheduleAppointment: () => _openReschedule(apt),
        onCancelAppointment: () {
          widget.controller.cancelAppointment(apt.id);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: KiaTheme.errorHighContrast,
              content: Text('Jadwal ${apt.bookingCode} telah dibatalkan.'),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final filtered = ctrl.appointments.where((apt) {
      if (_selectedCategory == null) return true;
      return apt.category == _selectedCategory;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Jadwal Mendatang',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: KiaTheme.textHighContrast,
                ),
              ),
              ElevatedButton.icon(
                key: const Key('open_booking_form_button'),
                onPressed: _openBookingForm,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Booking',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: KiaTheme.actionHighContrastTeal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(48, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Bar Status Sinkronisasi & Idempotent Sync (TC03)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: KiaTheme.softCardShadow,
            ),
            child: Row(
              children: [
                Icon(
                  ctrl.pendingSyncCount > 0
                      ? Icons.sync_problem_rounded
                      : Icons.verified_rounded,
                  size: 18,
                  color: ctrl.pendingSyncCount > 0
                      ? KiaTheme.offlineAmberBorder
                      : KiaTheme.actionHighContrastTeal,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ctrl.pendingSyncCount > 0
                        ? '${ctrl.pendingSyncCount} jadwal menunggu koneksi'
                        : 'Sinkron terakhir: ${ctrl.lastSyncedAt}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: KiaTheme.textHighContrast,
                    ),
                  ),
                ),
                TextButton.icon(
                  key: const Key('check_server_status_button'),
                  onPressed: _isSyncing ? null : _handleSyncServer,
                  icon: _isSyncing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync_rounded, size: 16),
                  label: const Text(
                    'Cek Server',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: KiaTheme.actionHighContrastTeal,
                    minimumSize: const Size(48, 36),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Filter Kategori Layanan
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterPill(
                  label: 'Semua (${ctrl.appointments.length})',
                  selected: _selectedCategory == null,
                  onTap: () => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Kehamilan',
                  selected: _selectedCategory == KiaServiceCategory.kehamilan,
                  onTap: () => setState(
                    () => _selectedCategory = KiaServiceCategory.kehamilan,
                  ),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Imunisasi Anak',
                  selected:
                      _selectedCategory == KiaServiceCategory.imunisasiAnak,
                  onTap: () => setState(
                    () => _selectedCategory = KiaServiceCategory.imunisasiAnak,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.event_busy_rounded,
                    size: 40,
                    color: KiaTheme.textMuted,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Belum ada jadwal pada kategori ini.',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: KiaTheme.textMuted,
                    ),
                  ),
                ],
              ),
            )
          else
            ...filtered.map(
              (apt) => ScheduleAppointmentCard(
                appointment: apt,
                onTap: () => _openDetail(apt),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : KiaTheme.textHighContrast,
        ),
      ),
      selected: selected,
      selectedColor: KiaTheme.actionHighContrastTeal,
      backgroundColor: Colors.white,
      onSelected: (_) => onTap(),
    );
  }
}
