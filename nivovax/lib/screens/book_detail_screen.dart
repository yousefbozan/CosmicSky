import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import '../models/book.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/book_service.dart';
import 'reader_view_screen.dart';
import 'book_reader_screen.dart';
import 'ai/ai_book_summary_screen.dart';

class CommentModel {
  final String userName;
  final String userAvatar;
  final String date;
  final String comment;
  int likes;

  CommentModel({
    required this.userName,
    required this.userAvatar,
    required this.date,
    required this.comment,
    this.likes = 0,
  });
}

class BookDetailScreen extends StatefulWidget {
  final Book book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final AuthService _authService = AuthService();
  List<CommentModel> comments = [];
  bool isLoading = true;
  bool isContentLoading = false;
  bool isInLibrary = false;
  bool isLibraryOperationLoading = false;

  @override
  void initState() {
    super.initState();
    getCommentsFromApi();
    checkIfBookInLibrary();
  }

  // Kitabın kullanıcının kütüphanesinde olup olmadığını kontrol eder
  Future<void> checkIfBookInLibrary() async {
    final uid = _authService.currentUid;
    if (uid == null) return;

    try {
      final BookService bookService = BookService();
      final inLibrary = await bookService.isBookInUserLibrary(
        uid,
        widget.book.id,
      );
      if (mounted) {
        setState(() {
          isInLibrary = inLibrary;
        });
      }
    } catch (e) {
      debugPrint("Kütüphane kontrol hatası: $e");
    }
  }

  // Kitabı kütüphaneye ekler
  Future<void> addToLibrary() async {
    final uid = _authService.currentUid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kütüphane oluşturmak için giriş yapmalısın'),
          backgroundColor: Color(0xFF6366F1),
        ),
      );
      return;
    }

    setState(() {
      isLibraryOperationLoading = true;
    });

    try {
      final BookService bookService = BookService();
      final success = await bookService.addToUserLibrary(uid, widget.book);

      if (success && mounted) {
        setState(() {
          isInLibrary = true;
          isLibraryOperationLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.book.kitapAdi} kütüphanenize eklendi.'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        setState(() {
          isLibraryOperationLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kütüphaneye eklenirken bir hata oluştu.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLibraryOperationLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
      debugPrint("Kütüphaneye ekleme hatası: $e");
    }
  }

  // Kitabı kütüphaneden çıkarır
  Future<void> removeFromLibrary() async {
    final uid = _authService.currentUid;
    if (uid == null) return;

    setState(() {
      isLibraryOperationLoading = true;
    });

    try {
      final BookService bookService = BookService();
      final success = await bookService.removeFromUserLibrary(
        uid,
        widget.book.id,
      );

      if (success && mounted) {
        setState(() {
          isInLibrary = false;
          isLibraryOperationLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.book.kitapAdi} kütüphaneden çıkarıldı.'),
            backgroundColor: Colors.orange,
          ),
        );
      } else if (!success && mounted) {
        setState(() {
          isLibraryOperationLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kütüphaneden çıkarılırken bir hata oluştu.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLibraryOperationLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
      debugPrint("Kütüphaneden çıkarma hatası: $e");
    }
  }

  // MongoDB'den yorumları çeken fonksiyon
  // MongoDB'den yorumları çeken fonksiyon
  Future<void> getCommentsFromApi() async {
    try {
      // widget.book.id değerinin tanımlı olduğundan emin olun
      final apiComments = await ApiService.getComments(
        widget.book.id.toString(),
      );

      if (mounted) {
        setState(() {
          comments = apiComments.map((c) {
            return CommentModel(
              // MongoDB'den gelen alan adlarının (userName, comment)
              // backend'dekiyle aynı olduğundan emin olun
              userName: c['userName']?.toString() ?? "Anonim",
              userAvatar: 'https://i.pravatar.cc/150?img=5',
              date: "Yeni",
              comment: c['comment']?.toString() ?? "",
            );
          }).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
      }
      debugPrint("Yorumlar çekilemedi: $e");
    }
  }

  // Tam kitap içeriğini Firestore'dan çeker
  Future<void> _fetchFullBookContent() async {
    setState(() {
      isContentLoading = true;
    });

    try {
      final BookService bookService = BookService();
      final fullBook = await bookService.getEBookById(widget.book.id);

      if (fullBook != null && mounted) {
        // İçerik varsa okuma ekranına git
        if (fullBook.tamIcerik.isNotEmpty ||
            fullBook.sayfalar.isNotEmpty ||
            fullBook.icerik.isNotEmpty) {
          if (mounted) {
            setState(() {
              isContentLoading = false;
            });
            _navigateToReader(fullBook);
          }
        } else {
          if (mounted) {
            setState(() {
              isContentLoading = false;
            });
          }
        }
      } else {
        if (mounted) {
          setState(() {
            isContentLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('İçerik yüklenirken bir hata oluştu.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isContentLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
      debugPrint("İçerik çekme hatası: $e");
    }
  }

  // Gutenberg'den içerik çeker
  Future<void> _fetchGutenbergContent(String gutenbergId) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://www.gutenberg.org/files/$gutenbergId/$gutenbergId-0.txt',
        ),
      );

      if (response.statusCode == 200 && mounted) {
        String content = response.body;
        // Temizlik: metadata kaldır
        final startIndex = content.indexOf(
          '*** START OF THIS PROJECT GUTENBERG EBOOK',
        );
        final endIndex = content.indexOf(
          '*** END OF THIS PROJECT GUTENBERG EBOOK',
        );

        if (startIndex != -1 && endIndex != -1) {
          content = content.substring(startIndex, endIndex);
        }

        // Okuma ekranına git
        _navigateToReaderWithContent(content);
      } else {
        if (mounted) {
          setState(() {
            isContentLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gutenberg içeriği yüklenemedi.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isContentLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gutenberg hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      debugPrint("Gutenberg içerik çekme hatası: $e");
    }
  }

  void _navigateToReader(Book book) {
    if (book.tamIcerik.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              BookReaderScreen(title: book.kitapAdi, content: book.tamIcerik),
        ),
      );
    } else if (book.icerik.isNotEmpty) {
      // icerik alanını kullan (BookContentFiller ile doldurulan)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              BookReaderScreen(title: book.kitapAdi, content: book.icerik),
        ),
      );
    } else if (book.sayfalar.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ReaderViewScreen(book: book)),
      );
    }
  }

  void _navigateToReaderWithContent(String content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            BookReaderScreen(title: widget.book.kitapAdi, content: content),
      ),
    );
  }

  // Yeni yorum gönderen fonksiyon
  Future<void> sendNewComment() async {
    final commentText = _commentController.text.trim();
    if (commentText.isEmpty) return;

    bool success = await ApiService.postComment(
      widget.book.id,
      _authService.getDisplayName,
      commentText,
    );

    if (success) {
      setState(() {
        comments.insert(
          0,
          CommentModel(
            userName: _authService.getDisplayName,
            userAvatar: "https://i.pravatar.cc/150?img=5",
            date: DateTime.now().toString().substring(0, 10),
            comment: commentText,
          ),
        );
      });

      _commentController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Yorumunuz başarıyla kaydedildi.")),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Yorum gönderilirken bir hata oluştu.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildBookHeader(context),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Text(
                    widget.book.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.book.author,
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatColumn("Puan", "4.8", Icons.star),
                      _buildStatColumn(
                        "Sayfa",
                        widget.book.pageCount.toString(),
                        Icons.auto_stories,
                      ),
                      _buildStatColumn("Okuyan", "1.2k", Icons.people),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Kitap Özeti",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.book.description,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      height: 1.5,
                      fontSize: 15,
                    ),
                    textAlign: TextAlign.justify,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Yorumlar",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            // Yorum Giriş Alanı
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: "Kitap hakkında düşüncelerinizi paylaşın.",
                        filled: true,
                        fillColor: const Color(0xFFF2F3F7),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.send, color: Color(0xFF6366F1)),
                    onPressed: sendNewComment, // İsmi güncelledim
                  ),
                ],
              ),
            ),
            // Yorum Listesi
            isLoading
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: comments.isEmpty ? 1 : comments.length,
                      itemBuilder: (context, index) {
                        if (comments.isEmpty) {
                          return const Center(
                            child: Text(
                              "Henüz yorum yok. İlk yorumu siz ekleyebilirsiniz.",
                            ),
                          );
                        }
                        return _buildCommentItem(comments[index]);
                      },
                    ),
                  ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomSheet: _buildBottomSheet(context),
    );
  }

  // --- WIDGET YARDIMCILARI ---

  Widget _buildBookHeader(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 380,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF8E24AA), Colors.white],
            ),
          ),
        ),
        Positioned(
          top: 100,
          left: 0,
          right: 0,
          child: Center(
            child: Hero(
              tag: widget.book.id,
              child: Container(
                width: 180,
                height: 260,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: CachedNetworkImage(
                    imageUrl: widget.book.thumbnailUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey.shade100,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.book, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSheet(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: isLibraryOperationLoading
                  ? null
                  : () {
                      if (isInLibrary) {
                        removeFromLibrary();
                      } else {
                        addToLibrary();
                      }
                    },
              child: isLibraryOperationLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF6366F1),
                        ),
                      ),
                    )
                  : Text(
                      isInLibrary ? "Kütüphanemden Çıkar" : "Kütüphaneme Ekle",
                    ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: ElevatedButton(
              onPressed: isContentLoading ? null : () => _startReading(),
              child: isContentLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Şimdi Oku'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(CommentModel comment) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: CachedNetworkImageProvider(comment.userAvatar),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      comment.userName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      comment.date,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  comment.comment,
                  style: TextStyle(color: Colors.grey.shade800),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.favorite_border,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      comment.likes.toString(),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF6366F1)),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6, right: 12),
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF6366F1),
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF4B5563),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Okumaya başla - AI Özet ekranına yönlendirir
  void _startReading() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AiBookSummaryScreen(
          title: widget.book.kitapAdi,
          author: widget.book.yazar,
          existingBook: widget.book,
        ),
      ),
    );
  }
}
