import '../models/auth_model.dart';

/// Hasil validasi form Login dan Buat Akun KIA Digital (S01 & S01b).
/// Mengikuti spesifikasi Pengecualian 1 (Validasi Input Gagal / Kredensial Salah)
/// pada dokumen M5 & M6.
class AuthValidationResult {
  final String? identifierError;
  final String? nameError;
  final String? passwordError;
  final String? generalError;

  const AuthValidationResult({
    this.identifierError,
    this.nameError,
    this.passwordError,
    this.generalError,
  });

  bool get isValid =>
      identifierError == null &&
      nameError == null &&
      passwordError == null &&
      generalError == null;
}

class AuthValidator {
  AuthValidator._();

  static final RegExp _digitsOnly = RegExp(r'^\d+$');

  /// Validasi Nomor HP / NIK 16 digit pada layar Login (S01).
  /// Mendukung input NIK (wajib tepat 16 digit angka) atau Nomor HP (10-13 digit diawali 08).
  static String? validateLoginIdentifier(String rawInput) {
    final value = rawInput.trim();
    if (value.isEmpty) {
      return 'NIK harus terdiri dari 16 digit angka (atau masukkan Nomor HP terdaftar).';
    }
    if (!_digitsOnly.hasMatch(value)) {
      return 'Nomor HP / NIK wajib berupa angka tanpa huruf atau simbol.';
    }
    // Jika diawali '08' dan panjang 10-13 digit, dianggap Nomor HP valid
    if (value.startsWith('08') && value.length >= 10 && value.length <= 13) {
      return null;
    }
    // Selain Nomor HP, wajib memenuhi aturan NIK 16 digit angka sesuai M5 & M6
    if (value.length != 16) {
      return 'NIK harus terdiri dari 16 digit angka.';
    }
    return null;
  }

  /// Validasi khusus NIK 16 digit pada layar Buat Akun / Registrasi (S01b).
  static String? validateNik16Digits(String rawInput) {
    final value = rawInput.trim();
    if (value.isEmpty) {
      return 'NIK harus terdiri dari 16 digit angka.';
    }
    if (!_digitsOnly.hasMatch(value) || value.length != 16) {
      return 'NIK harus terdiri dari 16 digit angka.';
    }
    return null;
  }

  /// Validasi Nama Lengkap pada layar Buat Akun (S01b).
  static String? validateFullName(String rawInput) {
    final value = rawInput.trim();
    if (value.isEmpty) {
      return 'Nama lengkap tidak boleh kosong.';
    }
    if (value.length < 3) {
      return 'Nama lengkap minimal terdiri dari 3 karakter.';
    }
    return null;
  }

  /// Validasi Kata Sandi (minimal 6 karakter, tidak boleh kosong) sesuai M5 Bagian 04.
  static String? validatePassword(String rawInput) {
    if (rawInput.isEmpty) {
      return 'Kata sandi tidak boleh kosong (minimal 6 karakter).';
    }
    if (rawInput.length < 6) {
      return 'Kata sandi minimal terdiri dari 6 karakter.';
    }
    return null;
  }

  /// Validasi form Login secara menyeluruh beserta verifikasi terhadap akun terdaftar.
  static AuthValidationResult validateLoginSubmit({
    required String identifier,
    required String password,
    required List<KiaUserProfile> registeredUsers,
  }) {
    final idErr = validateLoginIdentifier(identifier);
    final passErr = validatePassword(password);

    if (idErr != null || passErr != null) {
      return AuthValidationResult(
        identifierError: idErr,
        passwordError: passErr,
      );
    }

    final cleanId = identifier.trim();
    KiaUserProfile? matchedUser;
    for (final user in registeredUsers) {
      if (user.nik == cleanId || user.phoneNumber == cleanId) {
        matchedUser = user;
        break;
      }
    }

    if (matchedUser == null) {
      return const AuthValidationResult(
        identifierError:
            'Nomor HP / NIK belum terdaftar. Gunakan NIK simulasi atau Daftar Akun.',
      );
    }

    if (matchedUser.password != password) {
      return const AuthValidationResult(
        passwordError: 'Kata sandi tidak sesuai.',
      );
    }

    return const AuthValidationResult();
  }

  /// Validasi form Buat Akun / Registrasi (S01b).
  static AuthValidationResult validateRegisterSubmit({
    required String fullName,
    required String nik,
    required String password,
    required List<KiaUserProfile> registeredUsers,
  }) {
    final nameErr = validateFullName(fullName);
    final nikErr = validateNik16Digits(nik);
    final passErr = validatePassword(password);

    if (nameErr != null || nikErr != null || passErr != null) {
      return AuthValidationResult(
        nameError: nameErr,
        identifierError: nikErr,
        passwordError: passErr,
      );
    }

    final cleanNik = nik.trim();
    final alreadyExists = registeredUsers.any((u) => u.nik == cleanNik);
    if (alreadyExists) {
      return const AuthValidationResult(
        identifierError:
            'NIK sudah terdaftar. Silakan masuk melalui halaman Login.',
      );
    }

    return const AuthValidationResult();
  }
}
