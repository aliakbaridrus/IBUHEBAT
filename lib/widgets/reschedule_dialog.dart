import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../theme/kia_theme.dart';

/// Dialog Ubah Jadwal (Reschedule) kunjungan faskes pada layar S03.
class RescheduleDialog extends StatefulWidget {
  final KiaAppointment appointment;
  final List<ClinicSlot> availableSlots;

  const RescheduleDialog({
    super.key,
    required this.appointment,
    required this.availableSlots,
  });

  @override
  State<RescheduleDialog> createState() => _RescheduleDialogState();
}

class _RescheduleDialogState extends State<RescheduleDialog> {
  late String _selectedSlotId;

  @override
  void initState() {
    super.initState();
    final preferred = widget.availableSlots.firstWhere(
      (s) =>
          s.facilityName != widget.appointment.facilityName ||
          s.timeLabel != widget.appointment.timeLabel ||
          s.dateLabel != widget.appointment.dateLabel,
      orElse: () => widget.availableSlots.first,
    );
    _selectedSlotId = preferred.id;
  }

  ClinicSlot get _chosenSlot => widget.availableSlots.firstWhere(
        (s) => s.id == _selectedSlotId,
        orElse: () => widget.availableSlots.first,
      );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: KiaTheme.appBgLight,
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
                    Icons.edit_calendar_rounded,
                    color: KiaTheme.actionHighContrastTeal,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Ubah Jadwal Kunjungan',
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
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: KiaTheme.softCreamBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Jadwal saat ini: ${widget.appointment.serviceTitle}\n'
                  '${widget.appointment.facilityName} • ${widget.appointment.dateLabel} (${widget.appointment.timeLabel})',
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: KiaTheme.textHighContrast,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pilih Slot Pengganti:',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: KiaTheme.textHighContrast,
                ),
              ),
              const SizedBox(height: 8),
              ...widget.availableSlots.map((slot) {
                final selected = slot.id == _selectedSlotId;
                final accent = slot.category == KiaServiceCategory.kehamilan
                    ? KiaTheme.scheduleAccentPink
                    : KiaTheme.scheduleAccentTeal;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    key: Key('reschedule_slot_${slot.id}'),
                    onTap: () => setState(() => _selectedSlotId = slot.id),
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
                            width: 8,
                            height: 36,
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
                                    fontSize: 13.5,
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
                          Text(
                            'Sisa ${slot.remainingQuota}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: KiaTheme.actionHighContrastTeal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  key: const Key('confirm_reschedule_button'),
                  onPressed: () => Navigator.of(context).pop(_chosenSlot),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text(
                    'Konfirmasi Perubahan Jadwal',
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
