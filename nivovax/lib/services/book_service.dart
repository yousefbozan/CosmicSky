import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/book.dart';

class BookService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- YARDIMCI METODLAR ---

  /// eBook metnini sayfalara bölen yardımcı fonksiyon ✂️
  List<String> splitTextToPages(String text, {int charsPerPage = 1000}) {
    if (text.isEmpty) return [];
    List<String> pages = [];
    for (int i = 0; i < text.length; i += charsPerPage) {
      int end = (i + charsPerPage < text.length)
          ? i + charsPerPage
          : text.length;
      pages.add(text.substring(i, end));
    }
    return pages;
  }

  /// Firestore'dan gelen Book nesnesini kontrol edip gerekirse sayfalarına böler
  Book _processBookPages(Book book) {
    if (book.sayfalar.isEmpty && book.tamIcerik.isNotEmpty) {
      final calculatedPages = splitTextToPages(book.tamIcerik);
      return book.copyWith(
        sayfalar: calculatedPages,
        sayfaSayisi: calculatedPages.length,
      );
    }
    return book;
  }

  // --- FIRESTORE İŞLEMLERİ ---

  /// Firestore'dan tüm kitapları çekip sayfalarına bölerek getirir
  Future<List<Book>> fetchBooks() async {
    try {
      final snapshot = await _db.collection('books').get();
      return snapshot.docs.map((doc) {
        final book = Book.fromFirestore(doc);
        return _processBookPages(book);
      }).toList();
    } catch (e) {
      debugPrint("Firestore fetchBooks hatası: $e");
      return [];
    }
  }

  /// Kullanıcının kütüphanesinden kitapları çeker (performans için fromFirestoreLite)
  Future<List<Book>> fetchUserBooks(String uid) async {
    try {
      final snapshot = await _db
          .collection('user_books')
          .where('userId', isEqualTo: uid)
          .limit(10)
          .get(const GetOptions(source: Source.server));

      return snapshot.docs.map((doc) {
        return Book.fromFirestoreLite(doc);
      }).toList();
    } catch (e) {
      debugPrint("Kullanıcı kitapları çekme hatası: $e");
      return [];
    }
  }

  /// Kategoriye göre Firestore'dan kitap çeker (sadece gerekli alanlar)
  Future<List<Book>> getBooksByCategoryFromFirestore(String categoryId) async {
    try {
      final snapshot = await _db
          .collection('books')
          .where('kategori', isEqualTo: categoryId)
          .limit(20)
          .get(const GetOptions(source: Source.server));

      return snapshot.docs.map((doc) {
        return Book.fromFirestoreLite(doc);
      }).toList();
    } catch (e) {
      debugPrint("Firestore kategori hatası: $e");
      return [];
    }
  }

  /// Tek bir kitabı ID ile çeker (Okuma ekranı için)
  Future<Book?> getEBookById(String bookId) async {
    try {
      final doc = await _db.collection('books').doc(bookId).get();
      if (doc.exists) {
        final book = Book.fromFirestore(doc);
        return _processBookPages(book);
      }
      return null;
    } catch (e) {
      debugPrint("eBook çekme hatası: $e");
      return null;
    }
  }

  /// Gutenberg klasik kitaplarından rastgele 10 tanesini çeker (Öne Çıkanlar için)
  Future<List<Book>> getGutenbergHighlights() async {
    try {
      final snapshot = await _db
          .collection('books')
          .where('kategori', isEqualTo: 'Gutenberg Klasikleri')
          .limit(10)
          .get(const GetOptions(source: Source.server));

      return snapshot.docs.map((doc) {
        return Book.fromFirestoreLite(doc);
      }).toList();
    } catch (e) {
      debugPrint("Gutenberg öne çıkanlar hatası: $e");
      return [];
    }
  }

  // --- KULLANICI KÜTÜPHANESİ İŞLEMLERİ ---

  /// Kitabı kullanıcının kütüphanesine ekler
  Future<bool> addToUserLibrary(String uid, Book book) async {
    try {
      await _db.collection('user_books').add({
        'userId': uid,
        'bookId': book.id,
        'kitapAdi': book.kitapAdi,
        'yazar': book.yazar,
        'kapakResmi': book.kapakResmi,
        'kategori': book.kategori,
        'eklenmeTarihi': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint("Kütüphaneye ekleme hatası: $e");
      return false;
    }
  }

  /// Kitabı kullanıcının kütüphanesinden çıkarır
  Future<bool> removeFromUserLibrary(String uid, String bookId) async {
    try {
      final snapshot = await _db
          .collection('user_books')
          .where('userId', isEqualTo: uid)
          .where('bookId', isEqualTo: bookId)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      return true;
    } catch (e) {
      debugPrint("Kütüphaneden çıkarma hatası: $e");
      return false;
    }
  }

  /// Kitabın kullanıcının kütüphanesinde olup olmadığını kontrol eder
  Future<bool> isBookInUserLibrary(String uid, String bookId) async {
    try {
      final snapshot = await _db
          .collection('user_books')
          .where('userId', isEqualTo: uid)
          .where('bookId', isEqualTo: bookId)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint("Kütüphane kontrol hatası: $e");
      return false;
    }
  }

  /// Kullanıcının kütüphanesinden tüm kitapları çeker
  Future<List<Book>> fetchUserLibrary(String uid) async {
    try {
      final snapshot = await _db
          .collection('user_books')
          .where('userId', isEqualTo: uid)
          .orderBy('eklenmeTarihi', descending: true)
          .get(const GetOptions(source: Source.server));

      final books = snapshot.docs.map((doc) {
        return Book.fromFirestoreLite(doc);
      }).toList();

      return books;
    } catch (e) {
      debugPrint("Kullanıcı kütüphanesi çekme hatası: $e");
      // Fallback: orderBy olmadan tekrar dene
      try {
        final snapshot = await _db
            .collection('user_books')
            .where('userId', isEqualTo: uid)
            .get(const GetOptions(source: Source.server));

        final books = snapshot.docs.map((doc) {
          return Book.fromFirestoreLite(doc);
        }).toList();

        // Client-side sort
        books.sort((a, b) {
          final aDate = a.eklenmeTarihi;
          final bDate = b.eklenmeTarihi;
          if (aDate == null && bDate == null) return 0;
          if (aDate == null) return 1;
          if (bDate == null) return -1;
          return bDate.compareTo(aDate);
        });

        return books;
      } catch (e2) {
        debugPrint("Fallback sorgu hatası: $e2");
        return [];
      }
    }
  }

  // --- API İŞLEMLERİ (GOOGLE BOOKS & OPEN LIBRARY) ---

  /// Genel arama motoru (Google + Fallback)
  Future<List<dynamic>> searchBooks(String query) async {
    try {
      final url = Uri.parse(
        'https://www.googleapis.com/books/v1/volumes?q=$query&maxResults=20',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['items'] ?? [];
      }
      return [];
    } catch (e) {
      debugPrint("API arama hatası: $e");
      return [];
    }
  }

  // --- SEEDING ---

  /// Veritabanı boşsa başlangıç kitaplarını yükler
  Future<void> seedInitialBooks() async {
    try {
      final snapshot = await _db.collection('books').limit(1).get();
      if (snapshot.docs.isNotEmpty) return;

      // Kategoriler kaldırıldı, kitap seeding devre dışı
      debugPrint('Kitap seeding devre dışı (kategoriler kaldırıldı)');
    } catch (e) {
      debugPrint('Seed hatası: $e');
    }
  }

  /// Türkçe kitapları içerikleriyle birlikte çeker (Google Books + Open Library + Gutenberg)
  /// Telifsiz Gutenberg kitaplarının tam içeriğini, diğerlerinin sadece önizlemesini alır
  Future<void> fetchTurkishBooksWithContent({
    required String query,
    int maxResults = 20,
    String? category,
  }) async {
    try {
      debugPrint('🔍 Türkçe kitaplar aranıyor: $query');

      // Google Books API'den Türkçe kitapları çek
      final googleUrl = Uri.parse(
        'https://www.googleapis.com/books/v1/volumes?q=$query+lang:tr&maxResults=$maxResults',
      );
      final googleResponse = await http.get(googleUrl);

      if (googleResponse.statusCode != 200) {
        debugPrint('Google Books API hatası: ${googleResponse.statusCode}');
        return;
      }

      final googleData = json.decode(googleResponse.body);
      final items = googleData['items'] as List<dynamic>?;

      if (items == null || items.isEmpty) {
        debugPrint('Kitap bulunamadı');
        return;
      }

      debugPrint('📚 ${items.length} kitap bulundu');

      int addedCount = 0;
      for (var item in items) {
        final volumeInfo = item['volumeInfo'] as Map<dynamic, dynamic>?;
        if (volumeInfo == null) continue;

        // Dil kontrolü (Türkçe)
        final language = volumeInfo['language'] as String?;
        if (language != null && language != 'tr') {
          continue;
        }

        // Kitap bilgileri
        final bookId = item['id'] as String;
        final title = volumeInfo['title'] as String? ?? '';
        final authors =
            (volumeInfo['authors'] as List<dynamic>?)?.join(', ') ??
            'Bilinmeyen';
        final thumbnail =
            volumeInfo['imageLinks']?['thumbnail'] as String? ?? '';
        final description = volumeInfo['description'] as String? ?? '';
        final pageCount = volumeInfo['pageCount'] as int? ?? 0;

        if (title.isEmpty) continue;

        // Firestore'da zaten var mı kontrol et
        final existingDoc = await _db.collection('books').doc(bookId).get();
        if (existingDoc.exists) {
          debugPrint('⏭️  $title zaten var, atlanıyor');
          continue;
        }

        // İçerik çekme
        String content = description;
        String fullContent = '';

        // Gutenberg kitabı mı kontrol et
        final isGutenberg =
            description.toLowerCase().contains('gutenberg') ||
            (volumeInfo['industryIdentifiers'] as List<dynamic>?)?.any(
                  (id) => id['type'] == 'OTHER',
                ) ==
                true;

        if (isGutenberg) {
          // Gutenberg'ten tam metin çek
          fullContent = await _fetchGutenbergFullText(bookId, title);
          if (fullContent.isNotEmpty) {
            content = fullContent.substring(
              0,
              2000,
            ); // İlk 2000 karakter önizleme
          }
        } else {
          // Google Books önizleme metni (description)
          content = description;
        }

        // Kitabı Firestore'a kaydet
        await _db.collection('books').doc(bookId).set({
          'kitapAdi': title,
          'yazar': authors,
          'kapakResmi': thumbnail,
          'icerik': content,
          'tamIcerik': fullContent,
          'kategori': category ?? 'diger',
          'sayfaSayisi': pageCount,
          'sayfalar': fullContent.isNotEmpty
              ? splitTextToPages(fullContent)
              : [],
          'onizlemeLinki': volumeInfo['previewLink'] as String? ?? '',
          'dil': 'tr',
          'kaynak': isGutenberg ? 'Gutenberg' : 'Google Books',
          'eklenmeTarihi': FieldValue.serverTimestamp(),
        });

        addedCount++;
        debugPrint(
          '✅ Eklendi: $title (${isGutenberg ? 'Tam içerik' : 'Önizleme'})',
        );
      }

      debugPrint('🎉 Toplam $addedCount kitap eklendi');
    } catch (e) {
      debugPrint('❌ Kitap çekme hatası: $e');
    }
  }

  /// Gutenberg'ten tam metin çeker
  Future<String> _fetchGutenbergFullText(String bookId, String title) async {
    try {
      // Gutenberg API'den metin çek
      final gutenbergUrl = Uri.parse(
        'https://gutendex.com/books?search=$title',
      );
      final response = await http.get(gutenbergUrl);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List<dynamic>?;

        if (results != null && results.isNotEmpty) {
          final firstBook = results[0] as Map<dynamic, dynamic>;
          final formats = firstBook['formats'] as Map<dynamic, dynamic>?;

          // HTML veya text formatını bul
          String? textUrl;
          if (formats != null) {
            // Önce text/plain, sonra text/html, sonra diğerleri
            textUrl =
                formats['text/plain'] as String? ??
                formats['text/html'] as String? ??
                formats['text/html; charset=utf-8'] as String?;
          }

          if (textUrl != null) {
            debugPrint('📖 Gutenberg metin URL: $textUrl');
            final textResponse = await http.get(Uri.parse(textUrl));

            if (textResponse.statusCode == 200) {
              final content = textResponse.body;
              debugPrint(
                '✅ Gutenberg metin çekildi: ${content.length} karakter',
              );
              return content;
            }
          }
        }
      }

      debugPrint('⚠️ Gutenberg metin bulunamadı: $title');
      return '';
    } catch (e) {
      debugPrint('Gutenberg metin çekme hatası: $e');
      return '';
    }
  }

  /// Open Library API'den Türkçe kitapları çeker
  Future<List<dynamic>> fetchFromOpenLibrary(
    String query, {
    int limit = 20,
  }) async {
    try {
      final url = Uri.parse(
        'https://openlibrary.org/search.json?q=$query+language:tr&limit=$limit',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['docs'] as List<dynamic>? ?? [];
      }
      return [];
    } catch (e) {
      debugPrint('Open Library API hatası: $e');
      return [];
    }
  }

  /// Open Library'den kitabın tam içeriğini çeker (mümkünse)
  Future<String> _fetchOpenLibraryFullText(String workId) async {
    try {
      // Open Library Works API
      final url = Uri.parse('https://openlibrary.org/works/$workId.json');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final description = data['description'];

        if (description != null) {
          if (description is String) {
            return description;
          } else if (description is Map && description['value'] != null) {
            return description['value'] as String;
          }
        }
      }
      return '';
    } catch (e) {
      debugPrint('Open Library metin çekme hatası: $e');
      return '';
    }
  }

  /// Tüm kaynaklardan (Google Books + Open Library + Gutenberg) Türkçe kitapları çeker
  Future<void> fetchTurkishBooksFromAllSources({
    required String query,
    int maxResults = 20,
    String? category,
  }) async {
    debugPrint('🌍 Tüm kaynaklardan Türkçe kitaplar aranıyor: $query');

    // 1. Google Books'tan çek
    debugPrint('📚 Google Books API aranıyor...');
    await fetchTurkishBooksWithContent(
      query: query,
      maxResults: maxResults,
      category: category,
    );

    // 2. Open Library'den çek
    debugPrint('📖 Open Library API aranıyor...');
    final openLibraryBooks = await fetchFromOpenLibrary(
      query,
      limit: maxResults,
    );

    for (var book in openLibraryBooks) {
      try {
        final title = book['title'] as String? ?? '';
        final authors =
            (book['author_name'] as List<dynamic>?)?.join(', ') ?? 'Bilinmeyen';
        final workId = book['key'] as String? ?? '';
        final firstPublishYear = book['first_publish_year']?.toString() ?? '';

        if (title.isEmpty) continue;

        // Firestore ID oluştur
        final bookId = 'ol_${workId.replaceAll('/works/', '')}';

        // Firestore'da zaten var mı kontrol et
        final existingDoc = await _db.collection('books').doc(bookId).get();
        if (existingDoc.exists) {
          debugPrint('⏭️  $title zaten var, atlanıyor');
          continue;
        }

        // İçerik çek
        String content = '';
        if (workId.isNotEmpty) {
          content = await _fetchOpenLibraryFullText(workId);
        }

        // Kapak resmi (Open Library cover API)
        final coverUrl = book['cover_i'] != null
            ? 'https://covers.openlibrary.org/b/id/${book['cover_i']}-M.jpg'
            : '';

        // Kitabı Firestore'a kaydet
        await _db.collection('books').doc(bookId).set({
          'kitapAdi': title,
          'yazar': authors,
          'kapakResmi': coverUrl,
          'icerik': content.isNotEmpty
              ? content.substring(0, 2000)
              : 'İçerik bulunamadı',
          'tamIcerik': content,
          'kategori': category ?? 'diger',
          'sayfaSayisi': content.isNotEmpty
              ? splitTextToPages(content).length
              : 0,
          'sayfalar': content.isNotEmpty ? splitTextToPages(content) : [],
          'onizlemeLinki': workId.isNotEmpty
              ? 'https://openlibrary.org$workId'
              : '',
          'dil': 'tr',
          'kaynak': 'Open Library',
          'yil': firstPublishYear,
          'eklenmeTarihi': FieldValue.serverTimestamp(),
        });

        debugPrint('✅ Eklendi (Open Library): $title');
      } catch (e) {
        debugPrint('❌ Open Library kitap işleme hatası: $e');
      }
    }

    debugPrint('🎉 Tüm kaynaklardan kitap çekme tamamlandı');
  }

  /*
  KULLANIM ÖRNEĞİ:
  
  final bookService = BookService();
  
  // Tüm kaynaklardan (Google Books + Open Library + Gutenberg) Türkçe kitapları çek
  await bookService.fetchTurkishBooksFromAllSources(
    query: 'roman',
    maxResults: 50,
    category: 'roman',
  );
  
  // Sadece Google Books'tan çek
  await bookService.fetchTurkishBooksWithContent(
    query: 'felsefe',
    maxResults: 30,
    category: 'felsefe',
  );
  
  // Sadece Open Library'den çek
  final openLibraryBooks = await bookService.fetchFromOpenLibrary('tarih', limit: 40);
  */

  /// Tüm kitapların açıklamalarını günceller (eski metod, BookContentFiller kullanın)
  @deprecated
  Future<void> updateAllBookDescriptions() async {
    debugPrint("⚠️ Bu metod deprecated. BookContentFiller kullanın.");
  }

  /// Tüm kitapların content ve fullContent alanlarını temizler
  Future<void> clearBookContents() async {
    try {
      // Reference to the books collection
      final booksCollection = _db.collection('books');

      // Fetch all books
      final booksSnapshot = await booksCollection.get();

      // Iterate through each book and update the fields
      for (var doc in booksSnapshot.docs) {
        await booksCollection.doc(doc.id).update({
          'content': '',
          'fullContent': '',
        });
      }

      print('All book contents cleared successfully.');
    } catch (e) {
      print('Error clearing book contents: $e');
    }
  }
}
