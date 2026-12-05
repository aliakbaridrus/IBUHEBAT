import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/auth_model.dart';
import '../theme/kia_theme.dart';
import '../utils/auth_validator.dart';
import '../widgets/auth_widgets.dart';

/// Layar S01: Login KIA Digital (IBUHEBAT)
/// Mengikuti ukuran, tata letak, warna, dan tipografi dari frame `Login` pada Figma
/// serta dilengkapi State Matrix M5 & M6:
/// - State Idle, Loading (dengan Idempotency Key anti-double submit), Success, Error, Offline
/// - Pengecualian 1: Validasi NIK 16 digit & Kata Sandi tanpa menghapus input yang sudah diketik
/// - Pengecualian 2: Simulasi Mode Luring (Offline Cache)
/// - Simulasi Cepat Akun Dummy Pasien: Ibu Zahra Aulia Putri (NIK 3275015408990001)
class LoginScreen extends StatefulWidget {
  final List<KiaUserProfile> registeredUsers;
  final ValueChanged<KiaUserProfile> onLoginSuccess;
  final VoidCallback onNavigateToRegister;
  final bool isOfflineMode;
  final ValueChanged<bool>? onToggleOfflineMode;

  const LoginScreen({
    super.key,
    required this.registeredUsers,
    required this.onLoginSuccess,
    required this.onNavigateToRegister,
    this.isOfflineMode = false,
    this.onToggleOfflineMode,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _highContrastCta = false;
  AuthUiState _uiState = AuthUiState.idle;
  String? _identifierError;
  String? _passwordError;
  String? _bannerMessage;
  String? _activeIdempotencyKey;

  @override
  void initState() {
    super.initState();
    if (widget.isOfflineMode) {
      _uiState = AuthUiState.offline;
    }
  }

  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOfflineMode != oldWidget.isOfflineMode) {
      setState(() {
        _uiState = widget.isOfflineMode ? AuthUiState.offline : AuthUiState.idle;
        _bannerMessage = null;
      });
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Mengisi cepat kredensial akun simulasi Ibu Zahra Aulia Putri (Happy Path TC-01)
  void _fillDummyZahraCredentials() {
    setState(() {
      _identifierController.text = KiaUserProfile.dummyZahra.nik;
      _passwordController.text = KiaUserProfile.dummyZahra.password;
      _identifierError = null;
      _passwordError = null;
      _uiState = widget.isOfflineMode ? AuthUiState.offline : AuthUiState.idle;
      _bannerMessage =
          'Data simulasi Ibu Zahra (NIK 16 digit: ${KiaUserProfile.dummyZahra.nik}) siap digunakan.';
    });
  }

  /// Simulasi Pengecualian 1 (NIK < 16 digit) untuk menguji pesan error inline & retensi input
  void _simulateInvalidNikException() {
    setState(() {
      _identifierController.text = '3275015408';
      _passwordController.text = '12345';
    });
    _handleLogin();
  }

  Future<void> _handleLogin() async {
    // Mencegah pengiriman form ganda (double submission) saat state Loading
    if (_uiState == AuthUiState.loading) return;
    FocusScope.of(context).unfocus();

    final validation = AuthValidator.validateLoginSubmit(
      identifier: _identifierController.text,
      password: _passwordController.text,
      registeredUsers: widget.registeredUsers,
    );

    if (!validation.isValid) {
      // Pengecualian 1 (M5 & M6): Menahan navigasi, menyorot field bermasalah,
      // dan mempertahankan isian NIK yang sudah diketik agar tidak perlu mengetik ulang.
      setState(() {
        _uiState = AuthUiState.error;
        _identifierError = validation.identifierError;
        _passwordError = validation.passwordError;
        _bannerMessage =
            'Autentikasi tertahan: perbaiki kolom yang disorot merah. Isian NIK Bunda tetap tersimpan.';
      });
      return;
    }

    final idempotencyKey =
        'AUTH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    setState(() {
      _uiState = AuthUiState.loading;
      _activeIdempotencyKey = idempotencyKey;
      _identifierError = null;
      _passwordError = null;
      _bannerMessage = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    final cleanId = _identifierController.text.trim();
    final matchedUser = widget.registeredUsers.firstWhere(
      (u) => u.nik == cleanId || u.phoneNumber == cleanId,
      orElse: () => KiaUserProfile.dummyZahra,
    );

    setState(() {
      _uiState = AuthUiState.success;
    });

    widget.onLoginSuccess(matchedUser);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _uiState == AuthUiState.loading;
    final idText = _identifierController.text.trim();

    return Scaffold(
      backgroundColor: KiaTheme.scaffoldBgFigma,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 32.0,
              vertical: 20.0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: KiaTheme.figmaFieldWidth,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  // Ilustrasi Ibu & Bayi berbasis vektor Material Icon (konsisten lintas perangkat)
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: KiaTheme.inputFillPink,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: KiaTheme.dustyRosePregnancy,
                        width: 2.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.pregnant_woman_rounded,
                      size: 66,
                      color: KiaTheme.actionHighContrastTeal,
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Judul Aplikasi: KIA DIGITAL (Poppins ExtraBold 24)
                  const Text(
                    'KIA DIGITAL',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: KiaTheme.textPrimaryDark,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Tagline: Ibu Hebat, anak sehat (Poppins Regular 16)
                  const Text(
                    'Ibu Hebat, anak sehat',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: KiaTheme.textPrimaryDark,
                    ),
                  ),
                  const SizedBox(height: 36),
                  // Banner State Matrix (Offline / Error / Loading Idempotency / Info)
                  KiaStateBanner(
                    state: widget.isOfflineMode
                        ? AuthUiState.offline
                        : _uiState,
                    message: _bannerMessage,
                    idempotencyKey: _activeIdempotencyKey,
                    onRetry: _uiState == AuthUiState.error ? _handleLogin : null,
                  ),
                  // Field Nomor HP/ NIK (Rectangle 16: 349x63, r=15, #F6E2E9)
                  KiaTextField(
                    label: 'Nomor HP/ NIK',
                    controller: _identifierController,
                    hintText: '16 digit NIK / No. HP terdaftar',
                    errorText: _identifierError,
                    enabled: !isLoading,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                    ],
                    suffixBadge: idText.isNotEmpty
                        ? Text(
                            idText.startsWith('08')
                                ? 'No. HP (${idText.length})'
                                : '${idText.length}/16 digit',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: idText.length == 16 ||
                                      (idText.startsWith('08') &&
                                          idText.length >= 10)
                                  ? KiaTheme.actionHighContrastTeal
                                  : KiaTheme.textHighContrast.withValues(
                                      alpha: 0.6,
                                    ),
                            ),
                          )
                        : null,
                    onChanged: (_) {
                      setState(() {
                        if (_identifierError != null) _identifierError = null;
                        if (_uiState == AuthUiState.error) {
                          _uiState = widget.isOfflineMode
                              ? AuthUiState.offline
                              : AuthUiState.idle;
                          _bannerMessage = null;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 22),
                  // Field Password (Rectangle 17: 349x63, r=15, #F6E2E9)
                  KiaTextField(
                    label: 'Password',
                    controller: _passwordController,
                    hintText: 'Masukkan kata sandi (min. 6 karakter)',
                    errorText: _passwordError,
                    enabled: !isLoading,
                    obscureText: _obscurePassword,
                    onToggleObscure: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() {
                          _passwordError = null;
                          if (_identifierError == null &&
                              _uiState == AuthUiState.error) {
                            _uiState = widget.isOfflineMode
                                ? AuthUiState.offline
                                : AuthUiState.idle;
                            _bannerMessage = null;
                          }
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 32),
                  // Tombol Masuk Aplikasi (Rectangle 18: 349x63, r=15, #C7D3C0 / Kontras WCAG AA)
                  KiaPrimaryButton(
                    label: 'Masuk Aplikasi',
                    isLoading: isLoading,
                    loadingLabel: 'Memverifikasi Kredensial KIA...',
                    highContrastMode: _highContrastCta,
                    onPressed: _handleLogin,
                  ),
                  const SizedBox(height: 16),
                  // Tautan "Belum punya akun KIA? Daftar di sini"
                  InkWell(
                    onTap: isLoading ? null : widget.onNavigateToRegister,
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
                              text: 'Belum punya akun KIA? ',
                              style: TextStyle(fontWeight: FontWeight.w400),
                            ),
                            TextSpan(
                              text: 'Daftar di sini',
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
                  const SizedBox(height: 20),
                  // Panel Bantuan Pengujian Prototype M5 & M6 (Data Dummy & Simulasi State)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: KiaTheme.softCreamBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: KiaTheme.dustyRosePregnancy.withValues(
                          alpha: 0.45,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.science_outlined,
                              size: 16,
                              color: KiaTheme.textHighContrast,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Simulasi Uji Prototype S01 (M5 & M6)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: KiaTheme.textHighContrast,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Akun Demo: Ibu Zahra Aulia Putri\n'
                          'NIK: ${KiaUserProfile.dummyZahra.nik} • Sandi: ${KiaUserProfile.dummyZahra.password}',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: KiaTheme.textHighContrast.withValues(
                              alpha: 0.85,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ActionChip(
                              label: const Text(
                                'Isi Akun Ibu Zahra (TC-01)',
                                style: TextStyle(fontSize: 11.5),
                              ),
                              onPressed: isLoading
                                  ? null
                                  : _fillDummyZahraCredentials,
                            ),
                            ActionChip(
                              label: const Text(
                                'Uji Error NIK < 16 Digit',
                                style: TextStyle(fontSize: 11.5),
                              ),
                              onPressed: isLoading
                                  ? null
                                  : _simulateInvalidNikException,
                            ),
                            FilterChip(
                              label: const Text(
                                'Mode Offline',
                                style: TextStyle(fontSize: 11.5),
                              ),
                              selected: widget.isOfflineMode,
                              onSelected: isLoading
                                  ? null
                                  : (val) {
                                      widget.onToggleOfflineMode?.call(val);
                                    },
                            ),
                            FilterChip(
                              label: const Text(
                                'Kontras WCAG AA',
                                style: TextStyle(fontSize: 11.5),
                              ),
                              selected: _highContrastCta,
                              onSelected: isLoading
                                  ? null
                                  : (val) {
                                      setState(() => _highContrastCta = val);
                                    },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
