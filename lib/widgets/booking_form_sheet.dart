import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';

/// Form Pendaftaran Kunjungan Klinik (S03 — ADR-02 & State Matrix M6–M8):
/// - Auto-Fill NIK 16 digit & No. BPJS dari akun aktif
/// - Pilihan Slot Faskes + Soft-Hold Kuota 3 Menit (`MM:SS`)
/// - Auto-Save Draft isian keluhan & kesiapan pasien
/// - Proteksi UUID Idempotency Key (anti double-booking)
/// - Penanganan Conflict (slot penuh) dengan rekomendasi jadwal pengganti 1-ketukan
class BookingFormSheet extends StatefulWidget {
  final KiaStateController controller;

  const BookingFormSheet({super.key, required this.controller});

  @override
  State<BookingFormSheet> createState() => _BookingFormSheetState();
}

class _BookingFormSheetState extends State<BookingFormSheet> {
  late String _selectedSlotId;
  late PatientReadinessOption _readiness;
  late TextEditingController _notesController;
  late String _idempotencyKey;

  BookingSubmitOutcome? _lastOutcome;

  @override
  void initState() {
    super.initState();
    final draft = widget.controller.bookingDraft;
    _selectedSlotId = draft.selectedSlotId ?? widget.controller.slots.first.id;
    _readiness = draft.readiness;
    _notesController = TextEditingController(text: draft.complaintNotes);
    _idempotencyKey = widget.controller.createIdempotencyKey();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.startSoftHold(_selectedSlotId);
      }
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  ClinicSlot get _selectedSlot => widget.controller.slots.firstWhere(
        (s) => s.id == _selectedSlotId,
        orElse: () => widget.controller.slots.first,
      );

  void _selectSlot(String slotId) {
    setState(() {
      _selectedSlotId = slotId;
      _lastOutcome = null;
    });
    widget.controller.startSoftHold(slotId);
    _persistDraft();
  }

  void _persistDraft() {
    widget.controller.saveBookingDraft(
      BookingFormDraft(
        selectedSlotId: _selectedSlotId,
        readiness: _readiness,
        complaintNotes: _notesController.text,
      ),
    );
  }

  Future<void> _submit({ClinicSlot? overrideSlot}) async {
    final slot = overrideSlot ?? _selectedSlot;
    final outcome = await widget.controller.submitBooking(
      slot: slot,
      idempotencyKey: _idempotencyKey,
      readiness: _readiness,
      notes: _notesController.text,
    );
    if (!mounted) return;

    if (outcome.state == BookingFlowState.success ||
        outcome.state == BookingFlowState.offline) {
      Navigator.of(context).pop(outcome);
      return;
    }

    setState(() => _lastOutcome = outcome);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final user = ctrl.user;

    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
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
                        'Daftar Kunjungan Klinik',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: KiaTheme.textHighContrast,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        ctrl.releaseSoftHold();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                // Indikator Soft-Hold Kuota 3 Menit
                if (ctrl.hasActiveSoftHold)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F4F1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: KiaTheme.actionHighContrastTeal.withValues(
                          alpha: 0.35,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.timer_rounded,
                          size: 18,
                          color: KiaTheme.actionHighContrastTeal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Kuota ditahan sementara (Soft-Hold): ${ctrl.formattedSoftHoldCountdown}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: KiaTheme.actionHighContrastTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                // Kartu Auto-Fill NIK & No. BPJS
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: KiaTheme.inputFillPink.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Data Pasien (Auto-Fill Terverifikasi)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: KiaTheme.textHighContrast,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${user.fullName} • NIK: ${user.nik}\nNo. BPJS: ${user.bpjsNumber} • Gol. Darah: ${user.bloodType}',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: KiaTheme.textHighContrast,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Pilih Slot Layanan & Faskes:',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: KiaTheme.textHighContrast,
                  ),
                ),
                const SizedBox(height: 8),
                ...ctrl.slots.map((slot) {
                  final selected = slot.id == _selectedSlotId;
                  final accent = slot.category == KiaServiceCategory.kehamilan
                      ? KiaTheme.scheduleAccentPink
                      : KiaTheme.scheduleAccentTeal;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      key: Key('slot_option_${slot.id}'),
                      onTap: () => _selectSlot(slot.id),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? KiaTheme.actionHighContrastTeal
                                : KiaTheme.toggleTrackBeige,
                            width: selected ? 2 : 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 40,
                              decoration: BoxDecoration(
                                color: accent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    slot.serviceTitle,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: KiaTheme.textHighContrast,
                                    ),
                                  ),
                                  Text(
                                    '${slot.facilityName} • ${slot.dateLabel} (${slot.timeLabel})',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: KiaTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: KiaTheme.softCreamBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Sisa ${slot.remainingQuota}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: KiaTheme.actionHighContrastTeal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                const Text(
                  'Kesiapan Kunjungan:',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: KiaTheme.textHighContrast,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: PatientReadinessOption.values.map((opt) {
                    final selected = _readiness == opt;
                    return ChoiceChip(
                      label: Text(
                        opt.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : KiaTheme.textHighContrast,
                        ),
                      ),
                      selected: selected,
                      selectedColor: KiaTheme.actionHighContrastTeal,
                      backgroundColor: Colors.white,
                      onSelected: (_) {
                        setState(() => _readiness = opt);
                        _persistDraft();
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('booking_notes_field'),
                  controller: _notesController,
                  onChanged: (_) => _persistDraft(),
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Catatan Keluhan / Auto-Save Draft (Opsional)',
                    hintText: 'Contoh: Cek tekanan darah & vitamin TTD',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: KiaTheme.toggleTrackBeige,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile.adaptive(
                    key: const Key('simulate_conflict_switch'),
                    contentPadding: EdgeInsets.zero,
                    value: ctrl.simulateConflictNextSubmit,
                    onChanged: ctrl.setSimulateConflictNextSubmit,
                    activeTrackColor: KiaTheme.offlineAmberBorder,
                    title: const Text(
                      'Simulasikan Conflict (Slot Penuh)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: KiaTheme.textHighContrast,
                      ),
                    ),
                    subtitle: const Text(
                      'Uji rekomendasi jadwal pengganti 1-ketukan tanpa kehilangan data.',
                      style: TextStyle(fontSize: 11, color: KiaTheme.textMuted),
                    ),
                  ),
                ),
                if (_lastOutcome?.state == BookingFlowState.conflict) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: KiaTheme.offlineAmberBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: KiaTheme.offlineAmberBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _lastOutcome!.message,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: KiaTheme.offlineAmberText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ..._lastOutcome!.alternativeSlots.map(
                          (alt) => Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                key: Key('alt_slot_btn_${alt.id}'),
                                onPressed: ctrl.isSubmittingBooking
                                    ? null
                                    : () => _submit(overrideSlot: alt),
                                icon: const Icon(Icons.flash_on_rounded, size: 16),
                                label: Text(
                                  'Pindah 1-Ketukan: ${alt.facilityName} (${alt.timeLabel})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      KiaTheme.actionHighContrastTeal,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    key: const Key('submit_booking_button'),
                    onPressed: ctrl.isSubmittingBooking ? null : () => _submit(),
                    icon: ctrl.isSubmittingBooking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline_rounded),
                    label: Text(
                      ctrl.isSubmittingBooking
                          ? 'Memproses Pendaftaran...'
                          : 'Konfirmasi Booking Kunjungan',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KiaTheme.actionHighContrastTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
