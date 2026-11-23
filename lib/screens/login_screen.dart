import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/auth_model.dart';
import '../theme/kia_theme.dart';
import '../utils/auth_validator.dart';
import '../widgets/auth_widgets.dart';

/// Layar S01: Login KIA Digital (IBUHEBAT)
/// Mengikuti ukuran, tata letak, warna, dan tipografi dari frame `Login` pada Figma:
/// - Background: #FFF5F5
/// - Ilustrasi: 🤱 (128px)
/// - Judul: KIA DIGITAL (ExtraBold 24px)
/// - Subjudul: Ibu Hebat, anak sehat (Regular 16px)
/// - Input Nomor HP/ NIK & Password (#F6E2E9, radius 15px, tinggi 63px)
/// - Tombol CTA: Masuk Aplikasi (#C7D3C0, radius 15px, tinggi 63px)
/// - Tautan: "Belum punya akun KIA? Daftar di sini" (#000000 + #E5989B Bold)
class LoginScreen extends StatefulWidget {
  final List<KiaUserProfile> registeredUsers;
  final ValueChanged<KiaUserProfile> onLoginSuccess;
  final VoidCallback onNavigateToRegister;

  const LoginScreen({
    super.key,
    required this.registeredUsers,
    required this.onLoginSuccess,
    required this.onNavigateToRegister,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  String? _identifierError;
  String? _passwordError;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    FocusScope.of(context).unfocus();

    final validation = AuthValidator.validateLoginSubmit(
      identifier: _identifierController.text,
      password: _passwordController.text,
      registeredUsers: widget.registeredUsers,
    );

    if (!validation.isValid) {
      setState(() {
        _identifierError = validation.identifierError;
        _passwordError = validation.passwordError;
      });
      return;
    }

    setState(() {
      _identifierError = null;
      _passwordError = null;
    });

    final cleanId = _identifierController.text.trim();
    final matchedUser = widget.registeredUsers.firstWhere(
      (u) => u.nik == cleanId || u.phoneNumber == cleanId,
      orElse: () => KiaUserProfile.dummyZahra,
    );
    widget.onLoginSuccess(matchedUser);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KiaTheme.scaffoldBgFigma,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: KiaTheme.figmaFieldWidth,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 28),
                  // Ilustrasi Ibu & Bayi sesuai node TEXT [🤱] 128x128 pada Figma
                  const Text(
                    '🤱',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 96, height: 1.15),
                  ),
                  const SizedBox(height: 20),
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
                  const SizedBox(height: 64),
                  // Field Nomor HP/ NIK (Rectangle 16: 349x63, r=15, #F6E2E9)
                  KiaTextField(
                    label: 'Nomor HP/ NIK',
                    controller: _identifierController,
                    hintText: 'Masukkan 16 digit NIK atau No. HP',
                    errorText: _identifierError,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                    ],
                    onChanged: (_) {
                      if (_identifierError != null) {
                        setState(() => _identifierError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  // Field Password (Rectangle 17: 349x63, r=15, #F6E2E9)
                  KiaTextField(
                    label: 'Password',
                    controller: _passwordController,
                    hintText: 'Masukkan kata sandi',
                    errorText: _passwordError,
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
                  const SizedBox(height: 36),
                  // Tombol Masuk Aplikasi (Rectangle 18: 349x63, r=15, #C7D3C0)
                  KiaPrimaryButton(
                    label: 'Masuk Aplikasi',
                    onPressed: _handleLogin,
                  ),
                  const SizedBox(height: 16),
                  // Tautan "Belum punya akun KIA? Daftar di sini"
                  InkWell(
                    onTap: widget.onNavigateToRegister,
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
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
