import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/auth_model.dart';
import '../theme/kia_theme.dart';

/// Input field bergaya Figma (Rectangle 16, 17, 22):
/// - Warna latar: #F6E2E9
/// - Corner radius: 15px
/// - Tinggi kotak: 63px
/// - Sorotan tepi merah (#B42318) & pesan error inline saat validasi gagal
/// - Mempertahankan teks yang sudah diketik (tidak mereset controller)
class KiaTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? errorText;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final Widget? suffixBadge;

  const KiaTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.errorText,
    this.obscureText = false,
    this.onToggleObscure,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.onChanged,
    this.enabled = true,
    this.suffixBadge,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 14.0, bottom: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: KiaTheme.textPrimaryDark,
                  ),
                ),
              ),
              if (suffixBadge != null) suffixBadge!,
            ],
          ),
        ),
        Container(
          height: KiaTheme.figmaFieldHeight,
          decoration: BoxDecoration(
            color: KiaTheme.inputFillPink,
            borderRadius: BorderRadius.circular(KiaTheme.figmaCornerRadius),
            border: Border.all(
              color: hasError
                  ? KiaTheme.errorHighContrast
                  : Colors.transparent,
              width: hasError ? 2.0 : 1.0,
            ),
          ),
          alignment: Alignment.center,
          child: TextField(
            controller: controller,
            enabled: enabled,
            obscureText: obscureText,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: KiaTheme.textHighContrast,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                fontSize: 14,
                color: KiaTheme.textHighContrast.withValues(alpha: 0.45),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),
              suffixIcon: onToggleObscure != null
                  ? IconButton(
                      onPressed: enabled ? onToggleObscure : null,
                      tooltip: obscureText
                          ? 'Tampilkan kata sandi'
                          : 'Sembunyikan kata sandi',
                      icon: Icon(
                        obscureText
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: KiaTheme.textHighContrast.withValues(alpha: 0.7),
                      ),
                    )
                  : null,
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 10.0, top: 6.0, right: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 16,
                  color: KiaTheme.errorHighContrast,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    errorText!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: KiaTheme.errorHighContrast,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Tombol aksi utama (CTA) bergaya Figma (Rectangle 18: #C7D3C0, tinggi 63px, radius 15px)
/// dengan dukungan State Loading (disabled sementara + spinner anti-double submit)
/// dan opsi mode kontras tinggi WCAG 2.1 AA (#24665E).
class KiaPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String loadingLabel;
  final bool highContrastMode;

  const KiaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel = 'Memverifikasi kredensial...',
    this.highContrastMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = highContrastMode
        ? KiaTheme.actionHighContrastTeal
        : KiaTheme.ctaSageGreen;

    return SizedBox(
      width: double.infinity,
      height: KiaTheme.figmaFieldHeight,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          disabledBackgroundColor: bgColor.withValues(alpha: 0.65),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KiaTheme.figmaCornerRadius),
          ),
        ),
        child: isLoading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      loadingLabel,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

/// Chip pilihan Jenis Kelamin (Opsional) sesuai Frame Buat Akun di Figma:
/// - Laki - Laki (#83C5BE)
/// - Perempuan (#E5989B)
/// - Belum Tahu (#B8CFB3) — Memfasilitasi ibu hamil trimester awal (Justifikasi UI #3 & TC-03)
class KiaGenderChipSelector extends StatelessWidget {
  final BabyGenderOption? selectedGender;
  final ValueChanged<BabyGenderOption?> onSelected;
  final bool enabled;

  const KiaGenderChipSelector({
    super.key,
    required this.selectedGender,
    required this.onSelected,
    this.enabled = true,
  });

  Color _chipColor(BabyGenderOption option) {
    switch (option) {
      case BabyGenderOption.lakiLaki:
        return KiaTheme.chipBoyTeal;
      case BabyGenderOption.perempuan:
        return KiaTheme.chipGirlPink;
      case BabyGenderOption.belumTahu:
        return KiaTheme.chipUnknownSage;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 14.0, bottom: 10.0),
          child: Text(
            'Jenis Kelamin (Opsional)',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: KiaTheme.textPrimaryDark,
            ),
          ),
        ),
        Row(
          children: BabyGenderOption.values.map((option) {
            final isSelected = selectedGender == option;
            final baseColor = _chipColor(option);

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: option != BabyGenderOption.belumTahu ? 7.0 : 0.0,
                ),
                child: GestureDetector(
                  onTap: enabled
                      ? () {
                          if (isSelected) {
                            onSelected(null);
                          } else {
                            onSelected(option);
                          }
                        }
                      : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: KiaTheme.figmaChipHeight,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? baseColor
                          : baseColor.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(
                        KiaTheme.figmaCornerRadius,
                      ),
                      border: Border.all(
                        color: isSelected
                            ? KiaTheme.textHighContrast
                            : Colors.transparent,
                        width: isSelected ? 2.0 : 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isSelected ? 0.25 : 0.14,
                          ),
                          offset: const Offset(0, 4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSelected) ...[
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            option.label,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Banner non-intrusif untuk State Matrix (Offline Mode / Error Recovery / Info State)
/// sesuai dokumen M5 Bagian 05 & M6 Bagian 05.
class KiaStateBanner extends StatelessWidget {
  final AuthUiState state;
  final String? message;
  final VoidCallback? onRetry;
  final String? idempotencyKey;

  const KiaStateBanner({
    super.key,
    required this.state,
    this.message,
    this.onRetry,
    this.idempotencyKey,
  });

  @override
  Widget build(BuildContext context) {
    if (state == AuthUiState.idle && (message == null || message!.isEmpty)) {
      return const SizedBox.shrink();
    }

    Color bgColor;
    Color borderColor;
    Color textColor;
    IconData icon;
    String defaultMsg;

    switch (state) {
      case AuthUiState.offline:
        bgColor = KiaTheme.offlineAmberBg;
        borderColor = KiaTheme.offlineAmberBorder;
        textColor = KiaTheme.offlineAmberText;
        icon = Icons.wifi_off_rounded;
        defaultMsg =
            'Mode Luring (Offline): Menampilkan data terakhir yang tersimpan di perangkat.';
        break;
      case AuthUiState.error:
        bgColor = const Color(0xFFFEE4E2);
        borderColor = KiaTheme.errorHighContrast;
        textColor = KiaTheme.errorHighContrast;
        icon = Icons.warning_amber_rounded;
        defaultMsg =
            'Validasi belum sesuai. Isian Bunda tetap tersimpan, silakan perbaiki kolom yang disorot.';
        break;
      case AuthUiState.loading:
        bgColor = const Color(0xFFE6F4F1);
        borderColor = KiaTheme.actionHighContrastTeal;
        textColor = KiaTheme.actionHighContrastTeal;
        icon = Icons.lock_clock_outlined;
        defaultMsg =
            'Memproses autentikasi aman (Idempotency Key: ${idempotencyKey ?? "aktif"})...';
        break;
      case AuthUiState.success:
        bgColor = const Color(0xFFE6F4F1);
        borderColor = KiaTheme.actionHighContrastTeal;
        textColor = KiaTheme.actionHighContrastTeal;
        icon = Icons.verified_user_outlined;
        defaultMsg = 'Autentikasi KIA Digital berhasil diverifikasi.';
        break;
      case AuthUiState.idle:
        bgColor = KiaTheme.softCreamBg;
        borderColor = KiaTheme.dustyRosePregnancy;
        textColor = KiaTheme.textHighContrast;
        icon = Icons.info_outline_rounded;
        defaultMsg = message ?? '';
        break;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: textColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message ?? defaultMsg,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
          if (onRetry != null &&
              (state == AuthUiState.error || state == AuthUiState.offline))
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: textColor,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(48, 36),
              ),
              child: const Text(
                'Coba Lagi',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
