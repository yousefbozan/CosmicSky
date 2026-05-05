import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nivovax/data/book_categories.dart';
import 'package:nivovax/screens/categories_screen.dart';
import 'package:nivovax/screens/category_detail_screen.dart';
import 'package:nivovax/screens/profile_screen.dart';
import 'package:nivovax/services/DBHelper.dart';
import 'package:nivovax/services/book_service.dart';
import 'package:nivovax/models/book.dart';
import 'package:shimmer/shimmer.dart';
import 'AddBookscreen.dart';
import 'search_result_screen.dart';
import 'package:nivovax/services/cloud_ai_service.dart';
import 'package:nivovax/controllers/app_controller.dart';
import 'package:provider/provider.dart';
import 'book_detail_screen.dart';
import 'package:nivovax/widgets/empty_state.dart';
import 'package:nivovax/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// AI imports
import 'package:nivovax/screens/ai/ai_chat_screen.dart';
import 'package:nivovax/services/ai/ai_chat_service.dart';
import 'package:nivovax/screens/ai/ai_book_summary_screen.dart';

// =============================================================
// ANA SAYFA (HOME CONTENT)
// =============================================================
class HomeContent extends StatefulWidget {
  const HomeContent({super.key, this.onOpenEndDrawer});

  /// [MainLayout] kabuğundaki çekmeceyi açar.
  final VoidCallback? onOpenEndDrawer;

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final ScrollController _scrollController = ScrollController();
  List<Book> _userBooks = [];
  late Future<Map<String, dynamic>> _featuredFuture;
  late Future<List<dynamic>> _recommendationsFuture;
  late Future<List<Book>> _gutenbergHighlightsFuture;
  final BookService _bookService = BookService();

  Future<List<dynamic>> _loadRecommendations() async {
    final favs = await DBHelper().getUserFavoriteCategories();
    String query = 'yazılım'; // Default
    if (favs.isNotEmpty) {
      query = favs.first;
    }
    return BookService().searchBooks(query);
  }

  Future<Map<String, dynamic>> _loadFeaturedBanner() async {
    final auth = AuthService();
    final uid = auth.currentUid;

    Map<String, dynamic>? fireUser;
    if (uid != null) {
      fireUser = await auth.getUserData(uid);
    }

    // Eğer Firestore'da veri yoksa veya kullanıcı giriş yapmamışsa rastgele bir kullanıcı (veya misafir) gösterelim
    // Gerçek bir uygulamada burada "haftanın seçileni" olan özel bir döküman okunur.

    final s = await DBHelper().getLibrarySummary();
    final followers = fireUser?['stats']?['followers'] as int? ?? 0;

    final fallbackUser = {
      'username': auth.getDisplayName,
      'handle': auth.getDisplayName.toLowerCase().replaceAll(' ', '_'),
      'avatarUrl': null,
    };

    return {
      'user': fireUser ?? fallbackUser,
      'summary': s,
      'followers': followers,
      'isFireUser': fireUser != null,
    };
  }

  // Veritabanından verileri çek
  Future<void> _refreshBooks() async {
    final auth = AuthService();
    final uid = auth.currentUid;

    if (uid != null) {
      final data = await _bookService.fetchUserBooks(uid);
      if (!mounted) return;
      setState(() {
        _userBooks = data;
        _featuredFuture = _loadFeaturedBanner();
        _recommendationsFuture = _loadRecommendations();
      });
    } else {
      if (!mounted) return;
      setState(() {
        _userBooks = [];
        _featuredFuture = _loadFeaturedBanner();
        _recommendationsFuture = _loadRecommendations();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _featuredFuture = _loadFeaturedBanner();
    _recommendationsFuture = _loadRecommendations();
    _gutenbergHighlightsFuture = _bookService.getGutenbergHighlights();
    _refreshBooks();

    // Cihaz içi takip (Local Behavior)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppController>().trackUserAction('home');
        context.read<AppController>().addListener(_handleLocalSuggestions);
      }
    });
  }

  void _handleLocalSuggestions() {
    if (!mounted) return;
    final suggestion = context.read<AppController>().lastSuggestion;
    if (suggestion != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(suggestion),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF10B981),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  void dispose() {
    try {
      context.read<AppController>().removeListener(_handleLocalSuggestions);
    } catch (_) {}
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Auth guard: if not logged in, don't render
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Image.network(
            'https://i.ibb.co/vzS8nN7/dragon-logo.png',
            width: 40,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.menu_book, color: Color(0xFF6366F1)),
          ),
        ),
        title: const Text(
          'NIVOVAX',
          style: TextStyle(
            color: Color(0xFF6366F1),
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.black, size: 30),
            onPressed: widget.onOpenEndDrawer,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // AI Chat Butonu
          FloatingActionButton(
            heroTag: 'ai_chat_fab',
            mini: true,
            onPressed: () {
              final aiChatService = Provider.of<AiChatService>(
                context,
                listen: false,
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AiChatScreen(aiChatService: aiChatService),
                ),
              );
            },
            backgroundColor: const Color(0xFF8B5CF6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.chat, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 10),
          // Add Book Butonu
          FloatingActionButton(
            heroTag: 'home_fab',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddBookScreen()),
              ).then((value) => _refreshBooks());
            },
            backgroundColor: const Color(0xFF6366F1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 30),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshBooks,
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchBar(context),

              // ISTATISTIK PANELI (Gerçek DB'den çekiyor)
              _buildStatCards(),

              _buildYourSpecialBanner(context),

              // YENİ: HİBRİT AI ÖNERİSİ (BULUT)
              _buildHybridAiSection(),

              FutureBuilder<List<dynamic>>(
                future: _recommendationsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(color: Color(0xFF6366F1)),
                            SizedBox(height: 10),
                            Text(
                              "Kitaplar yükleniyor...",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return _buildRecommendationsSection();
                },
              ),

              _buildSectionTitle('Kategoriler'),
              _buildYourCategoryGrid(context),

              const SizedBox(height: 30),

              // Trend Olanlar
              FutureBuilder<List<Book>>(
                future: _gutenbergHighlightsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildGutenbergShimmer();
                  }
                  final books = snapshot.data ?? [];
                  if (books.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return _buildGutenbergHighlightsSection(books);
                },
              ),

              const SizedBox(height: 30),

              _buildTrendingSectionTitle(),
              const SizedBox(height: 15),

              // Kullanıcının Kütüphanesi (Trend Olanlar)
              _buildUserLibrarySection(),

              const SizedBox(height: 30),

              // --- KÜTÜPHANEM (GERÇEK VERİLER) ---
              _buildSectionTitle('Kütüphanemdeki Kitaplar'),

              _userBooks.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _userBooks.length,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemBuilder: (context, index) {
                        final book = _userBooks[index];
                        return _buildBookItemWithDismissible(book);
                      },
                    ),

              const SizedBox(height: 30),

              _buildSectionTitle('Haftanın En Seçkin Profili'),
              _buildFeaturedProfile(),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGETLAR ---

  Widget _buildEmptyState() {
    return const EmptyState(
      icon: Icons.collections_bookmark_rounded,
      title: 'Kütüphaneniz henüz boş.',
      subtitle:
          'Hemen kategorileri keşfet veya bir kitap ara, kütüphaneni doldurmaya başla.',
    );
  }

  Widget _buildBookItemWithDismissible(Book book) {
    return Dismissible(
      key: Key(book.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) async {
        // Firestore'dan silme işlemi
        await FirebaseFirestore.instance
            .collection('books')
            .doc(book.id)
            .delete();
        _refreshBooks();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("${book.kitapAdi} silindi.")));
      },
      child: _BounceWrapper(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookDetailScreen(book: book),
            ),
          ).then((value) => _refreshBooks());
        },
        child: _buildBookListItem(book),
      ),
    );
  }

  Widget _buildStatCards() {
    return FutureBuilder<Map<String, dynamic>>(
      future: DBHelper().getLibrarySummary(),
      builder: (context, snapshot) {
        final stats =
            snapshot.data ?? {'total': 0, 'completed': 0, 'average': 0};
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              _statItem(
                "Kitaplarım",
                stats['total'].toString(),
                Icons.book_rounded,
                const Color(0xFF6366F1),
              ),
              const SizedBox(width: 15),
              _statItem(
                "Bitenler",
                stats['completed'].toString(),
                Icons.check_circle_rounded,
                Colors.green,
              ),
              const SizedBox(width: 15),
              _statItem(
                "Başarı",
                "%${stats['average']}",
                Icons.auto_graph_rounded,
                Colors.orange,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Sana Özel Öneriler'),
        SizedBox(
          height: 220,
          child: FutureBuilder<List<dynamic>>(
            future: _recommendationsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildShimmerRecommendations();
              }
              final data = snapshot.data ?? [];
              if (data.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Şu anda sizin için önerilecek bir içerik bulunmuyor.",
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              final books = data.map((e) => Book.fromJson(e)).toList();

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final book = books[index];
                  return _buildRecommendationCard(book);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationCard(Book book) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => BookDetailScreen(book: book)),
        );
      },
      child: Container(
        width: 130,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: CachedNetworkImage(
                  imageUrl: book.thumbnailUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[100],
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.book, color: Colors.grey),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerRecommendations() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      itemCount: 4,
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          width: 130,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  Widget _buildGutenbergShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Gutenberg Öne Çıkanlar'),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 4,
            itemBuilder: (context, index) => Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                width: 120,
                margin: const EdgeInsets.only(right: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGutenbergHighlightsSection(List<Book> books) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Gutenberg Öne Çıkanlar'),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return _buildGutenbergHighlightCard(book);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGutenbergHighlightCard(Book book) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => BookDetailScreen(book: book)),
        );
      },
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: CachedNetworkImage(
                  imageUrl: book.kapakResmi,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  memCacheHeight: 250,
                  memCacheWidth: 250,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[100],
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.book, color: Colors.grey),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              book.kitapAdi,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            Text(
              book.yazar,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.grey, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserLibrarySection() {
    if (_userBooks.isEmpty) {
      return _buildEmptyLibraryCard();
    }

    final displayBooks = _userBooks.take(10).toList();

    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: displayBooks.length,
        itemBuilder: (context, index) {
          final book = displayBooks[index];
          return _buildUserBookCard(book);
        },
      ),
    );
  }

  Widget _buildEmptyLibraryCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF0F4FF), Color(0xFFE0E7FF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF6366F1).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          const Icon(Icons.explore_rounded, size: 40, color: Color(0xFF6366F1)),
          const SizedBox(height: 12),
          const Text(
            'Henüz kitap eklemedin',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6366F1),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Hadi keşfetmeye başla!',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildUserBookCard(Book book) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => BookDetailScreen(book: book)),
        );
      },
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: CachedNetworkImage(
                  imageUrl: book.kapakResmi,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  memCacheHeight: 250,
                  memCacheWidth: 250,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[100],
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.book, color: Colors.grey),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              book.kitapAdi,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            Text(
              book.yazar,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.grey, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              title,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final TextEditingController searchController = TextEditingController();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        onSubmitted: (value) {
          if (value.isNotEmpty) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SearchResultScreen(query: value),
              ),
            );
          }
        },
        decoration: const InputDecoration(
          hintText: "Kitap, yazar veya tür ara...",
          prefixIcon: Icon(Icons.search, color: Color(0xFF6366F1)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildYourSpecialBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFAD76FF), Color(0xFF8B5CF6), Color(0xFF3B82F6)],
        ),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.4),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: Stack(
          children: [
            Positioned(
              left: -30,
              top: -30,
              child: CircleAvatar(
                radius: 80,
                backgroundColor: Colors.white.withValues(alpha: 0.15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Okumanın sosyal bir\ndeneyime dönüştüğü dünya',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _BounceWrapper(
                    onTap: () => _scrollController.animateTo(
                      800,
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeInOutQuart,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Keşfetmeye Başla',
                        style: TextStyle(
                          color: Color(0xFF4338CA),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookListItem(Book book) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: book.kapakResmi,
              width: 50,
              height: 70,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 50,
                height: 70,
                color: Colors.grey[100],
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                width: 50,
                height: 70,
                color: Colors.grey[200],
                child: const Icon(Icons.book, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.kitapAdi,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  book.yazar,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildFeaturedProfile() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _featuredFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox();
        }
        final bundle = snapshot.data;
        final userData = bundle?['user'] as Map<String, dynamic>?;
        final summary = bundle?['summary'] as Map<String, dynamic>? ?? {};
        final followers = bundle?['followers'] as int? ?? 0;

        final String name = userData?['username'] ?? 'Kitap Kurdu';
        final String handleRaw = userData?['handle'] as String? ?? '';
        final String handle = handleRaw.isEmpty
            ? '@${DBHelper.slugHandle(name)}'
            : (handleRaw.startsWith('@') ? handleRaw : '@$handleRaw');
        final String? avatarUrl = userData?['avatarUrl'] as String?;

        return _BounceWrapper(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          ),
          child: Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBE6),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFFFE58F)),
            ),
            child: Column(
              children: [
                Hero(
                  tag: 'profile_pic',
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(
                      0xFF6366F1,
                    ).withValues(alpha: 0.15),
                    backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                        ? CachedNetworkImageProvider(avatarUrl)
                        : null,
                    child: avatarUrl == null || avatarUrl.isEmpty
                        ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'K',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6366F1),
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(handle, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _readerStat("📚", "${summary['total'] ?? 0}", "Kitap"),
                    _readerStat("👥", "$followers", "Takipçi"),
                    _readerStat("✅", "${summary['completed'] ?? 0}", "Biten"),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _readerStat(String emoji, String value, String label) => Column(
    children: [
      Text(emoji, style: const TextStyle(fontSize: 18)),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
    ],
  );

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(left: 20, top: 20, bottom: 15),
    child: Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    ),
  );

  Widget _buildYourCategoryGrid(BuildContext context) {
    const previewCount = 6;
    final preview = allBookCategories.take(previewCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 1.4,
          ),
          itemCount: preview.length,
          itemBuilder: (context, index) {
            final selectedCategory = preview[index];

            return _BounceWrapper(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CategoryDetailScreen(category: selectedCategory),
                  ),
                );
              },

              child: Container(
                decoration: BoxDecoration(
                  color: selectedCategory.backgroundColor,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Text(
                      selectedCategory.emoji,
                      style: const TextStyle(fontSize: 28),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      selectedCategory.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: selectedCategory.titleColor,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 2),

                    Text(
                      selectedCategory.homeBrowseHint ??
                          selectedCategory.tagline,
                      style: TextStyle(
                        fontSize: 11,
                        color: selectedCategory.titleColor.withValues(
                          alpha: 0.65,
                        ),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CategoriesScreen(),
                ),
              );
            },
            icon: const Icon(Icons.grid_view_rounded, color: Color(0xFF6366F1)),
            label: Text(
              'Tüm kategoriler (${allBookCategories.length})',
              style: const TextStyle(
                color: Color(0xFF6366F1),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrendingSectionTitle() => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      children: [
        Icon(Icons.trending_up, color: Color(0xFF6366F1)),
        SizedBox(width: 10),
        Text(
          'Trend Olanlar',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );

  void _navigateToBookDetail(String bookId, Map<String, dynamic> bookData) {
    final book = Book(
      id: bookId,
      kitapAdi: bookData['kitapAdi'] ?? '',
      yazar: bookData['yazar'] ?? '',
      coverUrl: bookData['kapakResmi'] ?? '',
      icerik: bookData['icerik'] ?? '',
      tamIcerik: bookData['tamIcerik'] ?? '',
      kategori: bookData['kategori'] ?? '',
      sayfaSayisi: bookData['sayfaSayisi'] ?? 0,
      sayfalar: List<String>.from(bookData['sayfalar'] ?? []),
      onizlemeLinki: bookData['onizlemeLinki'] ?? '',
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BookDetailScreen(book: book)),
    );
  }

  Widget _buildHybridAiSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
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
              const Text(
                'Nivovax AI Önerisi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: CloudAiService().fetchRecommendations(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: CircularProgressIndicator(
                      color: Colors.white70,
                      strokeWidth: 2,
                    ),
                  ),
                );
              }

              final recommendations = snapshot.data ?? [];

              if (recommendations.isEmpty) {
                return const Text(
                  "Öneriler şu an hazırlanamadı.",
                  style: TextStyle(color: Colors.white70),
                );
              }

              return Column(
                children: recommendations.map((rec) {
                  return GestureDetector(
                    onTap: () async {
                      // Uygulamada bu kitap var mı kontrol et
                      final BookService bookService = BookService();
                      final results = await bookService.searchBooks(rec['title'] ?? '');
                      Book? existing;
                      if (results.isNotEmpty) {
                        existing = Book.fromJson(results.first);
                      }

                      if (mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AiBookSummaryScreen(
                              title: rec['title'] ?? '',
                              author: rec['author'] ?? '',
                              existingBook: existing,
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.book, color: Colors.white70, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rec['title'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  rec['reason'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white70,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BounceWrapper extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _BounceWrapper({required this.child, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: child);
  }
}
