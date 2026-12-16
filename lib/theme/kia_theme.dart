import 'package:flutter/material.dart';
import '../models/auth_model.dart';

/// Palet Warna & Tipografi lengkap sesuai Desain Figma (S01–S06)
/// serta UI Style Guide M4–M8 (Pastel Maternal & Earth Tones + WCAG 2.1 Level AA).
class KiaTheme {
  KiaTheme._();

  // Warna Frame Login & Buat Akun (S01 / S01b) pada canvas.fig
  static const Color scaffoldBgFigma = Color(0xFFFFF5F5);
  static const Color appBgLight = Color(0xFFF8F9FA);
  static const Color softCreamBg = Color(0xFFF4EFEA);
  static const Color cardCreamSurface = Color(0xFFF0EBE3);
  static const Color educationThumbCream = Color(0xFFF0EBE3);
  static const Color toggleTrackBeige = Color(0xFFEDE8DC);
  static const Color pillSurfaceNeutral = Color(0xFFDEDED1);
  static const Color pillTextSage = Color(0xFF777C6D);
  static const Color segmentInactiveGray = Color(0xFF727272);
  static const Color inputFillPink = Color(0xFFF6E2E9);
  static const Color ctaSageGreen = Color(0xFFC7D3C0);
  static const Color linkDustyPink = Color(0xFFE5989B);

  // Warna Chip, Aksen Pita Samping & Kartu Beranda / Jadwal pada Figma (S02 & S03)
  static const Color pregnancyCardPink = Color(0xFFE2B4BD);
  static const Color chipBoyTeal = Color(0xFF83C5BE);
  static const Color chipGirlPink = Color(0xFFE5989B);
  static const Color chipUnknownSage = Color(0xFFB8CFB3);
  static const Color scheduleAccentPink = Color(0xFFE5989B);
  static const Color scheduleAccentTeal = Color(0xFF83C5BE);
  static const Color ambulancePinkText = Color(0xFFFF8E9E);

  // Warna UI Style Guide M4–M8 & Peningkatan Kontras WCAG 2.1 Level AA (>= 4.5:1)
  static const Color dustyRosePregnancy = Color(0xFFDFA0A6);
  static const Color sageTealChild = Color(0xFF7BC0B7);
  static const Color textPrimaryDark = Color(0xFF000000);
  static const Color textHighContrast = Color(0xFF16283B);
  static const Color textMuted = Color(0xFF52606D);
  static const Color errorHighContrast = Color(0xFFB42318);
  static const Color actionHighContrastTeal = Color(0xFF24665E);
  static const Color offlineAmberBg = Color(0xFFFFF8E6);
  static const Color offlineAmberBorder = Color(0xFFD97706);
  static const Color offlineAmberText = Color(0xFF78350F);
  static const Color badgeGoldAccent = Color(0xFFD99B00);

  // Dimensi standar Figma & Aksesibilitas Touch Target WCAG AA (>= 48x48 dp)
  static const double figmaFrameWidth = 412.0;
  static const double figmaFieldWidth = 349.0;
  static const double figmaFieldHeight = 63.0;
  static const double figmaChipHeight = 48.0;
  static const double figmaCornerRadius = 15.0;
  static const double cardCornerRadius = 20.0;
  static const double heroCardRadius = 25.0;

  /// Menentukan warna hero card Mode Anak sesuai Frame Figma:
  /// - Android Compact - 7 (Laki - Laki): #83C5BE
  /// - Android Compact - 8 (Perempuan): #E5989B
  /// - Android Compact - 9 (Belum Tahu): #B8CFB3
  static Color childCardColorFor(BabyGenderOption gender) {
    return switch (gender) {
      BabyGenderOption.lakiLaki => chipBoyTeal,
      BabyGenderOption.perempuan => chipGirlPink,
      BabyGenderOption.belumTahu => chipUnknownSage,
    };
  }

  /// Bayangan kartu halus konsisten lintas layar S02–S06.
  static List<BoxShadow> get softCardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: appBgLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: dustyRosePregnancy,
        surface: appBgLight,
        error: errorHighContrast,
      ),
      fontFamily: 'Poppins',
    );
  }
}
