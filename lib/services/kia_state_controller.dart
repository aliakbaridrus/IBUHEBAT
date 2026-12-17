import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/auth_model.dart';
import '../models/kia_models.dart';

/// Hasil pengiriman booking dari [KiaStateController] sesuai State Matrix M5–M7.
class BookingSubmitOutcome {
  final BookingFlowState state;
  final String message;
  final KiaAppointment? appointment;
  final List<ClinicSlot> alternativeSlots;

  const BookingSubmitOutcome({
    required this.state,
    required this.message,
    this.appointment,
    this.alternativeSlots = const [],
  });
}

/// Centralized State Management & Resilience Controller untuk IBUHEBAT (Arsitektur To-Be M7).
/// Menggunakan ChangeNotifier bawaan Flutter (pure Dart) untuk mengelola:
/// - Profil aktif & Multi-Child Sub-Selector
/// - Simulasi Mode Offline & Cache Lokal + Timestamp Sinkronisasi
/// - Soft-Hold Kuota 3 Menit & Auto-Save Draft Form
/// - Proteksi Idempotency Key (anti double-booking saat timeout)
/// - Penanganan Conflict (slot penuh + rekomendasi 1-ketukan)
/// - Notifikasi Proaktif H-1 & Kontrol Akses RBAC / App Lock
class KiaStateController extends ChangeNotifier {
  KiaUserProfile _userProfile;

  KiaStateController({
    required KiaUserProfile user,
    bool initialOfflineMode = false,
  }) : _userProfile = user,
       _isOfflineMode = initialOfflineMode {
    _appointments = List<KiaAppointment>.from(KiaDummyData.initialAppointments);
    _slots = List<ClinicSlot>.from(KiaDummyData.availableSlots);
    _notifications = List<KiaNotificationItem>.from(
      KiaDummyData.initialNotifications,
    );
    _children = List<ChildProfile>.from(KiaDummyData.initialChildren);
    _articles = List<EducationArticle>.from(KiaDummyData.verifiedArticles);
    _p4kSticker = KiaDummyData.initialP4kSticker;
    _healthRecords = List<KiaHealthRecord>.from(
      KiaDummyData.initialHealthRecords,
    );
  }

  late List<KiaAppointment> _appointments;
  late List<ClinicSlot> _slots;
  late List<KiaNotificationItem> _notifications;
  late List<ChildProfile> _children;
  late List<EducationArticle> _articles;
  late P4kStickerData _p4kSticker;
  late List<KiaHealthRecord> _healthRecords;

  final Set<String> _processedIdempotencyKeys = {};
  final Set<String> _bookmarkedArticleIds = {'edu-1'};
  final Set<String> _checkedBirthBagItems = {
    'KTP / NIK & Kartu BPJS (atau Mode Pin View)',
    'Buku KIA Digital / Kode Booking Aktif',
  };

  bool _isOfflineMode;
  bool _isAppLockEnabled = true;
  bool _isPinLocked = false;
  String _appLockPin = '123456';
  bool _simulateConflictNextSubmit = false;
  bool _isSubmittingBooking = false;
  int _selectedChildIndex = 0;
  int _bookingCounter = 95;
  int _childCounter = 3;
  int _recordCounter = 4;
  String _lastSyncedAt = '08.45 WIB';
  RbacViewerRole _rbacRole = RbacViewerRole.pasien;
  BookingFormDraft _bookingDraft = const BookingFormDraft();
  BabyGenderOption? _childThemeOverride;

  // Soft-Hold Kuota 3 Menit (180 detik) sesuai ADR-02 M7
  Timer? _softHoldTimer;
  int _softHoldRemainingSeconds = 0;
  String? _softHeldSlotId;

  KiaUserProfile get user => _userProfile;
  List<KiaAppointment> get appointments => List.unmodifiable(_appointments);
  List<ClinicSlot> get slots => List.unmodifiable(_slots);
  List<KiaNotificationItem> get notifications =>
      List.unmodifiable(_notifications);
  List<ChildProfile> get children => List.unmodifiable(_children);
  List<EducationArticle> get articles => List.unmodifiable(_articles);
  P4kStickerData get p4kSticker => _p4kSticker;
  List<KiaHealthRecord> get healthRecords => List.unmodifiable(_healthRecords);

  bool get isOfflineMode => _isOfflineMode;
  bool get isAppLockEnabled => _isAppLockEnabled;
  bool get isPinLocked => _isPinLocked;
  String get appLockPin => _appLockPin;
  bool get simulateConflictNextSubmit => _simulateConflictNextSubmit;
  bool get isSubmittingBooking => _isSubmittingBooking;
  int get selectedChildIndex => _selectedChildIndex;
  ChildProfile get selectedChild => _children[_selectedChildIndex];
  String get lastSyncedAt => _lastSyncedAt;
  RbacViewerRole get rbacRole => _rbacRole;
  BookingFormDraft get bookingDraft => _bookingDraft;
  BabyGenderOption get activeChildThemeGender =>
      _childThemeOverride ?? selectedChild.gender;
  Set<String> get bookmarkedArticleIds => Set.unmodifiable(_bookmarkedArticleIds);
  Set<String> get checkedBirthBagItems => Set.unmodifiable(_checkedBirthBagItems);

  bool isArticleBookmarked(String articleId) =>
      _bookmarkedArticleIds.contains(articleId);

  bool isBirthBagItemChecked(String item) =>
      _checkedBirthBagItems.contains(item);

  int get birthBagCheckedCount => _checkedBirthBagItems.length;

  int get softHoldRemainingSeconds => _softHoldRemainingSeconds;
  String? get softHeldSlotId => _softHeldSlotId;
  bool get hasActiveSoftHold => _softHoldRemainingSeconds > 0;

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  int get pendingSyncCount => _appointments
      .where((a) => a.status == BookingStatus.menungguKoneksi)
      .length;

  String get formattedSoftHoldCountdown {
    final minutes = (_softHoldRemainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_softHoldRemainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void setOfflineMode(bool offline) {
    if (_isOfflineMode == offline) return;
    _isOfflineMode = offline;
    if (!offline) {
      _lastSyncedAt = _currentTimeLabel();
    }
    notifyListeners();
  }

  void toggleAppLock(bool enabled) {
    _isAppLockEnabled = enabled;
    if (!enabled) {
      _isPinLocked = false;
    }
    notifyListeners();
  }

  void lockWithPin() {
    if (!_isAppLockEnabled) {
      _isAppLockEnabled = true;
    }
    _isPinLocked = true;
    notifyListeners();
  }

  bool verifyPin(String inputPin) {
    if (inputPin == _appLockPin) {
      _isPinLocked = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  bool updateAppLockPin(String newPin) {
    if (newPin.length != 6 || int.tryParse(newPin) == null) return false;
    _appLockPin = newPin;
    notifyListeners();
    return true;
  }

  void updateUserProfile({
    required String fullName,
    required String bloodType,
    required String bpjsNumber,
    required String pregnancyWeeks,
    required String hplDate,
  }) {
    _userProfile = _userProfile.copyWith(
      fullName: fullName.trim(),
      bloodType: bloodType.trim(),
      bpjsNumber: bpjsNumber.trim(),
      pregnancyWeeks: pregnancyWeeks.trim(),
      hplDate: hplDate.trim(),
    );
    notifyListeners();
  }

  void updateP4kSticker(P4kStickerData updated) {
    _p4kSticker = updated;
    notifyListeners();
  }

  void addChildProfile({
    required String name,
    required String ageLabel,
    required String phaseLabel,
    required String nextVaccine,
    required BabyGenderOption gender,
  }) {
    final newChild = ChildProfile(
      id: 'child-$_childCounter',
      name: name.trim(),
      ageLabel: ageLabel.trim(),
      phaseLabel: phaseLabel.trim(),
      nextVaccine: nextVaccine.trim(),
      gender: gender,
    );
    _childCounter++;
    _children.add(newChild);
    _selectedChildIndex = _children.length - 1;
    _childThemeOverride = null;
    notifyListeners();
  }

  void addHealthRecord({
    required String dateLabel,
    required KiaServiceCategory category,
    required String title,
    required String facilityName,
    required String measurementSummary,
    required String clinicalNote,
  }) {
    final record = KiaHealthRecord(
      id: 'rec-$_recordCounter',
      dateLabel: dateLabel.trim(),
      category: category,
      title: title.trim(),
      facilityName: facilityName.trim(),
      measurementSummary: measurementSummary.trim(),
      clinicalNote: clinicalNote.trim(),
    );
    _recordCounter++;
    _healthRecords.insert(0, record);
    notifyListeners();
  }

  KiaAppointment? rescheduleAppointment({
    required String appointmentId,
    required ClinicSlot newSlot,
  }) {
    final nowLabel = _currentTimeLabel();
    KiaAppointment? updatedItem;

    _appointments = _appointments.map((apt) {
      if (apt.id == appointmentId) {
        updatedItem = apt.copyWith(
          serviceTitle: newSlot.serviceTitle,
          facilityName: newSlot.facilityName,
          dateLabel: newSlot.dateLabel,
          timeLabel: newSlot.timeLabel,
          status: _isOfflineMode
              ? BookingStatus.menungguKoneksi
              : BookingStatus.terjadwalResmi,
          lastSyncedAt: _isOfflineMode ? '$_lastSyncedAt (Cache)' : nowLabel,
        );
        return updatedItem!;
      }
      return apt;
    }).toList();

    if (updatedItem != null) {
      _notifications.insert(
        0,
        KiaNotificationItem(
          id: 'notif-reschedule-${DateTime.now().millisecondsSinceEpoch}',
          title: 'Jadwal Diubah (${updatedItem!.bookingCode})',
          message:
              'Kunjungan ${newSlot.serviceTitle} dipindahkan ke ${newSlot.facilityName} pada ${newSlot.dateLabel} • ${newSlot.timeLabel}.',
          scheduleLabel: 'H-1 • 09.00 WIB',
          deliveryChannel: 'SCHEDULE_EXACT_ALARM + FCM Fallback',
          isRead: false,
        ),
      );
      if (!_isOfflineMode) {
        _lastSyncedAt = nowLabel;
        _decrementSlotQuota(newSlot.id);
      }
      notifyListeners();
    }

    return updatedItem;
  }

  void setRbacRole(RbacViewerRole role) {
    _rbacRole = role;
    notifyListeners();
  }

  void selectChild(int index) {
    if (index < 0 || index >= _children.length) return;
    _selectedChildIndex = index;
    _childThemeOverride = null;
    notifyListeners();
  }

  void setChildThemeGender(BabyGenderOption gender) {
    _childThemeOverride = gender;
    notifyListeners();
  }

  void toggleArticleBookmark(String articleId) {
    if (_bookmarkedArticleIds.contains(articleId)) {
      _bookmarkedArticleIds.remove(articleId);
    } else {
      _bookmarkedArticleIds.add(articleId);
    }
    notifyListeners();
  }

  void toggleBirthBagItem(String item) {
    if (_checkedBirthBagItems.contains(item)) {
      _checkedBirthBagItems.remove(item);
    } else {
      _checkedBirthBagItems.add(item);
    }
    notifyListeners();
  }

  void setSimulateConflictNextSubmit(bool value) {
    _simulateConflictNextSubmit = value;
    notifyListeners();
  }

  void saveBookingDraft(BookingFormDraft draft) {
    _bookingDraft = draft;
    notifyListeners();
  }

  /// Memulai penahanan kuota sementara (Soft-Hold 3 menit) saat pasien memilih slot S03.
  void startSoftHold(String slotId) {
    _softHoldTimer?.cancel();
    _softHeldSlotId = slotId;
    _softHoldRemainingSeconds = 180;
    notifyListeners();

    _softHoldTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_softHoldRemainingSeconds <= 1) {
        timer.cancel();
        _softHoldRemainingSeconds = 0;
        _softHeldSlotId = null;
      } else {
        _softHoldRemainingSeconds--;
      }
      notifyListeners();
    });
  }

  void releaseSoftHold() {
    _softHoldTimer?.cancel();
    _softHoldRemainingSeconds = 0;
    _softHeldSlotId = null;
    notifyListeners();
  }

  /// Menghasilkan UUID/Idempotency Key unik per permintaan booking (ADR-02).
  String createIdempotencyKey() {
    final ts = DateTime.now().millisecondsSinceEpoch.toString();
    return 'IDEM-${ts.substring(ts.length - 6)}-${_bookingCounter + 1}';
  }

  /// Mengirim pendaftaran kunjungan dengan proteksi Idempotency Key,
  /// simulasi Conflict (slot penuh), dan penanganan Timeout/Offline Mode.
  Future<BookingSubmitOutcome> submitBooking({
    required ClinicSlot slot,
    required String idempotencyKey,
    required PatientReadinessOption readiness,
    required String notes,
  }) async {
    if (_isSubmittingBooking) {
      return const BookingSubmitOutcome(
        state: BookingFlowState.loading,
        message: 'Permintaan sedang diproses. Mohon tunggu sebentar.',
      );
    }

    // Deduplikasi Idempotency Key untuk mencegah double booking
    if (_processedIdempotencyKeys.contains(idempotencyKey)) {
      final existing = _appointments.firstWhere(
        (a) => a.idempotencyKey == idempotencyKey,
        orElse: () => _appointments.first,
      );
      return BookingSubmitOutcome(
        state: BookingFlowState.success,
        message:
            'Transaksi sudah tercatat aman dengan Kode Booking ${existing.bookingCode} (terlindungi Idempotency Key).',
        appointment: existing,
      );
    }

    _isSubmittingBooking = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 550));

    // Cabang Pengecualian A (Conflict — Kuota Slot Penuh)
    if (_simulateConflictNextSubmit || slot.simulateConflictOnSubmit) {
      _isSubmittingBooking = false;
      _simulateConflictNextSubmit = false;
      final alternatives = _slots
          .where((s) => s.id != slot.id && s.remainingQuota > 0)
          .take(2)
          .toList();
      notifyListeners();
      return BookingSubmitOutcome(
        state: BookingFlowState.conflict,
        message:
            'Maaf Bunda, slot jam ${slot.timeLabel} di ${slot.facilityName} baru saja penuh. Data isian Bunda tetap aman tersimpan.',
        alternativeSlots: alternatives,
      );
    }

    _bookingCounter++;
    final nowLabel = _currentTimeLabel();
    final seq = _bookingCounter.toString().padLeft(3, '0');
    final isOffline = _isOfflineMode;

    final newAppointment = KiaAppointment(
      id: 'apt-$_bookingCounter',
      bookingCode: isOffline ? 'PENDING-$seq' : 'KIA-20261015-$seq',
      idempotencyKey: idempotencyKey,
      serviceTitle: slot.serviceTitle,
      category: slot.category,
      facilityName: slot.facilityName,
      dateLabel: slot.dateLabel,
      timeLabel: slot.timeLabel,
      status: isOffline
          ? BookingStatus.menungguKoneksi
          : BookingStatus.terjadwalResmi,
      remainingQuotaHint: slot.remainingQuota > 1 ? slot.remainingQuota - 1 : 1,
      lastSyncedAt: isOffline ? '$_lastSyncedAt (Cache)' : nowLabel,
      readiness: readiness,
      notes: notes.trim(),
      childName: slot.category == KiaServiceCategory.imunisasiAnak
          ? selectedChild.name
          : null,
    );

    _appointments.insert(0, newAppointment);
    _processedIdempotencyKeys.add(idempotencyKey);

    if (!isOffline) {
      _lastSyncedAt = nowLabel;
      _decrementSlotQuota(slot.id);
      _notifications.insert(
        0,
        KiaNotificationItem(
          id: 'notif-$_bookingCounter',
          title: 'Pengingat H-1 Aktif (${newAppointment.bookingCode})',
          message:
              'Jadwal ${slot.serviceTitle} di ${slot.facilityName} (${slot.dateLabel} • ${slot.timeLabel}) telah dijadwalkan di alarm H-1 pukul 09.00.',
          scheduleLabel: 'H-1 • 09.00 WIB',
          deliveryChannel: 'SCHEDULE_EXACT_ALARM + FCM Fallback',
          isRead: false,
        ),
      );
    }

    _bookingDraft = const BookingFormDraft();
    releaseSoftHold();
    _isSubmittingBooking = false;
    notifyListeners();

    if (isOffline) {
      return BookingSubmitOutcome(
        state: BookingFlowState.offline,
        message:
            'Koneksi melambat / Mode Offline aktif. Draft disimpan aman dengan Idempotency Key ($idempotencyKey). Jangan kirim ulang sebelum tekan "Cek Status Server".',
        appointment: newAppointment,
      );
    }

    return BookingSubmitOutcome(
      state: BookingFlowState.success,
      message:
          'Pendaftaran berhasil! Kode Booking ${newAppointment.bookingCode} telah disimpan ke cache lokal & pengingat H-1 diaktifkan.',
      appointment: newAppointment,
    );
  }

  /// Sinkronisasi aman "Cek Status Server (Idempotent Sync)" sesuai TC03 & M6/M7.
  Future<String> checkServerStatus() async {
    if (_isOfflineMode) {
      return 'Perangkat masih dalam Mode Offline. Tunjukkan Offline QR Code (Mode Pin View) kepada petugas loket atau aktifkan koneksi terlebih dahulu.';
    }

    await Future<void>.delayed(const Duration(milliseconds: 450));
    final nowLabel = _currentTimeLabel();
    int syncedCount = 0;

    _appointments = _appointments.map((apt) {
      if (apt.status == BookingStatus.menungguKoneksi) {
        syncedCount++;
        final suffix = apt.bookingCode.replaceAll('PENDING-', '');
        return apt.copyWith(
          bookingCode: 'KIA-20261015-$suffix',
          status: BookingStatus.terjadwalResmi,
          lastSyncedAt: nowLabel,
        );
      }
      return apt.copyWith(lastSyncedAt: nowLabel);
    }).toList();

    _lastSyncedAt = nowLabel;
    notifyListeners();

    if (syncedCount > 0) {
      return '$syncedCount jadwal tertunda berhasil dikonfirmasi resmi tanpa duplikasi (Terakhir disinkronkan: $nowLabel).';
    }
    return 'Seluruh jadwal sudah sinkron dengan server faskes (Terakhir disinkronkan: $nowLabel).';
  }

  void cancelAppointment(String appointmentId) {
    _appointments = _appointments.map((apt) {
      if (apt.id == appointmentId) {
        return apt.copyWith(status: BookingStatus.dibatalkan);
      }
      return apt;
    }).toList();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications = _notifications
        .map((item) => item.copyWith(isRead: true))
        .toList();
    notifyListeners();
  }

  void _decrementSlotQuota(String slotId) {
    _slots = _slots.map((s) {
      if (s.id == slotId && s.remainingQuota > 1) {
        return s.copyWith(remainingQuota: s.remainingQuota - 1);
      }
      return s;
    }).toList();
  }

  String _currentTimeLabel() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '$hh.$mm WIB';
  }

  @override
  void dispose() {
    _softHoldTimer?.cancel();
    super.dispose();
  }
}
