import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../theme/kia_theme.dart';

/// Kartu artikel edukasi bergaya Figma Frame `Android Compact - 2` (S05):
/// - Kartu putih `r=20` dengan bayangan lembut
/// - Thumbnail kotak krem kiri (`#F0EBE3`, `r=25`) dengan ikon vektor tematik
/// - Judul tebal, ringkasan, badge offline terverifikasi, dan tombol bookmark
class EducationArticleCard extends StatelessWidget {
  final EducationArticle article;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  const EducationArticleCard({
    super.key,
    required this.article,
    required this.isBookmarked,
    required this.onTap,
    required this.onToggleBookmark,
  });

  (IconData icon, Color iconColor) get _visualStyle {
    return switch (article.iconKind) {
      EducationIconKind.nutrition => (
        Icons.eco_rounded,
        const Color(0xFF4F772D),
      ),
      EducationIconKind.birthBag => (
        Icons.luggage_rounded,
        KiaTheme.errorHighContrast,
      ),
      EducationIconKind.mpasi => (
        Icons.rice_bowl_rounded,
        KiaTheme.actionHighContrastTeal,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (icon, iconColor) = _visualStyle;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
        boxShadow: KiaTheme.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('edu_card_${article.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Thumbnail krem #F0EBE3 r=25 persis Figma Rectangle 11/13/15
                Container(
                  width: 92,
                  height: 88,
                  decoration: BoxDecoration(
                    color: KiaTheme.educationThumbCream,
                    borderRadius: BorderRadius.circular(
                      KiaTheme.heroCardRadius,
                    ),
                  ),
                  child: Icon(icon, size: 42, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              article.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: KiaTheme.textHighContrast,
                                height: 1.25,
                              ),
                            ),
                          ),
                          InkWell(
                            key: Key('bookmark_btn_${article.id}'),
                            onTap: onToggleBookmark,
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 22,
                                color: isBookmarked
                                    ? KiaTheme.actionHighContrastTeal
                                    : KiaTheme.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        article.subtitle,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: KiaTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.offline_pin_rounded,
                            size: 14,
                            color: KiaTheme.actionHighContrastTeal,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              article.categoryTag,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: KiaTheme.actionHighContrastTeal,
                              ),
                            ),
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
    );
  }
}
