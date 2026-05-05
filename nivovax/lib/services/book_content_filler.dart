import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

class BookContentFiller {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Google Books API endpoint
  static const String _googleBooksApiUrl =
      'https://www.googleapis.com/books/v1/volumes';

  // Rate limiting: Her saniye maksimum 1 istek (ücretsiz limit: 1000/gün)
  static const int _requestsPerSecond = 1;
  static const Duration _requestDelay = Duration(
    milliseconds: 1000 ~/ _requestsPerSecond,
  );

  /// Kitapların icerik alanını Google Books API'den doldurur
  Future<int> fillBookContents() async {
    try {
      print('📚 Boş içerikli kitaplar aranıyor...');

      // 1. Firestore'da tüm kitapları çek (null ve boş string kontrolü için)
      final querySnapshot = await _db.collection('books').get();

      if (querySnapshot.docs.isEmpty) {
        print('✅ Firestore\'da kitap yok!');
        return 0;
      }

      // 2. Boş içerikli kitapları filtrele
      final emptyBooks = querySnapshot.docs.where((doc) {
        final data = doc.data();
        final icerik = data['icerik'];
        return icerik == null ||
            icerik == '' ||
            icerik.toString().trim().isEmpty;
      }).toList();

      if (emptyBooks.isEmpty) {
        print('✅ Tüm kitapların içeriği dolu!');
        return 0;
      }

      final totalBooks = emptyBooks.length;
      print('📖 $totalBooks kitap için içerik doldurulacak...');
      print(
        '⏱️ Tahmini süre: ${(totalBooks / _requestsPerSecond / 60).toStringAsFixed(1)} dakika',
      );

      int updatedCount = 0;
      int errorCount = 0;

      for (var doc in emptyBooks) {
        final data = doc.data();
        final bookId = doc.id;
        final kitapAdi = data['kitapAdi'] ?? data['title'] ?? '';
        final yazar = data['yazar'] ?? data['author'] ?? '';
        final gutenbergId = data['gutenbergId'];

        if (kitapAdi.isEmpty) {
          print('⚠️ Kitap adı boş: $bookId');
          errorCount++;
          continue;
        }

        // Rate limiting: Her istekten önce bekle
        await Future.delayed(_requestDelay);

        // 3. Google Books API'den özet çek
        final description = await _fetchBookDescription(kitapAdi, yazar);

        if (description != null) {
          String finalContent = description;

          // 4. Gutenberg linki ekle (klasikler için)
          if (gutenbergId != null) {
            final gutenbergLink =
                '\n\n📖 Ücretsiz okumak için: https://www.gutenberg.org/ebooks/$gutenbergId';
            finalContent = '$description$gutenbergLink';
          }

          // Tek tek update
          await doc.reference.update({'icerik': finalContent});
          updatedCount++;
          print('✅ $kitapAdi - $yazar ($updatedCount/$totalBooks)');
        } else {
          print('❌ Özet bulunamadı: $kitapAdi - $yazar');
          errorCount++;
        }
      }

      print('🎉 $updatedCount kitap başarıyla güncellendi!');

      if (errorCount > 0) {
        print('⚠️ $errorCount kitap güncellenemedi');
      }

      return updatedCount;
    } catch (e) {
      print('❌ Hata: $e');
      rethrow;
    }
  }

  /// Google Books API'den kitap açıklamasını çeker
  Future<String?> _fetchBookDescription(String title, String author) async {
    try {
      // Arama sorgusu oluştur
      final query = '$title $author'.replaceAll(' ', '+');
      final url = Uri.parse('$_googleBooksApiUrl?q=$query&maxResults=1');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['items'] != null && data['items'].isNotEmpty) {
          final volumeInfo = data['items'][0]['volumeInfo'];
          final description = volumeInfo['description'] as String?;

          return description;
        }
      }

      return null;
    } catch (e) {
      print('API çağrı hatası ($title): $e');
      return null;
    }
  }

  /// Test fonksiyonu - tek bir kitap için test eder
  Future<void> testSingleBook(String bookId) async {
    try {
      final doc = await _db.collection('books').doc(bookId).get();

      if (!doc.exists) {
        print('❌ Kitap bulunamadı: $bookId');
        return;
      }

      final data = doc.data() as Map<String, dynamic>;
      final kitapAdi =
          data['kitapAdi'] as String? ?? data['title'] as String? ?? '';
      final yazar = data['yazar'] as String? ?? data['author'] as String? ?? '';
      final gutenbergId = data['gutenbergId'] as String?;

      print('📖 Test ediliyor: $kitapAdi - $yazar');

      final description = await _fetchBookDescription(kitapAdi, yazar);

      if (description != null) {
        String finalContent = description;

        if (gutenbergId != null) {
          final gutenbergLink =
              '\n\n📖 Ücretsiz okumak için: https://www.gutenberg.org/ebooks/$gutenbergId';
          finalContent = '$description$gutenbergLink';
        }

        print('📝 Açıklama:\n$finalContent');

        // Firestore'a kaydet
        await doc.reference.update({'icerik': finalContent});
        print('✅ Kitap güncellendi!');
      } else {
        print('❌ Özet bulunamadı');
      }
    } catch (e) {
      print('❌ Hata: $e');
    }
  }
}
