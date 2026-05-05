import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String id;
  final String kitapAdi;
  final String yazar;
  final String kapakResmi;
  final String icerik;
  final int sayfaSayisi;
  final List<String> sayfalar; // Kitap içeriğini sayfa sayfa tutan liste 📄
  final String kategori; // Kategorilendirme alanı 🏷️
  final String tamIcerik; // Firestore'dan gelen ham metin 📄
  final String onizlemeLinki; // Google Books API'den gelen önizleme linki 🔗
  final String? gutenbergId; // Gutenberg klasikleri için ID 📚
  final Timestamp? eklenmeTarihi; // Kullanıcı kütüphanesine ekleme tarihi

  Book({
    required this.id,
    required this.kitapAdi,
    required this.yazar,
    // Accept existing `coverUrl` parameter for backward compatibility.
    required String coverUrl,
    required this.icerik,
    required this.sayfaSayisi,
    required this.sayfalar,
    required this.kategori,
    this.tamIcerik = '', // Varsayılan boş
    this.onizlemeLinki = '', // Varsayılan boş
    this.gutenbergId, // Gutenberg ID
    this.eklenmeTarihi, // Kullanıcı kütüphanesine ekleme tarihi
  }) : kapakResmi = coverUrl;

  // Backward-compatible getters
  String get title => kitapAdi;
  String get author => yazar;
  String get coverUrl => kapakResmi;
  String get thumbnailUrl => kapakResmi;
  String get description => icerik;
  int get pageCount => sayfaSayisi;
  List<String> get pages => sayfalar;
  String get category => kategori;
  String get fullContent => tamIcerik;
  String get previewLink => onizlemeLinki;

  // 1. Standart JSON formatından dönüşüm (Local DB veya basit API'ler)
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id']?.toString() ?? '',
      kitapAdi: json['kitapAdi']?.toString() ?? json['title']?.toString() ?? '',
      yazar: json['yazar']?.toString() ?? json['author']?.toString() ?? '',
      coverUrl:
          json['kapakResmi']?.toString() ??
          json['coverUrl']?.toString() ??
          json['thumbnailUrl']?.toString() ??
          '',
      icerik:
          json['icerik']?.toString() ?? json['description']?.toString() ?? '',
      sayfaSayisi: json['sayfaSayisi'] is int
          ? json['sayfaSayisi'] as int
          : int.tryParse(
                  json['sayfaSayisi']?.toString() ??
                      json['pageCount']?.toString() ??
                      '',
                ) ??
                0,
      sayfalar: json['sayfalar'] != null
          ? List<String>.from(json['sayfalar'] as List<dynamic>)
          : (json['pages'] != null
                ? List<String>.from(json['pages'] as List<dynamic>)
                : []),
      kategori:
          json['kategori']?.toString() ??
          json['category']?.toString() ??
          'Genel',
      tamIcerik:
          json['tamIcerik']?.toString() ??
          json['fullContent']?.toString() ??
          '',
      onizlemeLinki:
          json['onizlemeLinki']?.toString() ??
          json['previewLink']?.toString() ??
          '',
      gutenbergId: json['gutenbergId']?.toString(),
    );
  }

  // 2. Google Books API formatı için özel dönüşüm
  factory Book.fromGoogleBooks(Map<String, dynamic> item) {
    final volumeInfo = item['volumeInfo'] as Map<String, dynamic>? ?? {};
    final imageLinks = volumeInfo['imageLinks'] as Map<String, dynamic>? ?? {};

    return Book(
      id: item['id']?.toString() ?? '',
      kitapAdi: volumeInfo['title']?.toString() ?? '',
      yazar:
          (volumeInfo['authors'] as List<dynamic>?)?.join(', ') ??
          'Bilinmeyen Yazar',
      coverUrl: imageLinks['thumbnail']?.toString() ?? '',
      icerik: volumeInfo['description']?.toString() ?? '',
      sayfaSayisi: volumeInfo['pageCount'] is int
          ? volumeInfo['pageCount'] as int
          : int.tryParse(volumeInfo['pageCount']?.toString() ?? '') ?? 0,
      sayfalar: [], // Google API genellikle tam içeriği vermez
      kategori:
          (volumeInfo['categories'] as List<dynamic>?)?.first?.toString() ??
          'Genel',
      tamIcerik: '',
      onizlemeLinki: volumeInfo['previewLink']?.toString() ?? '',
      gutenbergId: null,
    );
  }

  // 3. Firebase Firestore'dan veri çekmek için asıl metod ☁️
  factory Book.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return Book(
      id: doc.id,
      kitapAdi: data['kitapAdi']?.toString() ?? data['title']?.toString() ?? '',
      yazar: data['yazar']?.toString() ?? data['author']?.toString() ?? '',
      coverUrl:
          data['kapakResmi']?.toString() ??
          data['coverUrl']?.toString() ??
          data['thumbnailUrl']?.toString() ??
          '',
      icerik:
          data['icerik']?.toString() ?? data['description']?.toString() ?? '',
      sayfaSayisi: data['sayfaSayisi'] is int
          ? data['sayfaSayisi'] as int
          : int.tryParse(
                  data['sayfaSayisi']?.toString() ??
                      data['pageCount']?.toString() ??
                      '',
                ) ??
                0,
      sayfalar: data['sayfalar'] != null
          ? List<String>.from(data['sayfalar'] as List<dynamic>)
          : (data['pages'] != null
                ? List<String>.from(data['pages'] as List<dynamic>)
                : []),
      kategori:
          data['kategori']?.toString() ??
          data['category']?.toString() ??
          data['categoryId']?.toString() ??
          'Genel',
      tamIcerik:
          data['tamIcerik']?.toString() ??
          data['fullContent']?.toString() ??
          '',
      onizlemeLinki:
          data['onizlemeLinki']?.toString() ??
          data['previewLink']?.toString() ??
          '',
      gutenbergId: data['gutenbergId']?.toString(),
    );
  }

  // 3b. Firebase Firestore'dan sadece temel alanları çeker (List view için optimizasyon)
  factory Book.fromFirestoreLite(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return Book(
      id: data['bookId']?.toString() ?? doc.id, // user_books için bookId kullan
      kitapAdi: data['kitapAdi']?.toString() ?? data['title']?.toString() ?? '',
      yazar: data['yazar']?.toString() ?? data['author']?.toString() ?? '',
      coverUrl:
          data['kapakResmi']?.toString() ??
          data['coverUrl']?.toString() ??
          data['thumbnailUrl']?.toString() ??
          '',
      icerik: '', // List view'de içerik çekilmez
      sayfaSayisi: 0,
      sayfalar: [], // List view'da sayfalar çekilmez
      kategori:
          data['kategori']?.toString() ??
          data['category']?.toString() ??
          data['categoryId']?.toString() ??
          'Genel',
      tamIcerik: '', // List view'da tam içerik çekilmez
      onizlemeLinki: '', // List view'da önizleme linki çekilmez
      gutenbergId: data['gutenbergId']?.toString(),
      eklenmeTarihi: data['eklenmeTarihi'] as Timestamp?,
    );
  }

  // 4. Kopya oluşturma fonksiyonu (Servis tarafında sayfaları güncellemek için kritik)
  Book copyWith({
    String? kitapAdi,
    String? yazar,
    String? coverUrl,
    String? icerik,
    List<String>? sayfalar,
    int? sayfaSayisi,
    String? kategori,
    String? tamIcerik,
    String? onizlemeLinki,
    String? gutenbergId,
  }) {
    return Book(
      id: id,
      kitapAdi: kitapAdi ?? this.kitapAdi,
      yazar: yazar ?? this.yazar,
      coverUrl: coverUrl ?? this.kapakResmi,
      icerik: icerik ?? this.icerik,
      sayfaSayisi: sayfaSayisi ?? this.sayfaSayisi,
      sayfalar: sayfalar ?? this.sayfalar,
      kategori: kategori ?? this.kategori,
      tamIcerik: tamIcerik ?? this.tamIcerik,
      onizlemeLinki: onizlemeLinki ?? this.onizlemeLinki,
      gutenbergId: gutenbergId ?? this.gutenbergId,
    );
  }

  // 5. Veriyi Firebase'e kaydederken veya gönderirken kullanacağımız format
  Map<String, dynamic> toJson() {
    return {
      'kitapAdi': kitapAdi,
      'yazar': yazar,
      // Provide both keys for compatibility
      'kapakResmi': kapakResmi,
      'coverUrl': kapakResmi,
      'thumbnailUrl': kapakResmi,
      'icerik': icerik,
      'description': icerik,
      'sayfaSayisi': sayfaSayisi,
      'pageCount': sayfaSayisi,
      'sayfalar': sayfalar,
      'pages': sayfalar,
      'kategori': kategori,
      'category': kategori,
      'tamIcerik': tamIcerik,
      'fullContent': tamIcerik,
      'onizlemeLinki': onizlemeLinki,
      'previewLink': onizlemeLinki,
      'gutenbergId': gutenbergId,
    };
  }
}
