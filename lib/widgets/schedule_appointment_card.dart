import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../theme/kia_theme.dart';

/// Kartu jadwal kunjungan bergaya Figma Frame `Android Compact - 3` (S03):
/// - Pita aksen samping melengkung (`#E5989B` untuk Kehamilan, `#83C5BE` untuk Imunisasi Anak)
/// - Kartu putih `r=20` dengan judul layanan, tanggal, lokasi faskes, kode booking, dan badge status
class ScheduleAppointmentCard extends StatelessWidget {
  final KiaAppointment appointment;
  final VoidCallback onTap;

  const ScheduleAppointmentCard({
    super.key,
    required this.appointment,
    required this.onTap,
  });

  Color get _accentBarColor {
    if (appointment.status == BookingStatus.dibatalkan) {
      return KiaTheme.textMuted;
    }
    return appointment.category == KiaServiceCategory.kehamilan
        ? KiaTheme.scheduleAccentPink
        : KiaTheme.scheduleAccentTeal;
  }

  (Color bg, Color fg) get _statusColors {
    return switch (appointment.status) {
      BookingStatus.terjadwalResmi => (
        const Color(0xFFE6F4F1),
        KiaTheme.actionHighContrastTeal,
      ),
      BookingStatus.menungguKoneksi => (
        KiaTheme.offlineAmberBg,
        KiaTheme.offlineAmberText,
      ),
      BookingStatus.jadwalDiubahFaskes => (
        KiaTheme.inputFillPink,
        KiaTheme.errorHighContrast,
      ),
      BookingStatus.selesai => (
        KiaTheme.pillSurfaceNeutral,
        KiaTheme.textHighContrast,
      ),
      BookingStatus.dibatalkan => (
        const Color(0xFFFDECEC),
        KiaTheme.errorHighContrast,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (statusBg, statusFg) = _statusColors;
    final isCancelled = appointment.status == BookingStatus.dibatalkan;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _accentBarColor,
        borderRadius: BorderRadius.circular(KiaTheme.heroCardRadius),
        boxShadow: KiaTheme.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('schedule_card_${appointment.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(KiaTheme.heroCardRadius),
          child: Container(
            margin: const EdgeInsets.only(left: 8),
            padding: const EdgeInsets.fromLTRB(18, 16, 16, 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        appointment.serviceTitle,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isCancelled
                              ? KiaTheme.textMuted
                              : KiaTheme.textHighContrast,
                          decoration: isCancelled
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        appointment.status.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: statusFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      size: 16,
                      color: KiaTheme.actionHighContrastTeal,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${appointment.dateLabel} • ${appointment.timeLabel}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: KiaTheme.textHighContrast,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: KiaTheme.errorHighContrast,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        appointment.childName != null
                            ? '${appointment.facilityName} • ${appointment.childName}'
                            : appointment.facilityName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: KiaTheme.textHighContrast,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: KiaTheme.softCreamBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        appointment.bookingCode,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: KiaTheme.textHighContrast,
                        ),
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(
                          Icons.qr_code_rounded,
                          size: 15,
                          color: KiaTheme.actionHighContrastTeal,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'QR & Detail',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: KiaTheme.actionHighContrastTeal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
