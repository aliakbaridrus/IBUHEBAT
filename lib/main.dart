import 'package:flutter/material.dart';
import 'models/auth_model.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'theme/kia_theme.dart';
import 'widgets/auth_widgets.dart';

void main() {
  runApp(const IbuHebatApp());
}

class IbuHebatApp extends StatelessWidget {
  const IbuHebatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IBUHEBAT — KIA Digital',
      debugShowCheckedModeBanner: false,
      theme: KiaTheme.lightTheme,
      home: const AuthFlowShell(),
    );
  }
}

/// Pengelola sesi Autentikasi S01 (Login) <-> S01b (Buat Akun) -> Sesi Aktif Pasien
/// Menggunakan pure Dart state management tanpa package eksternal.
class AuthFlowShell extends StatefulWidget {
  const AuthFlowShell({super.key});

  @override
  State<AuthFlowShell> createState() => _AuthFlowShellState();
}

class _AuthFlowShellState extends State<AuthFlowShell> {
  final List<KiaUserProfile> _registeredUsers = [
    KiaUserProfile.dummyZahra,
  ];

  KiaUserProfile? _activeUser;
  bool _showRegisterScreen = false;
  bool _isOfflineMode = false;

  // Auto-save Draft form Buat Akun (S01b) agar tidak hilang saat kembali ke S01
  String _draftRegisterName = '';
  String _draftRegisterNik = '';
  BabyGenderOption? _draftRegisterGender = BabyGenderOption.belumTahu;

  void _handleLoginSuccess(KiaUserProfile user) {
    setState(() {
      _activeUser = user;
      _showRegisterScreen = false;
    });
  }

  void _handleRegisterSuccess(KiaUserProfile newUser) {
    setState(() {
      _registeredUsers.add(newUser);
      _activeUser = newUser;
      _showRegisterScreen = false;
      _draftRegisterName = '';
      _draftRegisterNik = '';
      _draftRegisterGender = BabyGenderOption.belumTahu;
    });
  }

  void _handleLogout() {
    setState(() {
      _activeUser = null;
      _showRegisterScreen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_activeUser != null) {
      return AuthenticatedSessionPreview(
        user: _activeUser!,
        isOfflineMode: _isOfflineMode,
        onLogout: _handleLogout,
      );
    }

    if (_showRegisterScreen) {
      return RegisterScreen(
        registeredUsers: _registeredUsers,
        initialDraftName: _draftRegisterName,
        initialDraftNik: _draftRegisterNik,
        initialDraftGender: _draftRegisterGender,
        onDraftChanged: (name, nik, gender) {
          _draftRegisterName = name;
          _draftRegisterNik = nik;
          _draftRegisterGender = gender;
        },
        onRegisterSuccess: _handleRegisterSuccess,
        onNavigateToLogin: () {
          setState(() => _showRegisterScreen = false);
        },
      );
    }

    return LoginScreen(
      registeredUsers: _registeredUsers,
      isOfflineMode: _isOfflineMode,
      onToggleOfflineMode: (offline) {
        setState(() => _isOfflineMode = offline);
      },
      onLoginSuccess: _handleLoginSuccess,
      onNavigateToRegister: () {
        setState(() => _showRegisterScreen = true);
      },
    );
  }
}

/// Tampilan konfirmasi sesi setelah Login / Buat Akun berhasil (State: Success)
/// Menampilkan sapaan personal "Halo, Ibu Zahra! Semoga sehat selalu hari ini.",
/// ringkasan identitas KIA & BPJS, serta tombol Logout 1-ketukan kembali ke Login (S01).
class AuthenticatedSessionPreview extends StatelessWidget {
  final KiaUserProfile user;
  final bool isOfflineMode;
  final VoidCallback onLogout;

  const AuthenticatedSessionPreview({
    super.key,
    required this.user,
    required this.isOfflineMode,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final firstName = user.fullName.split(' ').first;

    return Scaffold(
      backgroundColor: KiaTheme.scaffoldBgFigma,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 28.0,
              vertical: 24.0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: KiaTheme.figmaFieldWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (isOfflineMode)
                    const KiaStateBanner(state: AuthUiState.offline),
                  const KiaStateBanner(
                    state: AuthUiState.success,
                    message:
                        'Login Berhasil (State: Success) • Sesi KIA Digital Terautentikasi',
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: KiaTheme.inputFillPink,
                          child: const Text(
                            '🤱',
                            style: TextStyle(fontSize: 40),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Halo, Ibu $firstName!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: KiaTheme.textHighContrast,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Semoga sehat selalu hari ini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: KiaTheme.textPrimaryDark,
                          ),
                        ),
                        const Divider(height: 28),
                        _InfoRow(
                          label: 'Nama Pasien',
                          value: user.fullName.toUpperCase(),
                        ),
                        _InfoRow(label: 'Peran KIA', value: user.roleLabel),
                        _InfoRow(label: 'NIK (16 Digit)', value: user.nik),
                        _InfoRow(
                          label: 'Golongan Darah',
                          value: user.bloodType,
                        ),
                        _InfoRow(label: 'No. BPJS', value: user.bpjsNumber),
                        _InfoRow(
                          label: 'Jenis Kelamin Anak',
                          value: user.babyGender.label,
                        ),
                        _InfoRow(
                          label: 'Status Kehamilan',
                          value: '${user.pregnancyWeeks} (HPL: ${user.hplDate})',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Tombol Logout 1-ketukan sesuai spesifikasi S06 & Risk Register R01/R05
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: onLogout,
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: KiaTheme.errorHighContrast,
                      ),
                      label: const Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: KiaTheme.errorHighContrast,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: const BorderSide(
                          color: KiaTheme.errorHighContrast,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            KiaTheme.figmaCornerRadius,
                          ),
                        ),
                      ),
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: KiaTheme.textHighContrast.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: KiaTheme.textHighContrast,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
