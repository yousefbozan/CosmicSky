import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../widgets/book_card.dart';
import 'book_detail_screen.dart';
import '../widgets/empty_state.dart';
import '../models/book.dart';
import '../services/auth_service.dart';
import '../services/book_service.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    this.onOpenEndDrawer,
    this.onNavigateToExplore,
  });

  final VoidCallback? onOpenEndDrawer;
  final VoidCallback? onNavigateToExplore;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final AuthService _authService = AuthService();
  final BookService _bookService = BookService();
  List<Book> _userBooks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserLibrary();
  }

  Future<void> _fetchUserLibrary() async {
    final uid = _authService.currentUid;
    if (uid == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      final books = await _bookService.fetchUserLibrary(uid);
      if (mounted) {
        setState(() {
          _userBooks = books;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Kütüphane çekme hatası: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _removeBook(String bookId) async {
    final uid = _authService.currentUid;
    if (uid == null) return;

    try {
      final success = await _bookService.removeFromUserLibrary(uid, bookId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kitap kütüphaneden çıkarıldı.'),
            backgroundColor: Colors.orange,
          ),
        );
        _fetchUserLibrary(); // Refresh the list
      }
    } catch (e) {
      debugPrint("Kitap çıkarma hatası: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _authService.currentUid;

    if (uid == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Row(
            children: [
              Icon(
                Icons.collections_bookmark_rounded,
                color: Color(0xFF6366F1),
              ),
              SizedBox(width: 10),
              Text(
                'Kütüphanem',
                style: TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Text(
              'Kütüphanenizi görüntülemek için giriş yapmalısın.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.collections_bookmark_rounded, color: Color(0xFF6366F1)),
            SizedBox(width: 10),
            Text(
              'Kütüphanem',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.black87),
            onPressed: () {
              // Arama mantığı buraya gelecek
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.menu_rounded,
              color: Colors.black87,
              size: 28,
            ),
            onPressed: widget.onOpenEndDrawer,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : _userBooks.isEmpty
          ? EmptyState(
              icon: Icons.collections_bookmark_rounded,
              title: 'Kütüphaneniz boş.',
              subtitle:
                  'Hadi en sevdiğin kitapları ekleyerek okuma serüvenine başla.',
              actionLabel: 'Keşfet',
              onAction: widget.onNavigateToExplore,
            )
          : RefreshIndicator(
              onRefresh: _fetchUserLibrary,
              color: const Color(0xFF6366F1),
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.68,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: _userBooks.length,
                itemBuilder: (context, index) {
                  final book = _userBooks[index];

                  return Stack(
                    children: [
                      BookCard(
                        title: book.kitapAdi,
                        author: book.yazar,
                        coverUrl: book.kapakResmi,
                        progress: 0.0,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  BookDetailScreen(book: book),
                            ),
                          );
                        },
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            color: Colors.red,
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Kitabı Çıkar'),
                                  content: Text(
                                    '${book.kitapAdi} kitabını kütüphaneden çıkarmak istediğinizden emin misiniz?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('İptal'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _removeBook(book.id);
                                      },
                                      child: const Text(
                                        'Çıkar',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
      floatingActionButton: null,
    );
  }
}
