import 'package:flutter/material.dart';
import 'models/auth_model.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/kia_theme.dart';

void main() {
  runApp(const IbuHebatApp(enableSplash: true));
}

class IbuHebatApp extends StatelessWidget {
  final bool enableSplash;

  const IbuHebatApp({super.key, this.enableSplash = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IBUHEBAT — KIA Digital',
      debugShowCheckedModeBanner: false,
      theme: KiaTheme.lightTheme,
      home: AuthFlowShell(enableSplash: enableSplash),
    );
  }
}

/// Pengelola sesi Splash -> Autentikasi S01 (Login) <-> S01b (Buat Akun) -> MainShellScreen (S02–S06).
class AuthFlowShell extends StatefulWidget {
  final bool enableSplash;

  const AuthFlowShell({super.key, this.enableSplash = false});

  @override
  State<AuthFlowShell> createState() => _AuthFlowShellState();
}

class _AuthFlowShellState extends State<AuthFlowShell> {
  final List<KiaUserProfile> _registeredUsers = [
    KiaUserProfile.dummyZahra,
  ];

  late bool _showSplash;
  KiaUserProfile? _activeUser;
  bool _showRegisterScreen = false;
  bool _isOfflineMode = false;

  String _draftRegisterName = '';
  String _draftRegisterNik = '';
  BabyGenderOption? _draftRegisterGender = BabyGenderOption.belumTahu;

  @override
  void initState() {
    super.initState();
    _showSplash = widget.enableSplash;
  }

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
    if (_showSplash) {
      return SplashScreen(
        onFinished: () {
          if (mounted) {
            setState(() => _showSplash = false);
          }
        },
      );
    }

    if (_activeUser != null) {
      return MainShellScreen(
        user: _activeUser!,
        initialOfflineMode: _isOfflineMode,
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
