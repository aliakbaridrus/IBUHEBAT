import 'auth_model.dart';

// Model domain lengkap KIA Digital IBUHEBAT (M5, M6, & Arsitektur To-Be M7–M8):
// - Multi-Child Profile (Peer Review #1)
// - Layanan, Slot Kuota & Booking dengan Idempotency Key & Offline QR (M6 & M7)
// - State Matrix Proses Booking (Idle, Loading, Success, Error, Offline, Conflict)
// - Pengingat Proaktif H-1 (Exact Alarm + FCM Fallback)
// - Pustaka Artikel Edukasi Terverifikasi Offline
// - Role-Based Access Control (RBAC 3 Aktor: Pasien, Admin Loket, Tenaga Kesehatan)

enum KiaServiceCategory {
  kehamilan('Cek Kandungan Rutin'),
  imunisasiAnak('Imunisasi Anak');

  final String label;
  const KiaServiceCategory(this.label);
}

enum BookingStatus {
  terjadwalResmi('Terjadwal Resmi'),
  menungguKoneksi('Menunggu Koneksi'),
  jadwalDiubahFaskes('Jadwal Diubah Faskes'),
  selesai('Selesai'),
  dibatalkan('Dibatalkan');

  final String label;
  const BookingStatus(this.label);
}

enum BookingFlowState {
  idle,
  loading,
  success,
  error,
  offline,
  conflict,
}

enum PatientReadinessOption {
  sehatSiap('Sehat / Siap'),
  adaKeluhan('Ada Keluhan'),
  belumTahu('Belum Tahu');

  final String label;
  const PatientReadinessOption(this.label);
}

enum RbacViewerRole {
  pasien('Pasien (Ibu)'),
  adminLoket('Admin Loket'),
  tenagaKesehatan('Tenaga Kesehatan');

  final String label;
  const RbacViewerRole(this.label);
}

/// Profil anak untuk mendukung keluarga dengan >1 balita (Peer Review Sesi 7 #1).
class ChildProfile {
  final String id;
  final String name;
  final String ageLabel;
  final String phaseLabel;
  final String nextVaccine;
  final BabyGenderOption gender;

  const ChildProfile({
    required this.id,
    required this.name,
    required this.ageLabel,
    required this.phaseLabel,
    required this.nextVaccine,
    required this.gender,
  });
}

/// Slot jadwal praktik faskes beserta kapasitas kuota (RS. PUP, Puskesmas PUP, Bidan Desa).
class ClinicSlot {
  final String id;
  final String serviceTitle;
  final KiaServiceCategory category;
  final String facilityName;
  final String dateLabel;
  final String timeLabel;
  final int remainingQuota;
  final bool simulateConflictOnSubmit;

  const ClinicSlot({
    required this.id,
    required this.serviceTitle,
    required this.category,
    required this.facilityName,
    required this.dateLabel,
    required this.timeLabel,
    required this.remainingQuota,
    this.simulateConflictOnSubmit = false,
  });

  ClinicSlot copyWith({int? remainingQuota, bool? simulateConflictOnSubmit}) {
    return ClinicSlot(
      id: id,
      serviceTitle: serviceTitle,
      category: category,
      facilityName: facilityName,
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      remainingQuota: remainingQuota ?? this.remainingQuota,
      simulateConflictOnSubmit:
          simulateConflictOnSubmit ?? this.simulateConflictOnSubmit,
    );
  }
}

/// Entitas Janji Periksa / Booking Kunjungan Faskes (M6 & M7 To-Be).
class KiaAppointment {
  final String id;
  final String bookingCode;
  final String idempotencyKey;
  final String serviceTitle;
  final KiaServiceCategory category;
  final String facilityName;
  final String dateLabel;
  final String timeLabel;
  final BookingStatus status;
  final int remainingQuotaHint;
  final String lastSyncedAt;
  final PatientReadinessOption readiness;
  final String notes;
  final String? childName;

  const KiaAppointment({
    required this.id,
    required this.bookingCode,
    required this.idempotencyKey,
    required this.serviceTitle,
    required this.category,
    required this.facilityName,
    required this.dateLabel,
    required this.timeLabel,
    required this.status,
    required this.remainingQuotaHint,
    required this.lastSyncedAt,
    this.readiness = PatientReadinessOption.sehatSiap,
    this.notes = '',
    this.childName,
  });

  KiaAppointment copyWith({
    String? bookingCode,
    String? serviceTitle,
    String? facilityName,
    String? dateLabel,
    String? timeLabel,
    BookingStatus? status,
    String? lastSyncedAt,
  }) {
    return KiaAppointment(
      id: id,
      bookingCode: bookingCode ?? this.bookingCode,
      idempotencyKey: idempotencyKey,
      serviceTitle: serviceTitle ?? this.serviceTitle,
      category: category,
      facilityName: facilityName ?? this.facilityName,
      dateLabel: dateLabel ?? this.dateLabel,
      timeLabel: timeLabel ?? this.timeLabel,
      status: status ?? this.status,
      remainingQuotaHint: remainingQuotaHint,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      readiness: readiness,
      notes: notes,
      childName: childName,
    );
  }

  /// Payload ringkas Offline QR untuk dipindai petugas loket saat klinik offline total >15 menit.
  String toOfflineQrPayload({required String bpjsNumber}) {
    return '{"booking_id":"$bookingCode","idem_key":"$idempotencyKey",'
        '"bpjs":"$bpjsNumber","status":"${status.label}","synced_at":"$lastSyncedAt"}';
  }

  /// Pemetaan konseptual HL7 FHIR R4 Resource: Appointment (SATUSEHAT Kemenkes RI).
  Map<String, dynamic> toFhirAppointmentJson({required String patientNik}) {
    final fhirStatus = switch (status) {
      BookingStatus.terjadwalResmi => 'booked',
      BookingStatus.menungguKoneksi => 'proposed',
      BookingStatus.jadwalDiubahFaskes => 'pending',
      BookingStatus.selesai => 'fulfilled',
      BookingStatus.dibatalkan => 'cancelled',
    };
    return {
      'resourceType': 'Appointment',
      'id': bookingCode,
      'status': fhirStatus,
      'description': serviceTitle,
      'comment': 'Faskes: $facilityName | Jadwal: $dateLabel $timeLabel',
      'participant': [
        {
          'actor': {'reference': 'Patient/$patientNik'},
          'status': 'accepted',
        },
        {
          'actor': {'display': facilityName},
          'status': 'accepted',
        },
      ],
    };
  }
}

/// Model Pengingat Proaktif H-1 (S04) dengan dukungan status terbaca & jadwal Exact Alarm.
class KiaNotificationItem {
  final String id;
  final String title;
  final String message;
  final String scheduleLabel;
  final String deliveryChannel;
  final bool isRead;

  const KiaNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.scheduleLabel,
    required this.deliveryChannel,
    this.isRead = false,
  });

  KiaNotificationItem copyWith({bool? isRead}) {
    return KiaNotificationItem(
      id: id,
      title: title,
      message: message,
      scheduleLabel: scheduleLabel,
      deliveryChannel: deliveryChannel,
      isRead: isRead ?? this.isRead,
    );
  }
}

enum EducationIconKind {
  nutrition,
  birthBag,
  mpasi,
}

/// Model Artikel Pustaka Edukasi Kesehatan Terverifikasi (S05 — Offline Cache).
class EducationArticle {
  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final EducationIconKind iconKind;
  final String categoryTag;
  final String filterGroup;
  final String verifiedBy;
  final String readDuration;
  final List<String> bulletPoints;
  final List<String> interactiveChecklist;

  const EducationArticle({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.iconKind,
    required this.categoryTag,
    required this.filterGroup,
    required this.verifiedBy,
    required this.readDuration,
    required this.bulletPoints,
    this.interactiveChecklist = const [],
  });
}

/// Draft form kunjungan untuk fitur Auto-Save Draft lokal (M6 & M7).
class BookingFormDraft {
  final String? selectedSlotId;
  final PatientReadinessOption readiness;
  final String complaintNotes;

  const BookingFormDraft({
    this.selectedSlotId,
    this.readiness = PatientReadinessOption.sehatSiap,
    this.complaintNotes = '',
  });
}

/// Data Stiker P4K Digital (Program Perencanaan Persalinan & Pencegahan Komplikasi).
class P4kStickerData {
  final String birthHelperName;
  final String plannedFacility;
  final String bloodDonorName;
  final String bloodDonorPhone;
  final String transportProvider;
  final String emergencyFamilyContact;
  final String emergencyFamilyPhone;

  const P4kStickerData({
    required this.birthHelperName,
    required this.plannedFacility,
    required this.bloodDonorName,
    required this.bloodDonorPhone,
    required this.transportProvider,
    required this.emergencyFamilyContact,
    required this.emergencyFamilyPhone,
  });

  P4kStickerData copyWith({
    String? birthHelperName,
    String? plannedFacility,
    String? bloodDonorName,
    String? bloodDonorPhone,
    String? transportProvider,
    String? emergencyFamilyContact,
    String? emergencyFamilyPhone,
  }) {
    return P4kStickerData(
      birthHelperName: birthHelperName ?? this.birthHelperName,
      plannedFacility: plannedFacility ?? this.plannedFacility,
      bloodDonorName: bloodDonorName ?? this.bloodDonorName,
      bloodDonorPhone: bloodDonorPhone ?? this.bloodDonorPhone,
      transportProvider: transportProvider ?? this.transportProvider,
      emergencyFamilyContact:
          emergencyFamilyContact ?? this.emergencyFamilyContact,
      emergencyFamilyPhone: emergencyFamilyPhone ?? this.emergencyFamilyPhone,
    );
  }
}

/// Catatan Riwayat Pemeriksaan KIA (ANC Ibu Hamil) & KMS/Imunisasi Balita.
class KiaHealthRecord {
  final String id;
  final String dateLabel;
  final KiaServiceCategory category;
  final String title;
  final String facilityName;
  final String measurementSummary;
  final String clinicalNote;

  const KiaHealthRecord({
    required this.id,
    required this.dateLabel,
    required this.category,
    required this.title,
    required this.facilityName,
    required this.measurementSummary,
    required this.clinicalNote,
  });
}

/// Data dummy/simulasi resmi IBUHEBAT (bebas data rekam medis pasien nyata).
class KiaDummyData {
  KiaDummyData._();

  static const List<ChildProfile> initialChildren = [
    ChildProfile(
      id: 'child-1',
      name: 'Aisyah (Anak ke-2)',
      ageLabel: '9 Bulan',
      phaseLabel: 'Fase Aktif Merangkak',
      nextVaccine: 'Imunisasi Campak (MR-1)',
      gender: BabyGenderOption.lakiLaki,
    ),
    ChildProfile(
      id: 'child-2',
      name: 'Arkan (Anak ke-1)',
      ageLabel: '3 Tahun',
      phaseLabel: 'Fase Aktif Bicara & Motorik',
      nextVaccine: 'Vitamin A & Cek Tumbuh Kembang',
      gender: BabyGenderOption.perempuan,
    ),
  ];

  static const List<ClinicSlot> availableSlots = [
    ClinicSlot(
      id: 'slot-anc-0900',
      serviceTitle: 'Cek Kandungan Rutin',
      category: KiaServiceCategory.kehamilan,
      facilityName: 'RS. PUP',
      dateLabel: '15 Okt 2026',
      timeLabel: '09.00 WIB',
      remainingQuota: 2,
    ),
    ClinicSlot(
      id: 'slot-mr-0900',
      serviceTitle: 'Imunisasi Campak',
      category: KiaServiceCategory.imunisasiAnak,
      facilityName: 'Puskesmas PUP',
      dateLabel: '15 Okt 2026',
      timeLabel: '09.00 WIB',
      remainingQuota: 2,
    ),
    ClinicSlot(
      id: 'slot-mr-1030',
      serviceTitle: 'Imunisasi Campak',
      category: KiaServiceCategory.imunisasiAnak,
      facilityName: 'Puskesmas PUP',
      dateLabel: '15 Okt 2026',
      timeLabel: '10.30 WIB',
      remainingQuota: 4,
    ),
    ClinicSlot(
      id: 'slot-bidan-16okt',
      serviceTitle: 'Cek Kandungan Rutin',
      category: KiaServiceCategory.kehamilan,
      facilityName: 'Bidan Desa',
      dateLabel: '16 Okt 2026',
      timeLabel: '09.00 WIB',
      remainingQuota: 5,
    ),
  ];

  static const List<KiaAppointment> initialAppointments = [
    KiaAppointment(
      id: 'apt-1',
      bookingCode: 'KIA-20261015-089',
      idempotencyKey: 'IDEM-20261015-089A',
      serviceTitle: 'Cek Kandungan Rutin',
      category: KiaServiceCategory.kehamilan,
      facilityName: 'RS. PUP',
      dateLabel: '15 Okt 2026',
      timeLabel: '09.00 WIB',
      status: BookingStatus.terjadwalResmi,
      remainingQuotaHint: 2,
      lastSyncedAt: '08.45 WIB',
      readiness: PatientReadinessOption.sehatSiap,
    ),
    KiaAppointment(
      id: 'apt-2',
      bookingCode: 'KIA-20261015-092',
      idempotencyKey: 'IDEM-20261015-092B',
      serviceTitle: 'Imunisasi Campak',
      category: KiaServiceCategory.imunisasiAnak,
      facilityName: 'Puskesmas PUP',
      dateLabel: '15 Okt 2026',
      timeLabel: '09.00 WIB',
      status: BookingStatus.terjadwalResmi,
      remainingQuotaHint: 2,
      lastSyncedAt: '08.45 WIB',
      readiness: PatientReadinessOption.sehatSiap,
      childName: 'Aisyah (Anak ke-2)',
    ),
  ];

  static const List<KiaNotificationItem> initialNotifications = [
    KiaNotificationItem(
      id: 'notif-h1-01',
      title: 'Jadwal Periksa Besok!',
      message:
          'Bunda, jangan lupa jadwal cek kandungan rutin di Bidan Desa besok jam 09.00 ya.',
      scheduleLabel: 'H-1 • 09.00 WIB',
      deliveryChannel: 'SCHEDULE_EXACT_ALARM + FCM Fallback',
      isRead: false,
    ),
  ];

  static const List<EducationArticle> verifiedArticles = [
    EducationArticle(
      id: 'edu-1',
      title: 'Nutrisi Trimester 3',
      subtitle: 'Persiapan menjelang HPL.',
      emoji: '🥗',
      iconKind: EducationIconKind.nutrition,
      categoryTag: 'Kehamilan • Trimester 3',
      filterGroup: 'Kehamilan',
      verifiedBy: 'Terverifikasi Bidan & Kemenkes RI',
      readDuration: '3 menit baca • Tersimpan Offline',
      bulletPoints: [
        'Penuhi kebutuhan zat besi & asam folat (sayuran hijau, hati ayam, kacang-kacangan) untuk mencegah anemia menjelang persalinan.',
        'Konsumsi protein berkualitas tinggi (ikan, telur, tempe, tahu) guna mendukung pertumbuhan berat janin optimal pada usia 32 minggu.',
        'Minum air putih minimal 8–10 gelas sehari dan kurangi makanan tinggi garam untuk mencegah pembengkakan kaki.',
        'Lanjutkan tablet tambah darah (TTD) sesuai anjuran bidan atau dokter Obgyn.',
      ],
    ),
    EducationArticle(
      id: 'edu-3',
      title: 'Checklist Tas Bersalin',
      subtitle: 'Barang penting yang wajib dibawa saat HPL makin dekat.',
      emoji: '🧳',
      iconKind: EducationIconKind.birthBag,
      categoryTag: 'Persiapan P4K & HPL',
      filterGroup: 'Persiapan P4K',
      verifiedBy: 'Terverifikasi Bidan Desa & RS. PUP',
      readDuration: '3 menit baca • Tersimpan Offline',
      bulletPoints: [
        'Dokumen wajib: KTP/NIK, Kartu BPJS (atau tunjukkan Mode Pin View IBUHEBAT), dan riwayat pemeriksaan KIA.',
        'Perlengkapan Ibu: 3 pasang baju berkancing depan (ramah menyusui), kain jarik/sarung, pembalut nifas, & perlengkapan mandi.',
        'Perlengkapan Bayi: 4 setel baju bayi baru lahir, popok, bedong lembut, topi, sarung tangan, & selimut hangat.',
        'Siapkan kontak darurat P4K, kendaraan siaga, dan calon pendonor sesuai golongan darah Ibu (A+).',
      ],
      interactiveChecklist: [
        'KTP / NIK & Kartu BPJS (atau Mode Pin View)',
        'Buku KIA Digital / Kode Booking Aktif',
        '3 pasang baju berkancing depan & kain jarik',
        'Pembalut nifas & perlengkapan mandi Ibu',
        '4 setel baju bayi baru lahir, popok & bedong',
        'Kontak darurat P4K & kendaraan siaga',
      ],
    ),
    EducationArticle(
      id: 'edu-2',
      title: 'Resep MPASI Pertama si Kecil',
      subtitle:
          'Menu anti-GTM (Gerakan Tutup Mulut) yang gampang dibikin.',
      emoji: '🥣',
      iconKind: EducationIconKind.mpasi,
      categoryTag: 'Tumbuh Kembang • 6–12 Bulan',
      filterGroup: 'MPASI & Anak',
      verifiedBy: 'Terverifikasi IDAI & Buku KIA Digital',
      readDuration: '4 menit baca • Tersimpan Offline',
      bulletPoints: [
        'Terapkan aturan feeding rules: jadwal makan teratur 3x makanan utama + 2x camilan tanpa distraksi gawai.',
        'Variasikan tekstur bertahap untuk usia 9 bulan (bubur cincang halus / finger food lembut) sesuai fase aktif merangkak.',
        'Tambahkan lemak tambahan (minyak zaitun, mentega tawar, atau santan segar) dan protein hewani di setiap porsi.',
        'Contoh menu anti-GTM cepat: Tim Nasi Hati Ayam + Brokoli Cincang + Kaldu Ceker Homemade.',
      ],
    ),
  ];

  static const P4kStickerData initialP4kSticker = P4kStickerData(
    birthHelperName: 'Bidan Siti Rahmawati, S.Tr.Keb',
    plannedFacility: 'RS. PUP / Puskesmas PUP',
    bloodDonorName: 'Bapak Reza Pratama (Suami • A+)',
    bloodDonorPhone: '0812-8899-4411',
    transportProvider: 'Ambulan Siaga Desa PUP (Pak Hendra)',
    emergencyFamilyContact: 'Ibu Ningsih (Orang Tua)',
    emergencyFamilyPhone: '0813-7766-2200',
  );

  static const List<KiaHealthRecord> initialHealthRecords = [
    KiaHealthRecord(
      id: 'rec-anc-1',
      dateLabel: '01 Okt 2026',
      category: KiaServiceCategory.kehamilan,
      title: 'Pemeriksaan ANC Trimester 3 (K5)',
      facilityName: 'RS. PUP',
      measurementSummary: 'TD 118/76 mmHg • BB 62 kg • DJJ 144 bpm',
      clinicalNote: 'Posisi janin baik, lanjutkan TTD 1x/hari & kontrol 2 minggu lagi.',
    ),
    KiaHealthRecord(
      id: 'rec-kms-1',
      dateLabel: '18 Sep 2026',
      category: KiaServiceCategory.imunisasiAnak,
      title: 'Posyandu & KMS Balita (Aisyah)',
      facilityName: 'Puskesmas PUP',
      measurementSummary: 'BB 8,4 kg • PB 71 cm • Status Gizi Baik (Hijau)',
      clinicalNote: 'Motorik merangkak aktif, dijadwalkan Imunisasi Campak (MR-1) bulan depan.',
    ),
    KiaHealthRecord(
      id: 'rec-anc-2',
      dateLabel: '10 Sep 2026',
      category: KiaServiceCategory.kehamilan,
      title: 'Pemeriksaan ANC & USG Rutin (K4)',
      facilityName: 'Bidan Desa',
      measurementSummary: 'TD 115/75 mmHg • BB 60,8 kg • TFU 28 cm',
      clinicalNote: 'Cairan ketuban cukup, edukasi tanda bahaya kehamilan & persiapan P4K.',
    ),
  ];
}
