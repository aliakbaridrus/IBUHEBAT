import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/auth_model.dart';
import '../theme/kia_theme.dart';
import '../utils/auth_validator.dart';
import '../widgets/auth_widgets.dart';

/// Layar S01b: Buat Akun / Registrasi KIA Digital (IBUHEBAT)
/// Mengikuti desain Figma (`Buat akun Laki` & `Buat akun Perempuan`) serta spesifikasi M5 & M6:
/// - Judul: BUAT AKUN ("Mulai pantau kesehatan ibu & si kecil")
/// - Field Nama Lengkap, Nomor Induk Kependudukan (NIK 16 digit), Buat Kata Sandi
/// - Pilihan 3 chip Jenis Kelamin (Opsional): 'Laki - Laki' (#83C5BE), 'Perempuan' (#E5989B), 'Belum Tahu' (#B8CFB3)
/// - Informasi persetujuan perlindungan data pribadi (UU PDP - M6 Bagian 06)
/// - Auto-save Draft lokal agar data tidak hilang saat berpindah kembali ke Login (S01b <-> S01)
class RegisterScreen extends StatefulWidget {
  final List<KiaUserProfile> registeredUsers;
  final ValueChanged<KiaUserProfile> onRegisterSuccess;
  final VoidCallback onNavigateToLogin;
  final String initialDraftName;
  final String initialDraftNik;
  final BabyGenderOption? initialDraftGender;
  final void Function(String name, String nik, BabyGenderOption? gender)?
      onDraftChanged;

  const RegisterScreen({
    super.key,
    required this.registeredUsers,
    required this.onRegisterSuccess,
    required this.onNavigateToLogin,
    this.initialDraftName = '',
    this.initialDraftNik = '',
    this.initialDraftGender = BabyGenderOption.belumTahu,
    this.onDraftChanged,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _nikController;
  final TextEditingController _passwordController = TextEditingController();

  BabyGenderOption? _selectedGender;
  bool _obscurePassword = true;
  AuthUiState _uiState = AuthUiState.idle;
  String? _nameError;
  String? _nikError;
  String? _passwordError;
  String? _stateBannerMessage;
  String? _activeIdempotencyKey;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialDraftName);
    _nikController = TextEditingController(text: widget.initialDraftNik);
    _selectedGender = widget.initialDraftGender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nikController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _syncDraft() {
    widget.onDraftChanged?.call(
      _nameController.text,
      _nikController.text,
      _selectedGender,
    );
  }

  Future<void> _handleRegister() async {
    if (_uiState == AuthUiState.loading) return;
    FocusScope.of(context).unfocus();

    final validation = AuthValidator.validateRegisterSubmit(
      fullName: _nameController.text,
      nik: _nikController.text,
      password: _passwordController.text,
      registeredUsers: widget.registeredUsers,
    );

    if (!validation.isValid) {
      setState(() {
        _uiState = AuthUiState.error;
        _nameError = validation.nameError;
        _nikError = validation.identifierError;
        _passwordError = validation.passwordError;
        _stateBannerMessage =
            'Pendaftaran tertahan: periksa kembali field yang disorot merah. Data yang sudah diketik tetap tersimpan.';
      });
      return;
    }

    final idempotencyKey =
        'REG-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    setState(() {
      _uiState = AuthUiState.loading;
      _activeIdempotencyKey = idempotencyKey;
      _nameError = null;
      _nikError = null;
      _passwordError = null;
      _stateBannerMessage = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    final newUser = KiaUserProfile(
      fullName: _nameController.text.trim(),
      roleLabel: 'Ibu Hebat',
      nik: _nikController.text.trim(),
      phoneNumber: '0812${_nikController.text.trim().substring(8, 16)}',
      password: _passwordController.text,
      bloodType: 'A+',
      bpjsNumber: '09874434167',
      pregnancyWeeks: '32 Minggu',
      hplDate: '15 September 2026',
      fetalCondition: 'Kondisi Janin Sehat',
      childAgeMonths: '9 Bulan',
      childPhase: 'Fase Aktif Merangkak',
      babyGender: _selectedGender ?? BabyGenderOption.belumTahu,
    );

    setState(() {
      _uiState = AuthUiState.success;
    });

    widget.onRegisterSuccess(newUser);
  }

  @override
  Widget build(BuildContext context) {
    final nikLen = _nikController.text.trim().length;
    final isLoading = _uiState == AuthUiState.loading;

    return Scaffold(
      backgroundColor: KiaTheme.scaffoldBgFigma,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 32.0,
              vertical: 24.0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: KiaTheme.figmaFieldWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  // Header BUAT AKUN (Poppins ExtraBold 24px)
                  const Text(
                    'BUAT AKUN',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: KiaTheme.textPrimaryDark,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Subjudul: Mulai pantau kesehatan ibu & si kecil (Poppins Regular 16px)
                  const Text(
                    'Mulai pantau kesehatan ibu & si kecil',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: KiaTheme.textPrimaryDark,
                    ),
                  ),
                  const SizedBox(height: 28),
                  KiaStateBanner(
                    state: _uiState,
                    message: _stateBannerMessage,
                    idempotencyKey: _activeIdempotencyKey,
                  ),
                  // Field 1: Nama Lengkap (Rectangle 16: 349x63, r=15, #F6E2E9)
                  KiaTextField(
                    label: 'Nama Lengkap',
                    controller: _nameController,
                    hintText: 'Contoh: Zahra Aulia Putri',
                    errorText: _nameError,
                    enabled: !isLoading,
                    onChanged: (_) {
                      _syncDraft();
                      if (_nameError != null) {
                        setState(() => _nameError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 18),
                  // Field 2: Nomor Induk Kependudukan (NIK) (Rectangle 17: 349x63, r=15, #F6E2E9)
                  KiaTextField(
                    label: 'Nomor Induk Kependudukan (NIK)',
                    controller: _nikController,
                    hintText: '16 digit angka sesuai KTP/KIA',
                    errorText: _nikError,
                    enabled: !isLoading,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                    ],
                    suffixBadge: Text(
                      '$nikLen/16 digit',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: nikLen == 16
                            ? KiaTheme.actionHighContrastTeal
                            : KiaTheme.textHighContrast.withValues(alpha: 0.6),
                      ),
                    ),
                    onChanged: (_) {
                      _syncDraft();
                      setState(() {
                        if (_nikError != null) _nikError = null;
                      });
                    },
                  ),
                  const SizedBox(height: 18),
                  // Pilihan 3 Chip Jenis Kelamin (Opsional): Laki - Laki, Perempuan, Belum Tahu
                  KiaGenderChipSelector(
                    selectedGender: _selectedGender,
                    enabled: !isLoading,
                    onSelected: (gender) {
                      setState(() => _selectedGender = gender);
                      _syncDraft();
                    },
                  ),
                  const SizedBox(height: 18),
                  // Field 4: Buat Kata Sandi (Rectangle 22: 349x63, r=15, #F6E2E9)
                  KiaTextField(
                    label: 'Buat Kata Sandi',
                    controller: _passwordController,
                    hintText: 'Minimal 6 karakter',
                    errorText: _passwordError,
                    enabled: !isLoading,
                    obscureText: _obscurePassword,
                    onToggleObscure: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() => _passwordError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  // Informasi persetujuan penggunaan data & privasi (M6 Bagian 06 - UU PDP)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: KiaTheme.softCreamBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          size: 16,
                          color: KiaTheme.actionHighContrastTeal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Auto-save Draft aktif • Data KIA dilindungi sesuai kebijakan privasi UU PDP & hanya menggunakan data simulasi.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: KiaTheme.textHighContrast.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Tombol CTA Daftar Sekarang (Rectangle 18: 349x63, r=15, #C7D3C0)
                  KiaPrimaryButton(
                    label: 'Daftar Sekarang',
                    isLoading: isLoading,
                    loadingLabel: 'Mendaftarkan Akun KIA...',
                    onPressed: _handleRegister,
                  ),
                  const SizedBox(height: 16),
                  // Tautan kembali ke Login: "Sudah punya akun? Masuk di sini"
                  InkWell(
                    onTap: isLoading ? null : widget.onNavigateToLogin,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 4.0,
                      ),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: const TextSpan(
                          style: TextStyle(
                            fontSize: 15.5,
                            fontFamily: 'Poppins',
                            color: KiaTheme.textPrimaryDark,
                          ),
                          children: [
                            TextSpan(
                              text: 'Sudah punya akun? ',
                              style: TextStyle(fontWeight: FontWeight.w400),
                            ),
                            TextSpan(
                              text: 'Masuk di sini',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: KiaTheme.linkDustyPink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
