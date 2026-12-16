import 'package:flutter/material.dart';
import '../theme/kia_theme.dart';

/// Komponen QR Code Offline pure-Flutter (tanpa paket eksternal)
/// untuk Mode Pin View Loket (S06) dan verifikasi Kode Booking saat klinik luring (S03).
class OfflineQrCard extends StatelessWidget {
  final String title;
  final String codeLabel;
  final String payload;
  final String syncedAtLabel;
  final double qrSize;

  const OfflineQrCard({
    super.key,
    required this.title,
    required this.codeLabel,
    required this.payload,
    required this.syncedAtLabel,
    this.qrSize = 148,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
        border: Border.all(
          color: KiaTheme.actionHighContrastTeal.withValues(alpha: 0.25),
          width: 1.2,
        ),
        boxShadow: KiaTheme.softCardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.qr_code_2_rounded,
                size: 18,
                color: KiaTheme.actionHighContrastTeal,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: KiaTheme.textHighContrast,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: KiaTheme.toggleTrackBeige, width: 1.5),
            ),
            child: CustomPaint(
              size: Size.square(qrSize),
              painter: _DeterministicQrPainter(payload: payload),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: KiaTheme.softCreamBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              codeLabel,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
                color: KiaTheme.textHighContrast,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tersimpan Luring • Sinkron: $syncedAtLabel',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: KiaTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Painter matriks 21x21 deterministik berbasis payload JSON Offline QR.
class _DeterministicQrPainter extends CustomPainter {
  final String payload;

  const _DeterministicQrPainter({required this.payload});

  @override
  void paint(Canvas canvas, Size size) {
    const int gridCount = 21;
    final double cell = size.width / gridCount;
    final Paint darkPaint = Paint()..color = KiaTheme.textHighContrast;
    final Paint accentPaint = Paint()..color = KiaTheme.actionHighContrastTeal;

    void drawFinder(int originRow, int originCol) {
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 7; c++) {
          final isOuterBorder = r == 0 || r == 6 || c == 0 || c == 6;
          final isInnerSquare = r >= 2 && r <= 4 && c >= 2 && c <= 4;
          if (isOuterBorder || isInnerSquare) {
            canvas.drawRect(
              Rect.fromLTWH(
                (originCol + c) * cell,
                (originRow + r) * cell,
                cell,
                cell,
              ),
              isInnerSquare ? accentPaint : darkPaint,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, gridCount - 7);
    drawFinder(gridCount - 7, 0);

    int hash = 2166136261;
    for (final unit in payload.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7FFFFFFF;
    }

    for (int r = 0; r < gridCount; r++) {
      for (int c = 0; c < gridCount; c++) {
        final inTopLeft = r < 8 && c < 8;
        final inTopRight = r < 8 && c >= gridCount - 8;
        final inBottomLeft = r >= gridCount - 8 && c < 8;
        if (inTopLeft || inTopRight || inBottomLeft) continue;

        final isTiming = r == 6 || c == 6;
        final bool filled = isTiming
            ? (r + c).isEven
            : (((hash >> ((r * 5 + c * 3) % 24)) ^ (r * 13 + c * 7)) & 1) == 1;

        if (filled) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell * 0.96, cell * 0.96),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DeterministicQrPainter oldDelegate) =>
      oldDelegate.payload != payload;
}
