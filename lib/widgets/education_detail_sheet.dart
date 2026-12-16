import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';

/// Lembar baca artikel edukasi offline (S05) lengkap dengan badge verifikasi klinis
/// serta Checklist Tas Bersalin P4K interaktif.
class EducationDetailSheet extends StatelessWidget {
  final EducationArticle article;
  final KiaStateController controller;

  const EducationDetailSheet({
    super.key,
    required this.article,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final isBookmarked = controller.isArticleBookmarked(article.id);
        final hasChecklist = article.interactiveChecklist.isNotEmpty;
        final checkedTotal = article.interactiveChecklist
            .where(controller.isBirthBagItemChecked)
            .length;
        final progress = hasChecklist
            ? checkedTotal / article.interactiveChecklist.length
            : 0.0;

        return Container(
          decoration: const BoxDecoration(
            color: KiaTheme.appBgLight,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: KiaTheme.pillSurfaceNeutral,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            article.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: KiaTheme.textHighContrast,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            article.subtitle,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: KiaTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          controller.toggleArticleBookmark(article.id),
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: KiaTheme.actionHighContrastTeal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _MetaBadge(
                      icon: Icons.verified_user_rounded,
                      text: article.verifiedBy,
                    ),
                    _MetaBadge(
                      icon: Icons.offline_pin_rounded,
                      text: article.readDuration,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      KiaTheme.cardCornerRadius,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Panduan Utama:',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: KiaTheme.textHighContrast,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...article.bulletPoints.asMap().entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: KiaTheme.inputFillPink,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${entry.key + 1}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                    color: KiaTheme.textHighContrast,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    height: 1.45,
                                    color: KiaTheme.textHighContrast,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                if (hasChecklist) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: KiaTheme.softCreamBg,
                      borderRadius: BorderRadius.circular(
                        KiaTheme.cardCornerRadius,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Checklist Persiapan P4K',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: KiaTheme.textHighContrast,
                              ),
                            ),
                            Text(
                              '$checkedTotal/${article.interactiveChecklist.length} Siap',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                color: KiaTheme.actionHighContrastTeal,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: Colors.white,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              KiaTheme.actionHighContrastTeal,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...article.interactiveChecklist.map((item) {
                          final checked = controller.isBirthBagItemChecked(
                            item,
                          );
                          return Material(
                            type: MaterialType.transparency,
                            child: CheckboxListTile(
                              key: Key('bag_check_${item.hashCode}'),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              activeColor: KiaTheme.actionHighContrastTeal,
                              value: checked,
                              onChanged: (_) =>
                                  controller.toggleBirthBagItem(item),
                              title: Text(
                                item,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: KiaTheme.textHighContrast,
                                  decoration: checked
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KiaTheme.actionHighContrastTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Selesai Membaca',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetaBadge extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaBadge({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: KiaTheme.toggleTrackBeige),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: KiaTheme.actionHighContrastTeal),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: KiaTheme.textHighContrast,
            ),
          ),
        ],
      ),
    );
  }
}
