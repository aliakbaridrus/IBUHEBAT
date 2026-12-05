import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibuhebat/main.dart';
import 'package:ibuhebat/models/auth_model.dart';
import 'package:ibuhebat/models/kia_models.dart';
import 'package:ibuhebat/services/kia_state_controller.dart';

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
      await tester.pumpWidget(const IbuHebatApp());

      await tester.ensureVisible(find.text('Isi Akun Ibu Zahra (TC-01)'));
      await tester.tap(find.text('Isi Akun Ibu Zahra (TC-01)'));
      await tester.pump();

      await tester.ensureVisible(find.text('Masuk Aplikasi'));
      await tester.tap(find.text('Masuk Aplikasi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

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

  test(
    'Unit test StateController: simulasi Conflict, Idempotency Key, & Offline Sync',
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

      ctrl.dispose();
    },
  );
}
