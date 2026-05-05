import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class PostService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Yeni gönderi oluştur (Alıntı)
  Future<void> createPost({
    required String quoteText,
    String? bookTitle,
    String? bookAuthor,
    String? bookCoverUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Alıntıyı akışa ekle
    final postRef = await _db.collection('akis').add({
      'userUid': user.uid,
      'paylasanUid': user.uid, // Turkish field name for compatibility
      'userName': user.displayName ?? user.email?.split('@').first ?? 'Okur',
      'userImage': user.photoURL,
      'kitapAdi': bookTitle ?? '',
      'yazar': bookAuthor ?? '',
      'alintiMetni': quoteText,
      'timestamp': FieldValue.serverTimestamp(),
      'likeCount': 0,
      'commentCount': 0,
      'likedBy': [],
      // Geriye uyumluluk için eski alanları da ekle
      'authorUid': user.uid,
      'authorName': user.displayName ?? user.email?.split('@').first ?? 'Okur',
      'authorHandle':
          user.displayName?.toLowerCase().replaceAll(' ', '_') ?? 'okur',
      'authorAvatar': user.photoURL,
      'quoteText': quoteText,
      'bookTitle': bookTitle,
      'bookAuthor': bookAuthor,
      'bookCoverUrl': bookCoverUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Alıntıyı ilgili kitaba da ekle
    if (bookTitle != null && bookTitle.isNotEmpty) {
      await _addQuoteToBook(
        bookTitle: bookTitle,
        bookAuthor: bookAuthor ?? 'Bilinmeyen',
        quoteText: quoteText,
        userUid: user.uid,
        userName: user.displayName ?? user.email?.split('@').first ?? 'Okur',
        postId: postRef.id,
        bookCoverUrl: bookCoverUrl,
      );
    }

    await _checkAndAwardBadges(user.uid);
  }

  // Alıntıyı kitaba ekle (kitap yoksa oluştur)
  Future<void> _addQuoteToBook({
    required String bookTitle,
    required String bookAuthor,
    required String quoteText,
    required String userUid,
    required String userName,
    required String postId,
    String? bookCoverUrl,
  }) async {
    try {
      // Kitabı ara (başlığa göre)
      final bookQuery = await _db
          .collection('books')
          .where('kitapAdi', isEqualTo: bookTitle)
          .limit(1)
          .get();

      String bookId;

      if (bookQuery.docs.isEmpty) {
        // Kitap yoksa oluştur
        final newBookRef = await _db.collection('books').add({
          'kitapAdi': bookTitle,
          'yazar': bookAuthor,
          'kapakResmi': bookCoverUrl ?? '',
          'icerik': 'Kullanıcı alıntılarıyla oluşturulmuş kitap',
          'tamIcerik': '',
          'kategori': 'diger',
          'sayfaSayisi': 0,
          'sayfalar': [],
          'onizlemeLinki': '',
          'dil': 'tr',
          'kaynak': 'Kullanıcı Alıntıları',
          'eklenmeTarihi': FieldValue.serverTimestamp(),
          'alintiSayisi': 1,
        });
        bookId = newBookRef.id;
        debugPrint('📚 Yeni kitap oluşturuldu: $bookTitle');
      } else {
        // Kitap var, ID'sini al
        bookId = bookQuery.docs.first.id;
        // Alıntı sayısını artır
        await _db.collection('books').doc(bookId).update({
          'alintiSayisi': FieldValue.increment(1),
        });
        debugPrint('📖 Mevcut kitap bulundu: $bookTitle');
      }

      // Alıntıyı kitabın alıntılar alt koleksiyonuna ekle
      await _db.collection('books').doc(bookId).collection('alintilar').add({
        'alintiMetni': quoteText,
        'paylasanUid': userUid,
        'paylasanAdi': userName,
        'postId': postId,
        'timestamp': FieldValue.serverTimestamp(),
        'likeCount': 0,
      });

      // Kitabın içeriğine alıntıyı da ekle (tam metin olarak)
      final bookDoc = await _db.collection('books').doc(bookId).get();
      if (bookDoc.exists) {
        final currentContent = bookDoc.get('tamIcerik') as String? ?? '';
        final updatedContent =
            '$currentContent\n\n[Alıntı]: "$quoteText" - $userName\n';

        await _db.collection('books').doc(bookId).update({
          'tamIcerik': updatedContent,
          'icerik': updatedContent.length > 2000
              ? updatedContent.substring(0, 2000)
              : updatedContent,
        });
      }

      debugPrint('✅ Alıntı kitaba eklendi: $bookTitle');
    } catch (e) {
      debugPrint('❌ Alıntıyı kitaba ekleme hatası: $e');
    }
  }

  // Rozet kontrolü ve ödüllendirme
  Future<void> _checkAndAwardBadges(String uid) async {
    final quoteCount = await getUserQuoteCount(uid);
    final userDoc = _db.collection('users').doc(uid);
    final snapshot = await userDoc.get();

    if (!snapshot.exists) return;

    // Badges alanı yoksa boş liste başlat
    List badges = [];
    try {
      final data = snapshot.data();
      if (data != null && data.containsKey('badges')) {
        badges = List.from(data['badges'] ?? []);
      }
    } catch (e) {
      // Badges alanı yok veya hatalı, boş liste kullan
      debugPrint("Badges alanı okuma hatası: $e");
    }

    bool updated = false;

    // Yazar Rozeti (5 Alıntı)
    if (quoteCount >= 5 && !badges.any((b) => b['id'] == 'yazar')) {
      badges.add({
        'id': 'yazar',
        'title': 'Yazar',
        'unlocked': true,
        'date': Timestamp.now(),
      });
      updated = true;
    }

    if (updated) {
      await userDoc.update({'badges': badges});
    }
  }

  // Akış akışı (Stream)
  Stream<QuerySnapshot> getFeedStream() {
    return _db
        .collection('akis')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots();
  }

  // Kullanıcının alıntı sayısını getir
  Future<int> getUserQuoteCount(String uid) async {
    final snapshot = await _db
        .collection('akis')
        .where('userUid', isEqualTo: uid)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  // Beğeni at/çek
  Future<void> toggleLike(String postId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final docRef = _db.collection('akis').doc(postId);
    final doc = await docRef.get();

    if (doc.exists) {
      List likedBy = List.from(doc.get('likedBy') ?? []);
      if (likedBy.contains(uid)) {
        likedBy.remove(uid);
      } else {
        likedBy.add(uid);
      }

      await docRef.update({'likedBy': likedBy, 'likeCount': likedBy.length});
    }
  }
}
