import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibuhebat/main.dart';
import 'package:ibuhebat/models/auth_model.dart';
import 'package:ibuhebat/models/kia_models.dart';
import 'package:ibuhebat/services/kia_state_controller.dart';

Future<void> _loginAsDummyZahra(WidgetTester tester) async {
  await tester.pumpWidget(const IbuHebatApp());
  await tester.ensureVisible(find.text('Isi Akun Ibu Zahra (TC-01)'));
  await tester.tap(find.text('Isi Akun Ibu Zahra (TC-01)'));
  await tester.pump();

  await tester.ensureVisible(find.text('Masuk Aplikasi'));
  await tester.tap(find.text('Masuk Aplikasi'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'REG-01: Layar Login S01 validasi NIK < 16 digit & mempertahankan input',
    (WidgetTester tester) async {
      await tester.pumpWidget(const IbuHebatApp());

      expect(find.text('KIA DIGITAL'), findsOneWidget);
      expect(find.text('Ibu Hebat, anak sehat'), findsOneWidget);

      await tester.ensureVisible(find.text('Uji Error NIK < 16 Digit'));
      await tester.tap(find.text('Uji Error NIK < 16 Digit'));
      await tester.pump();

      expect(
        find.text('NIK harus terdiri dari 16 digit angka.'),
        findsOneWidget,
      );
      expect(
        find.text('Kata sandi minimal terdiri dari 6 karakter.'),
        findsOneWidget,
      );
      expect(find.text('3275015408'), findsOneWidget);
    },
  );

  testWidgets(
    'REG-02: Navigasi S01 <-> S01b (Buat Akun) & pilihan chip Belum Tahu',
    (WidgetTester tester) async {
      await tester.pumpWidget(const IbuHebatApp());

      final daftarFinder = find.textContaining(
        'Daftar di sini',
        findRichText: true,
      );
      await tester.ensureVisible(daftarFinder);
      await tester.tap(daftarFinder);
      await tester.pumpAndSettle();

      expect(find.text('BUAT AKUN'), findsOneWidget);
      expect(find.text('Laki - Laki'), findsOneWidget);
      expect(find.text('Perempuan'), findsOneWidget);
      expect(find.text('Belum Tahu'), findsOneWidget);

      final masukFinder = find.textContaining(
        'Masuk di sini',
        findRichText: true,
      );
      await tester.ensureVisible(masukFinder);
      await tester.tap(masukFinder);
      await tester.pumpAndSettle();

      expect(find.text('KIA DIGITAL'), findsOneWidget);
    },
  );

  testWidgets(
    'REG-03: Login Ibu Zahra -> Beranda Dual-Mode S02 -> Notifikasi H-1 S04',
    (WidgetTester tester) async {
      await _loginAsDummyZahra(tester);

      expect(find.text('Halo, Ibu Zahra!'), findsOneWidget);
      expect(find.text('32 Minggu'), findsOneWidget);

      await tester.tap(find.byKey(const Key('toggle_anak')));
      await tester.pumpAndSettle();
      expect(find.text('9 Bulan'), findsOneWidget);

      expect(find.byKey(const Key('notification_badge_counter')), findsOneWidget);
      await tester.tap(find.byKey(const Key('header_notification_button')));
      await tester.pumpAndSettle();
      expect(find.text('Jadwal Periksa Besok!'), findsOneWidget);

      await tester.tap(find.byKey(const Key('mark_notifications_read_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notification_badge_counter')), findsNothing);
    },
  );

  testWidgets(
    'REG-04: Layar S03 Jadwal Mendatang -> Detail Offline QR & HL7 FHIR R4 -> Cek Server',
    (WidgetTester tester) async {
      await _loginAsDummyZahra(tester);

      await tester.tap(find.byKey(const Key('nav_tab_jadwal')));
      await tester.pumpAndSettle();

      expect(find.text('Jadwal Mendatang'), findsOneWidget);
      expect(find.text('Cek Kandungan Rutin'), findsWidgets);
      expect(find.text('Imunisasi Campak'), findsOneWidget);

      await tester.tap(find.byKey(const Key('schedule_card_apt-1')));
      await tester.pumpAndSettle();
      expect(find.text('Offline QR Verifikasi Loket Faskes'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('toggle_fhir_preview_button')),
      );
      await tester.tap(find.byKey(const Key('toggle_fhir_preview_button')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('"resourceType": "Appointment"'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byIcon(Icons.close_rounded));
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('check_server_status_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Seluruh jadwal sudah sinkron'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'REG-05: Layar S05 Edukasi & Tips -> Filter -> Detail Checklist Tas Bersalin P4K',
    (WidgetTester tester) async {
      await _loginAsDummyZahra(tester);

      await tester.tap(find.byKey(const Key('nav_tab_edukasi')));
      await tester.pumpAndSettle();

      expect(find.text('Edukasi dan Tips'), findsOneWidget);
      expect(find.text('Nutrisi Trimester 3'), findsOneWidget);
      expect(find.text('Checklist Tas Bersalin'), findsOneWidget);
      expect(find.text('Resep MPASI Pertama si Kecil'), findsOneWidget);

      await tester.tap(find.byKey(const Key('edu_card_edu-3')));
      await tester.pumpAndSettle();
      expect(find.text('Checklist Persiapan P4K'), findsOneWidget);
      expect(find.text('2/6 Siap'), findsOneWidget);
    },
  );

  testWidgets(
    'REG-06: Layar S06 Profil -> Mode Pin View BPJS -> RBAC 3 Peran -> Logout',
    (WidgetTester tester) async {
      await _loginAsDummyZahra(tester);

      await tester.tap(find.byKey(const Key('nav_tab_profil')));
      await tester.pumpAndSettle();

      expect(find.text('ZAHRA AULIA PUTRI'), findsOneWidget);
      expect(find.text('Golongan Darah'), findsOneWidget);
      expect(find.text('A+'), findsOneWidget);
      expect(find.text('09874434167'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('open_pin_view_button')),
      );
      await tester.tap(find.byKey(const Key('open_pin_view_button')));
      await tester.pumpAndSettle();
      expect(find.text('Mode Pin View Loket'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('close_pin_view_button')),
      );
      await tester.tap(find.byKey(const Key('close_pin_view_button')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('rbac_chip_adminLoket')),
      );
      await tester.tap(find.byKey(const Key('rbac_chip_adminLoket')));
      await tester.pumpAndSettle();
      expect(find.text('3275015408990001'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('profile_logout_button')),
      );
      await tester.tap(find.byKey(const Key('profile_logout_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm_logout_dialog_button')));
      await tester.pumpAndSettle();
      expect(find.text('KIA DIGITAL'), findsOneWidget);
    },
  );

  testWidgets(
    'REG-07: SplashScreen tampil dan bertransisi halus ke layar Login S01',
    (WidgetTester tester) async {
      await tester.pumpWidget(const IbuHebatApp(enableSplash: true));

      expect(find.text('IBUHEBAT'), findsOneWidget);
      expect(
        find.text('KIA DIGITAL • P4K & Buku Kesehatan Ibu-Anak'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('splash_continue_button')));
      await tester.pumpAndSettle();

      expect(find.text('KIA DIGITAL'), findsOneWidget);
    },
  );

  testWidgets(
    'REG-08: S03 Form Booking + Conflict 1-Ketukan + Ubah Jadwal (Reschedule)',
    (WidgetTester tester) async {
      await _loginAsDummyZahra(tester);

      await tester.tap(find.byKey(const Key('nav_tab_jadwal')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('open_booking_form_button')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('simulate_conflict_switch')),
      );
      await tester.tap(find.byKey(const Key('simulate_conflict_switch')));
      await tester.pump();

      await tester.ensureVisible(
        find.byKey(const Key('submit_booking_button')),
      );
      await tester.tap(find.byKey(const Key('submit_booking_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 650));
      await tester.pumpAndSettle();

      expect(find.textContaining('baru saja penuh'), findsOneWidget);

      final altButton = find.textContaining('Pindah 1-Ketukan:').first;
      await tester.ensureVisible(altButton);
      await tester.tap(altButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 650));
      await tester.pumpAndSettle();

      expect(find.textContaining('Pendaftaran berhasil!'), findsOneWidget);

      // Uji Reschedule jadwal pertama (scroll dulu agar tidak tertutup bottom nav / SnackBar)
      await tester.ensureVisible(
        find.byKey(const Key('schedule_card_apt-1')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('schedule_card_apt-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('reschedule_appointment_button')),
      );
      await tester.tap(find.byKey(const Key('reschedule_appointment_button')));
      await tester.pumpAndSettle();

      expect(find.text('Ubah Jadwal Kunjungan'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const Key('confirm_reschedule_button')),
      );
      await tester.tap(find.byKey(const Key('confirm_reschedule_button')));
      await tester.pumpAndSettle();

      expect(find.textContaining('dipindahkan ke'), findsOneWidget);
    },
  );

  testWidgets(
    'REG-09: Beranda S02 Panggil Ambulan P4K, Tambah Anak Baru, & Riwayat KIA/KMS',
    (WidgetTester tester) async {
      await _loginAsDummyZahra(tester);

      // Uji konfirmasi darurat Ambulan 1-Tap
      await tester.ensureVisible(
        find.byKey(const Key('emergency_quick_confirm_button')),
      );
      await tester.tap(find.byKey(const Key('emergency_quick_confirm_button')));
      await tester.pumpAndSettle();
      expect(find.text('Konfirmasi Panggilan Darurat'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      // Uji Riwayat KIA & tambah catatan pemeriksaan
      await tester.ensureVisible(
        find.byKey(const Key('shortcut_riwayat_kia')),
      );
      await tester.tap(find.byKey(const Key('shortcut_riwayat_kia')));
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Pemeriksaan KIA & KMS'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('toggle_add_health_record_button')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('health_record_title_field')),
        'Kontrol ANC K6',
      );
      await tester.enterText(
        find.byKey(const Key('health_record_measure_field')),
        'TD 116/74 mmHg • BB 62.5 kg',
      );
      await tester.ensureVisible(
        find.byKey(const Key('save_health_record_button')),
      );
      await tester.tap(find.byKey(const Key('save_health_record_button')));
      await tester.pumpAndSettle();
      expect(find.text('Kontrol ANC K6'), findsOneWidget);

      await tester.ensureVisible(find.byIcon(Icons.close_rounded));
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Uji Tambah Profil Anak di Tab Anak
      await tester.ensureVisible(find.byKey(const Key('toggle_anak')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('toggle_anak')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('add_child_chip_button')),
      );
      await tester.tap(find.byKey(const Key('add_child_chip_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('add_child_name_field')),
        'Nadira',
      );
      await tester.ensureVisible(
        find.byKey(const Key('save_new_child_button')),
      );
      await tester.tap(find.byKey(const Key('save_new_child_button')));
      await tester.pumpAndSettle();
      expect(find.text('Nadira (6 Bulan)'), findsOneWidget);
    },
  );

  testWidgets(
    'REG-10: Profil S06 Edit Profil, Stiker P4K Digital, & Kunci PIN 6-Digit',
    (WidgetTester tester) async {
      await _loginAsDummyZahra(tester);

      await tester.tap(find.byKey(const Key('nav_tab_profil')));
      await tester.pumpAndSettle();

      // Edit Profil Ibu
      await tester.ensureVisible(
        find.byKey(const Key('open_edit_profile_button')),
      );
      await tester.tap(find.byKey(const Key('open_edit_profile_button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('edit_profile_name_field')),
        'Zahra Putri',
      );
      await tester.ensureVisible(
        find.byKey(const Key('save_edit_profile_button')),
      );
      await tester.tap(find.byKey(const Key('save_edit_profile_button')));
      await tester.pumpAndSettle();
      expect(find.text('ZAHRA PUTRI'), findsOneWidget);

      // Stiker P4K Digital
      await tester.ensureVisible(
        find.byKey(const Key('open_p4k_sticker_button')),
      );
      await tester.tap(find.byKey(const Key('open_p4k_sticker_button')));
      await tester.pumpAndSettle();
      expect(find.text('Stiker P4K Digital'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Kunci PIN 6-Digit -> buka kembali dengan PIN default 123456
      await tester.ensureVisible(
        find.byKey(const Key('toggle_pin_lock_button')),
      );
      await tester.tap(find.byKey(const Key('toggle_pin_lock_button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Buka Mode Pin View (Terkunci PIN)'),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const Key('open_pin_view_button')),
      );
      await tester.tap(find.byKey(const Key('open_pin_view_button')));
      await tester.pumpAndSettle();
      expect(find.text('Kunci PIN App Lock'), findsOneWidget);

      for (final d in ['1', '2', '3', '4', '5', '6']) {
        await tester.ensureVisible(find.byKey(Key('pin_key_$d')));
        await tester.tap(find.byKey(Key('pin_key_$d')));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('Mode Pin View Loket'), findsOneWidget);
    },
  );

  test(
    'Unit test StateController: Conflict, Idempotency, Offline Sync, P4K, Reschedule & PIN',
    () async {
      final ctrl = KiaStateController(user: KiaUserProfile.dummyZahra);
      final slot = ctrl.slots.first;
      final idemKey = ctrl.createIdempotencyKey();

      ctrl.setSimulateConflictNextSubmit(true);
      final conflict = await ctrl.submitBooking(
        slot: slot,
        idempotencyKey: idemKey,
        readiness: PatientReadinessOption.sehatSiap,
        notes: 'Uji conflict',
      );
      expect(conflict.state, BookingFlowState.conflict);
      expect(conflict.alternativeSlots.isNotEmpty, isTrue);

      ctrl.setOfflineMode(true);
      final offline = await ctrl.submitBooking(
        slot: conflict.alternativeSlots.first,
        idempotencyKey: idemKey,
        readiness: PatientReadinessOption.sehatSiap,
        notes: 'Uji offline',
      );
      expect(offline.state, BookingFlowState.offline);
      expect(ctrl.pendingSyncCount, 1);

      ctrl.setOfflineMode(false);
      await ctrl.checkServerStatus();
      expect(ctrl.pendingSyncCount, 0);

      // Uji Reschedule
      final moved = ctrl.rescheduleAppointment(
        appointmentId: 'apt-1',
        newSlot: ctrl.slots.last,
      );
      expect(moved?.facilityName, ctrl.slots.last.facilityName);

      // Uji Edit Profil, Tambah Anak, Riwayat KIA, P4K, & PIN Lock
      ctrl.updateUserProfile(
        fullName: 'Zahra Baru',
        bloodType: 'O+',
        bpjsNumber: '09874434167',
        pregnancyWeeks: '33 Minggu',
        hplDate: '15 September 2026',
      );
      expect(ctrl.user.fullName, 'Zahra Baru');
      expect(ctrl.user.bloodType, 'O+');

      ctrl.addChildProfile(
        name: 'Nadira',
        ageLabel: '6 Bulan',
        phaseLabel: 'Mulai MPASI',
        nextVaccine: 'DPT-3',
        gender: BabyGenderOption.perempuan,
      );
      expect(ctrl.children.length, 3);

      ctrl.addHealthRecord(
        dateLabel: '17 Des 2026',
        category: KiaServiceCategory.kehamilan,
        title: 'ANC K6',
        facilityName: 'RS. PUP',
        measurementSummary: 'TD 118/75',
        clinicalNote: 'Sehat',
      );
      expect(ctrl.healthRecords.first.title, 'ANC K6');

      ctrl.lockWithPin();
      expect(ctrl.isPinLocked, isTrue);
      expect(ctrl.verifyPin('000000'), isFalse);
      expect(ctrl.isPinLocked, isTrue);
      expect(ctrl.verifyPin('123456'), isTrue);
      expect(ctrl.isPinLocked, isFalse);

      ctrl.dispose();
    },
  );
}
