import 'package:flutter/material.dart';

/// Palet Warna & Tipografi sesuai Desain Figma (Login & Buat Akun)
/// serta UI Style Guide M4–M6 (Pastel Maternal & Earth Tones + WCAG 2.1 AA).
class KiaTheme {
  KiaTheme._();

  // Warna langsung dari node Frame Login & Buat Akun pada canvas.fig
  static const Color scaffoldBgFigma = Color(0xFFFFF5F5);
  static const Color softCreamBg = Color(0xFFF4EFEA);
  static const Color inputFillPink = Color(0xFFF6E2E9);
  static const Color ctaSageGreen = Color(0xFFC7D3C0);
  static const Color linkDustyPink = Color(0xFFE5989B);

  // Warna Chip Jenis Kelamin pada Frame Buat Akun (Rectangle 19, 20, 21)
  static const Color chipBoyTeal = Color(0xFF83C5BE);
  static const Color chipGirlPink = Color(0xFFE5989B);
  static const Color chipUnknownSage = Color(0xFFB8CFB3);

  // Warna UI Style Guide M4–M6 & Peningkatan Kontras WCAG 2.1 Level AA (>= 4.5:1)
  static const Color dustyRosePregnancy = Color(0xFFDFA0A6);
  static const Color sageTealChild = Color(0xFF7BC0B7);
  static const Color textPrimaryDark = Color(0xFF000000);
  static const Color textHighContrast = Color(0xFF16283B);
  static const Color errorHighContrast = Color(0xFFB42318);
  static const Color actionHighContrastTeal = Color(0xFF24665E);
  static const Color offlineAmberBg = Color(0xFFFFF8E6);
  static const Color offlineAmberBorder = Color(0xFFD97706);
  static const Color offlineAmberText = Color(0xFF78350F);

  // Dimensi dari Figma (Frame 412 x 917, Input & Button 349 x 63, Radius 15)
  static const double figmaFrameWidth = 412.0;
  static const double figmaFieldWidth = 349.0;
  static const double figmaFieldHeight = 63.0;
  static const double figmaChipHeight = 48.0; // >= 48dp standar touch target WCAG AA (Figma: 46px)
  static const double figmaCornerRadius = 15.0;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: scaffoldBgFigma,
      colorScheme: ColorScheme.fromSeed(
        seedColor: dustyRosePregnancy,
        surface: scaffoldBgFigma,
        error: errorHighContrast,
      ),
      fontFamily: 'Poppins',
    );
  }
}
