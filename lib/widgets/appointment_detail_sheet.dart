import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../theme/kia_theme.dart';
import 'offline_qr_card.dart';

/// Lembar detail kunjungan klinik (S03):
/// Menampilkan Offline QR Code siap pindai loket, ringkasan layanan,
/// pemetaan HL7 FHIR R4 Appointment (SATUSEHAT Kemenkes RI), dan aksi pembatalan jadwal.
class AppointmentDetailSheet extends StatefulWidget {
  final KiaAppointment appointment;
  final String patientNik;
  final String bpjsNumber;
  final VoidCallback onCancelAppointment;
  final VoidCallback? onRescheduleAppointment;

  const AppointmentDetailSheet({
    super.key,
    required this.appointment,
    required this.patientNik,
    required this.bpjsNumber,
    required this.onCancelAppointment,
    this.onRescheduleAppointment,
  });

  @override
  State<AppointmentDetailSheet> createState() => _AppointmentDetailSheetState();
}

class _AppointmentDetailSheetState extends State<AppointmentDetailSheet> {
  bool _showFhirJson = false;

  @override
  Widget build(BuildContext context) {
    final apt = widget.appointment;
    final qrPayload = apt.toOfflineQrPayload(bpjsNumber: widget.bpjsNumber);
    final fhirJson = const JsonEncoder.withIndent('  ').convert(
      apt.toFhirAppointmentJson(patientNik: widget.patientNik),
    );
    final isCancelled = apt.status == BookingStatus.dibatalkan;

    return Container(
      decoration: const BoxDecoration(
        color: KiaTheme.appBgLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    apt.serviceTitle,
                    style: const TextStyle(
                      fontSize: 19,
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
            OfflineQrCard(
              title: 'Offline QR Verifikasi Loket Faskes',
              codeLabel: apt.bookingCode,
              payload: qrPayload,
              syncedAtLabel: apt.lastSyncedAt,
              qrSize: 136,
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
              ),
              child: Column(
                children: [
                  _DetailRow(label: 'Fasilitas Kesehatan', value: apt.facilityName),
                  _DetailRow(
                    label: 'Tanggal & Jam',
                    value: '${apt.dateLabel} • ${apt.timeLabel}',
                  ),
                  _DetailRow(label: 'Status', value: apt.status.label),
                  _DetailRow(label: 'Kesiapan Pasien', value: apt.readiness.label),
                  _DetailRow(label: 'Idempotency Key', value: apt.idempotencyKey),
                  if (apt.childName != null)
                    _DetailRow(label: 'Profil Anak', value: apt.childName!),
                  if (apt.notes.isNotEmpty)
                    _DetailRow(label: 'Catatan Keluhan', value: apt.notes),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('toggle_fhir_preview_button'),
              onPressed: () => setState(() => _showFhirJson = !_showFhirJson),
              icon: Icon(
                _showFhirJson
                    ? Icons.expand_less_rounded
                    : Icons.data_object_rounded,
              ),
              label: Text(
                _showFhirJson
                    ? 'Sembunyikan Payload HL7 FHIR R4'
                    : 'Lihat Pemetaan HL7 FHIR R4 (SATUSEHAT)',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: KiaTheme.actionHighContrastTeal,
                side: const BorderSide(color: KiaTheme.actionHighContrastTeal),
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            if (_showFhirJson) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: KiaTheme.textHighContrast,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  fhirJson,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: Color(0xFFD8F3DC),
                    height: 1.35,
                  ),
                ),
              ),
            ],
            if (!isCancelled) ...[
              if (widget.onRescheduleAppointment != null) ...[
                const SizedBox(height: 14),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    key: const Key('reschedule_appointment_button'),
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onRescheduleAppointment!();
                    },
                    icon: const Icon(Icons.edit_calendar_rounded),
                    label: const Text(
                      'Ubah Jadwal (Reschedule)',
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
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  key: const Key('cancel_appointment_button'),
                  onPressed: () {
                    widget.onCancelAppointment();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text(
                    'Batalkan Jadwal Kunjungan',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: KiaTheme.errorHighContrast,
                    side: const BorderSide(color: KiaTheme.errorHighContrast),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: KiaTheme.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: KiaTheme.textHighContrast,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
