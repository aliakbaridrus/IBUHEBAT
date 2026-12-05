import 'package:flutter_test/flutter_test.dart';
import 'package:ibuhebat/main.dart';
import 'package:ibuhebat/models/auth_model.dart';

void main() {
  testWidgets(
    'Layar Login S01 menampilkan elemen sesuai desain Figma & validasi NIK 16 digit',
    (WidgetTester tester) async {
      await tester.pumpWidget(const IbuHebatApp());

      // Memastikan elemen desain Figma tampil di layar Login S01
      expect(find.text('KIA DIGITAL'), findsOneWidget);
      expect(find.text('Ibu Hebat, anak sehat'), findsOneWidget);
      expect(find.text('Nomor HP/ NIK'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Masuk Aplikasi'), findsOneWidget);

      // Uji Pengecualian 1: Tekan Masuk Aplikasi saat NIK kosong/kurang dari 16 digit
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
      // Memastikan input NIK yang sudah diketik tetap tersimpan (tidak di-reset)
      expect(find.text('3275015408'), findsOneWidget);
    },
  );

  testWidgets(
    'Navigasi S01 <-> S01b (Buat Akun) dan pilihan chip Belum Tahu (TC-03)',
    (WidgetTester tester) async {
      await tester.pumpWidget(const IbuHebatApp());

      // Navigasi ke layar Buat Akun (S01b)
      await tester.tap(find.textContaining('Daftar di sini'));
      await tester.pumpAndSettle();

      expect(find.text('BUAT AKUN'), findsOneWidget);
      expect(
        find.text('Mulai pantau kesehatan ibu & si kecil'),
        findsOneWidget,
      );
      expect(find.text('Laki - Laki'), findsOneWidget);
      expect(find.text('Perempuan'), findsOneWidget);
      expect(find.text('Belum Tahu'), findsOneWidget);
      expect(find.text('Daftar Sekarang'), findsOneWidget);

      // Kembali ke layar Login (S01)
      await tester.tap(find.textContaining('Masuk di sini'));
      await tester.pumpAndSettle();

      expect(find.text('KIA DIGITAL'), findsOneWidget);
    },
  );

  testWidgets(
    'Login berhasil dengan akun simulasi Ibu Zahra Aulia Putri (TC-01)',
    (WidgetTester tester) async {
      await tester.pumpWidget(const IbuHebatApp());

      await tester.tap(find.text('Isi Akun Ibu Zahra (TC-01)'));
      await tester.pump();

      expect(find.text(KiaUserProfile.dummyZahra.nik), findsOneWidget);

      await tester.tap(find.text('Masuk Aplikasi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('Halo, Ibu Zahra!'), findsOneWidget);
      expect(find.text('09874434167'), findsOneWidget);
    },
  );
}
