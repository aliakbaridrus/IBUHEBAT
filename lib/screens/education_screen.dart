import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../services/kia_state_controller.dart';
import '../theme/kia_theme.dart';
import '../widgets/education_article_card.dart';
import '../widgets/education_detail_sheet.dart';

/// Layar S05: Edukasi dan Tips Terverifikasi Offline
/// Sesuai Frame `Android Compact - 2` pada Figma:
/// - Judul "Edukasi dan Tips"
/// - Pencarian & filter kategori luring (Semua, Kehamilan, Persiapan P4K, MPASI & Anak, Tersimpan)
/// - Kartu putih `r=20` ber-thumbnail krem `#F0EBE3` untuk Nutrisi Trimester 3, Checklist Tas Bersalin, & Resep MPASI
class EducationScreen extends StatefulWidget {
  final KiaStateController controller;

  const EducationScreen({super.key, required this.controller});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  static const List<String> _filters = [
    'Semua',
    'Kehamilan',
    'Persiapan P4K',
    'MPASI & Anak',
    'Tersimpan',
  ];

  String _activeFilter = 'Semua';
  String _searchQuery = '';

  void _openArticle(EducationArticle article) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EducationDetailSheet(
        article: article,
        controller: widget.controller,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final query = _searchQuery.trim().toLowerCase();

    final filteredArticles = ctrl.articles.where((article) {
      final matchesFilter = switch (_activeFilter) {
        'Semua' => true,
        'Tersimpan' => ctrl.isArticleBookmarked(article.id),
        _ => article.filterGroup == _activeFilter,
      };
      final matchesQuery = query.isEmpty ||
          article.title.toLowerCase().contains(query) ||
          article.subtitle.toLowerCase().contains(query) ||
          article.categoryTag.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edukasi dan Tips',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: KiaTheme.textHighContrast,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.offline_bolt_rounded,
                      size: 14,
                      color: KiaTheme.actionHighContrastTeal,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Siap Offline',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: KiaTheme.actionHighContrastTeal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Pencarian artikel luring
          TextField(
            key: const Key('education_search_field'),
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Cari nutrisi, tas bersalin, atau MPASI...',
              hintStyle: const TextStyle(
                fontSize: 13.5,
                color: KiaTheme.textMuted,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: KiaTheme.actionHighContrastTeal,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((filter) {
                final selected = _activeFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    key: Key('edu_filter_$filter'),
                    label: Text(
                      filter,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : KiaTheme.textHighContrast,
                      ),
                    ),
                    selected: selected,
                    selectedColor: KiaTheme.actionHighContrastTeal,
                    backgroundColor: Colors.white,
                    onSelected: (_) => setState(() => _activeFilter = filter),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          if (filteredArticles.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    size: 40,
                    color: KiaTheme.textMuted,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Artikel tidak ditemukan pada filter saat ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: KiaTheme.textMuted,
                    ),
                  ),
                ],
              ),
            )
          else
            ...filteredArticles.map(
              (article) => EducationArticleCard(
                article: article,
                isBookmarked: ctrl.isArticleBookmarked(article.id),
                onTap: () => _openArticle(article),
                onToggleBookmark: () => ctrl.toggleArticleBookmark(article.id),
              ),
            ),
        ],
      ),
    );
  }
}
