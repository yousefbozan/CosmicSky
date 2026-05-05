import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nivovax/data/book_categories.dart';
import '../services/book_service.dart';
import '../models/book.dart';
import '../screens/book_detail_screen.dart';
import '../screens/AddBookScreen.dart';
import '../l10n/app_localizations.dart';

class CategoryDetailScreen extends StatefulWidget {
  const CategoryDetailScreen({super.key, required this.category});

  final BookCategory category;

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  late Future<Map<String, List<dynamic>>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<Map<String, List<dynamic>>> _loadData() async {
    final service = BookService();
    // 1. Firestore'dan kitapları çek (Kullanıcıların ekledikleri)
    final firestoreBooks = await service.getBooksByCategoryFromFirestore(
      widget.category.id,
    );

    // 2. API bağlantısı kesildi - boş liste döndür
    final apiBooks = [];

    return {'firestore': firestoreBooks, 'api': apiBooks};
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Text(
          widget.category.title,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<Map<String, List<dynamic>>>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF6366F1)),
            );
          }

          final data = snapshot.data ?? {'firestore': [], 'api': []};
          final firestoreBooks = data['firestore']!;
          final apiBooks = data['api']!;

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 30),
            itemCount: _calculateItemCount(firestoreBooks, apiBooks),
            itemBuilder: (context, index) {
              // Banner
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: _buildCategoryBanner(),
                );
              }

              // AI Analysis Section
              if (index == 1) {
                return _buildAiAnalysisSection();
              }

              // Section header for Firestore books
              if (firestoreBooks.isNotEmpty && index == 2) {
                return _buildSectionHeader(
                  l10n?.translate('Koleksiyondaki Kitaplar') ??
                      'Koleksiyondaki Kitaplar',
                );
              }

              // Firestore books
              if (firestoreBooks.isNotEmpty) {
                final bookIndex = index - 3;
                if (bookIndex < firestoreBooks.length) {
                  return _buildBookCard(context, firestoreBooks[bookIndex]);
                }
              }

              // Empty state
              if (firestoreBooks.isEmpty && apiBooks.isEmpty) {
                return _buildEmptyState(l10n);
              }

              // Section header for API books
              if (apiBooks.isNotEmpty) {
                final firestoreOffset = firestoreBooks.isNotEmpty
                    ? 3 + firestoreBooks.length
                    : 3;
                if (index == firestoreOffset) {
                  return _buildSectionHeader(
                    l10n?.translate('popular_suggestions') ??
                        'Popüler Öneriler',
                  );
                }

                // API books
                final apiIndex = index - firestoreOffset - 1;
                if (apiIndex < apiBooks.length) {
                  return _buildBookCard(
                    context,
                    Book.fromGoogleBooks(apiBooks[apiIndex]),
                  );
                }
              }

              // Add first book prompt
              if (firestoreBooks.isEmpty) {
                return _buildAddFirstBookPrompt(l10n);
              }

              return const SizedBox.shrink();
            },
          );
        },
      ),
    );
  }

  int _calculateItemCount(List firestoreBooks, List apiBooks) {
    int count = 2; // Banner + AI Analysis

    if (firestoreBooks.isNotEmpty) {
      count += 1; // Section header
      count += firestoreBooks.length; // Books
    }

    if (firestoreBooks.isEmpty && apiBooks.isEmpty) {
      count += 1; // Empty state
    } else if (apiBooks.isNotEmpty) {
      count += 1; // Section header
      count += apiBooks.length; // Books
    }

    if (firestoreBooks.isEmpty) {
      count += 1; // Add first book prompt
    }

    return count;
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations? l10n) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Icon(
          Icons.auto_stories_rounded,
          size: 100,
          color: Colors.grey.shade300,
        ),
        const SizedBox(height: 20),
        Text(
          l10n?.translate('no_books_found') ?? 'Bu kategori henüz boş.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildAddFirstBookPrompt(AppLocalizations? l10n) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF6366F1).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF6366F1).withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Text(
            l10n?.translate('first_to_add') ??
                'Bu kategoriye ilk kitabı sen eklemek ister misin?',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddBookScreen()),
              ).then(
                (_) => setState(() {
                  _dataFuture = _loadData();
                }),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n?.translate('add_now') ?? 'Hemen Ekle'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBanner() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: widget.category.backgroundColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.category.emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            widget.category.title,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: widget.category.titleColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.category.tagline,
            style: TextStyle(
              fontSize: 15,
              color: widget.category.titleColor.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiAnalysisSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4F46E5).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nivovax AI Analizi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${widget.category.title} kategorisinin özeti',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildAiCategoryInsight(),
        ],
      ),
    );
  }

  Widget _buildAiCategoryInsight() {
    final insights = {
      'roman': 'Roman kategorisinde, hayal gücü ve emosyonal bağlantı merkezdedir. Hikaye anlatıcılığı ve karakter gelişimi, bu türde derinlik ve anlam taşır.',
      'bilim_kurgu': 'Bilim Kurgu, geleceğin imkanlarını keşfettirir. Teknoloji ve insanlık hakkında sorular sorar, düşündürür ve eğlendirir.',
      'felsefe': 'Felsefe, hayatın en derin sorularını çözmek için yolda. Düşünce, anlam ve varoluş hakkında öğrenmek için okumak.',
      'tarih': 'Tarih, geçmişten ders almamız sağlar. Her devlet, her dönem, kültür ve insanlar hakkında zengin bilgiler içerir.',
      'yazilim': 'Yazılım kategorisinde, kod, tasarım ve teknoloji mimarisi yer alır. Geliştiriciler için vazgeçilmez bilgi kaynağı.',
      'psikoloji': 'Psikoloji, insan zihnini anlamaya yardımcı olur. Davranış, düşünce ve duygular hakkında bilimsel içgörüler sunar.',
      'mitoloji': 'Mitoloji, farklı kültürlerin efsanelerini ve tanrılarını anlatır. Sembolizm ve eski hikayelerle dolu bir dünyadır.',
      'polisiye': 'Polisiye, gizem çözmek ve suçu çözmek heyecanıdır. Suspans ve mantık, okuyucuyu sonuna kadar tutacak güçlü yapı.',
      'ekonomi': 'Ekonomi, para, pazar ve toplum hakkında anlayış getirir. Finansal karar almak için gerekli bilgiler sağlar.',
      'siir': 'Şiir, duyguların en güzel ifadesidir. Kelimeler, ritmler ve anlamlar bir araya gelip sanat eseri meydana getirir.',
      'biyografi': 'Biyografi, gerçek hayat hikayelerini anlatır. Başarılar, zorluklar ve ilham verici insanların yolculuğu.',
      'sanat': 'Sanat kategorisinde, estetik ve yaratıcılık birleşir. Renk, biçim ve ifade sanatçılarından öğrenmek.',
      'saglik': 'Sağlık, fiziksel ve mental wellness hakkındadır. Yaşamı uzatmak ve daha kaliteli yaşamak için bilgi.',
    };

    final insight = insights[widget.category.id] ?? 'Bu kategoriyi keşfetmeye başla ve özel kitaplar bulunur.';

    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              insight,
              style: const TextStyle(
                color: Color(0xFF7C3AED),
                fontSize: 14,
              ),
            ),
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.white,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                insight,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.5,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.touch_app,
              color: Colors.white,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookCard(BuildContext context, Book book) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => BookDetailScreen(book: book)),
        ),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: book.thumbnailUrl,
            width: 60,
            height: 90,
            fit: BoxFit.cover,
            memCacheHeight: 250,
            memCacheWidth: 250,
            placeholder: (context, url) =>
                Container(width: 60, color: Colors.grey[100]),
            errorWidget: (context, url, error) => Container(
              width: 60,
              color: Colors.grey[200],
              child: const Icon(Icons.book, color: Colors.grey),
            ),
          ),
        ),
        title: Text(
          book.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          book.author,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}
