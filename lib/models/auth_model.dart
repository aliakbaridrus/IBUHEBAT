// Model data autentikasi, profil pasien KIA Digital, dan State Matrix (M5 & M6).
// Hanya menggunakan pustaka bawaan Dart.

enum AuthUiState {
  idle,
  loading,
  success,
  error,
  offline,
}

enum BabyGenderOption {
  lakiLaki('Laki - Laki'),
  perempuan('Perempuan'),
  belumTahu('Belum Tahu');

  final String label;
  const BabyGenderOption(this.label);
}

class KiaUserProfile {
  final String fullName;
  final String roleLabel;
  final String nik;
  final String phoneNumber;
  final String password;
  final String bloodType;
  final String bpjsNumber;
  final String pregnancyWeeks;
  final String hplDate;
  final String fetalCondition;
  final String childAgeMonths;
  final String childPhase;
  final BabyGenderOption babyGender;

  const KiaUserProfile({
    required this.fullName,
    required this.roleLabel,
    required this.nik,
    required this.phoneNumber,
    required this.password,
    required this.bloodType,
    required this.bpjsNumber,
    required this.pregnancyWeeks,
    required this.hplDate,
    required this.fetalCondition,
    required this.childAgeMonths,
    required this.childPhase,
    this.babyGender = BabyGenderOption.belumTahu,
  });

  KiaUserProfile copyWith({
    String? fullName,
    String? roleLabel,
    String? nik,
    String? phoneNumber,
    String? password,
    String? bloodType,
    String? bpjsNumber,
    String? pregnancyWeeks,
    String? hplDate,
    String? fetalCondition,
    String? childAgeMonths,
    String? childPhase,
    BabyGenderOption? babyGender,
  }) {
    return KiaUserProfile(
      fullName: fullName ?? this.fullName,
      roleLabel: roleLabel ?? this.roleLabel,
      nik: nik ?? this.nik,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      password: password ?? this.password,
      bloodType: bloodType ?? this.bloodType,
      bpjsNumber: bpjsNumber ?? this.bpjsNumber,
      pregnancyWeeks: pregnancyWeeks ?? this.pregnancyWeeks,
      hplDate: hplDate ?? this.hplDate,
      fetalCondition: fetalCondition ?? this.fetalCondition,
      childAgeMonths: childAgeMonths ?? this.childAgeMonths,
      childPhase: childPhase ?? this.childPhase,
      babyGender: babyGender ?? this.babyGender,
    );
  }

  /// Data dummy resmi sesuai dokumen M5 & M6:
  /// Persona simulasi: Ibu Zahra Aulia Putri
  /// NIK: 3275015408990001 (16 digit)
  /// No. BPJS: 09874434167 | Gol. Darah: A+
  static const KiaUserProfile dummyZahra = KiaUserProfile(
    fullName: 'Zahra Aulia Putri',
    roleLabel: 'Ibu Hebat',
    nik: '3275015408990001',
    phoneNumber: '081234567890',
    password: 'password123',
    bloodType: 'A+',
    bpjsNumber: '09874434167',
    pregnancyWeeks: '32 Minggu',
    hplDate: '15 September 2026',
    fetalCondition: 'Kondisi Janin Sehat',
    childAgeMonths: '9 Bulan',
    childPhase: 'Fase Aktif Merangkak',
    babyGender: BabyGenderOption.perempuan,
  );
}
