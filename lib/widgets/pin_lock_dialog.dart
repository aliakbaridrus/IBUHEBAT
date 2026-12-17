import 'package:flutter/material.dart';
import '../theme/kia_theme.dart';

/// Layar kunci PIN 6-Digit (App Lock) dengan keypad numerik WCAG 2.1 AA (>= 48x48 dp).
/// Melindungi akses Kartu BPJS Digital & Mode Pin View Loket saat kunci aktif.
class PinLockDialog extends StatefulWidget {
  final bool Function(String pin) onVerifyPin;
  final String? hintPin;

  const PinLockDialog({
    super.key,
    required this.onVerifyPin,
    this.hintPin,
  });

  @override
  State<PinLockDialog> createState() => _PinLockDialogState();
}

class _PinLockDialogState extends State<PinLockDialog> {
  String _enteredPin = '';
  String? _errorMessage;

  void _appendDigit(String digit) {
    if (_enteredPin.length >= 6) return;
    setState(() {
      _enteredPin += digit;
      _errorMessage = null;
    });

    if (_enteredPin.length == 6) {
      final ok = widget.onVerifyPin(_enteredPin);
      if (ok) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _errorMessage = 'PIN 6 digit salah. Silakan coba lagi.';
          _enteredPin = '';
        });
      }
    }
  }

  void _backspace() {
    if (_enteredPin.isEmpty) return;
    setState(() {
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: KiaTheme.scaffoldBgFigma,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.lock_rounded,
                        color: KiaTheme.actionHighContrastTeal,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Kunci PIN App Lock',
                        style: TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w900,
                          color: KiaTheme.textHighContrast,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                widget.hintPin != null
                    ? 'Masukkan 6 digit PIN keamanan Ibu (Default simulasi: ${widget.hintPin}).'
                    : 'Masukkan 6 digit PIN keamanan Ibu untuk membuka data sensitif.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: KiaTheme.textMuted,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (idx) {
                  final filled = idx < _enteredPin.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    margin: const EdgeInsets.symmetric(horizontal: 7),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled
                          ? KiaTheme.actionHighContrastTeal
                          : Colors.white,
                      border: Border.all(
                        color: _errorMessage != null
                            ? KiaTheme.errorHighContrast
                            : KiaTheme.actionHighContrastTeal,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: KiaTheme.errorHighContrast,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              _buildKeyRow(['1', '2', '3']),
              const SizedBox(height: 10),
              _buildKeyRow(['4', '5', '6']),
              const SizedBox(height: 10),
              _buildKeyRow(['7', '8', '9']),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 68, height: 52),
                  const SizedBox(width: 14),
                  _buildDigitButton('0'),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 68,
                    height: 52,
                    child: OutlinedButton(
                      key: const Key('pin_key_backspace'),
                      onPressed: _backspace,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: KiaTheme.textHighContrast,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: KiaTheme.toggleTrackBeige),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Icon(Icons.backspace_outlined, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeyRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildDigitButton(digits[0]),
        const SizedBox(width: 14),
        _buildDigitButton(digits[1]),
        const SizedBox(width: 14),
        _buildDigitButton(digits[2]),
      ],
    );
  }

  Widget _buildDigitButton(String digit) {
    return SizedBox(
      width: 68,
      height: 52,
      child: ElevatedButton(
        key: Key('pin_key_$digit'),
        onPressed: () => _appendDigit(digit),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: KiaTheme.textHighContrast,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          digit,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
