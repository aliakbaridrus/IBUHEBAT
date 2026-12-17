import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/kia_theme.dart';

/// Layar pembuka (Splash Screen) IBUHEBAT bertema Pastel Maternal sesuai palet Figma (#FFF5F5).
class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;
  final Duration displayDuration;

  const SplashScreen({
    super.key,
    required this.onFinished,
    this.displayDuration = const Duration(milliseconds: 1400),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  Timer? _timer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );
    _animController.forward();

    _timer = Timer(widget.displayDuration, _finish);
  }

  void _finish() {
    if (_completed || !mounted) return;
    _completed = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KiaTheme.scaffoldBgFigma,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: KiaTheme.inputFillPink,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: KiaTheme.pregnancyCardPink,
                          width: 3,
                        ),
                        boxShadow: KiaTheme.softCardShadow,
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        size: 56,
                        color: KiaTheme.actionHighContrastTeal,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'IBUHEBAT',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                        color: KiaTheme.textHighContrast,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'KIA DIGITAL • P4K & Buku Kesehatan Ibu-Anak',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: KiaTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: 140,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: const LinearProgressIndicator(
                          minHeight: 6,
                          backgroundColor: KiaTheme.toggleTrackBeige,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            KiaTheme.actionHighContrastTeal,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      key: const Key('splash_continue_button'),
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        foregroundColor: KiaTheme.actionHighContrastTeal,
                      ),
                      child: const Text(
                        'Masuk Sekarang',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
