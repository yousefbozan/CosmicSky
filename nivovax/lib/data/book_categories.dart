import 'package:flutter/material.dart';

/// Uygulama genelinde tek kaynak kitap kategorisi modeli.

class BookCategory {
  const BookCategory({
    required this.id,
    required this.title,
    required this.emoji,
    required this.backgroundColor,
    required this.titleColor,
    required this.tagline,
    this.homeBrowseHint,
  });

  final String id;
  final String title;
  final String emoji;
  final Color backgroundColor;
  final Color titleColor;
  final String tagline;
  final String? homeBrowseHint;

  BookCategory copyWith({String? homeBrowseHint}) {
    return BookCategory(
      id: id,
      title: title,
      emoji: emoji,
      backgroundColor: backgroundColor,
      titleColor: titleColor,
      tagline: tagline,
      homeBrowseHint: homeBrowseHint ?? this.homeBrowseHint,
    );
  }
}

/// Tüm kitap kategorileri (Keşfet, Kategoriler sayfası, çekmece).

const List<BookCategory> allBookCategories = [
  BookCategory(
    id: 'roman',
    title: 'Roman',
    emoji: '📖',
    backgroundColor: Color(0xFFE0E7FF),
    titleColor: Color(0xFF3730A3),
    tagline: 'Kurgu Dünyası',
    homeBrowseHint: '234+ kitap',
  ),
  BookCategory(
    id: 'bilim_kurgu',
    title: 'Bilim Kurgu',
    emoji: '🚀',
    backgroundColor: Color(0xFFEDE9FE),
    titleColor: Color(0xFF5B21B6),
    tagline: 'Gelecek & Uzay',
    homeBrowseHint: '156+ kitap',
  ),
  BookCategory(
    id: 'felsefe',
    title: 'Felsefe',
    emoji: '🧠',
    backgroundColor: Color(0xFFFEF3C7),
    titleColor: Color(0xFF92400E),
    tagline: 'Derin Düşünce',
    homeBrowseHint: '89+ kitap',
  ),
  BookCategory(
    id: 'tarih',
    title: 'Tarih',
    emoji: '📜',
    backgroundColor: Color(0xFFF3F4F6),
    titleColor: Color(0xFF374151),
    tagline: 'Geçmişin İzleri',
    homeBrowseHint: '120+ kitap',
  ),
  BookCategory(
    id: 'yazilim',
    title: 'Yazılım',
    emoji: '💻',
    backgroundColor: Color(0xFFE0F2FE),
    titleColor: Color(0xFF075985),
    tagline: 'Kod ve Teknoloji',
    homeBrowseHint: '95+ kitap',
  ),
  BookCategory(
    id: 'psikoloji',
    title: 'Psikoloji',
    emoji: '🧘',
    backgroundColor: Color(0xFFFCE7F3),
    titleColor: Color(0xFF9D174D),
    tagline: 'Zihin Analizi',
    homeBrowseHint: '72+ kitap',
  ),
  BookCategory(
    id: 'mitoloji',
    title: 'Mitoloji',
    emoji: '🔱',
    backgroundColor: Color(0xFFECFDF5),
    titleColor: Color(0xFF065F46),
    tagline: 'Efsaneler',
    homeBrowseHint: '48+ kitap',
  ),
  BookCategory(
    id: 'polisiye',
    title: 'Polisiye',
    emoji: '🔍',
    backgroundColor: Color(0xFFFEF2F2),
    titleColor: Color(0xFF991B1B),
    tagline: 'Gizem & Suç',
    homeBrowseHint: '180+ kitap',
  ),
  BookCategory(
    id: 'ekonomi',
    title: 'Ekonomi',
    emoji: '📈',
    backgroundColor: Color(0xFFFFF7ED),
    titleColor: Color(0xFF9A3412),
    tagline: 'Para ve Finans',
    homeBrowseHint: '64+ kitap',
  ),
  BookCategory(
    id: 'siir',
    title: 'Şiir',
    emoji: '✒️',
    backgroundColor: Color(0xFFF5F3FF),
    titleColor: Color(0xFF6D28D9),
    tagline: 'Duygu Dünyası',
    homeBrowseHint: '145+ kitap',
  ),
  BookCategory(
    id: 'biyografi',
    title: 'Biyografi',
    emoji: '👤',
    backgroundColor: Color(0xFFF0F9FF),
    titleColor: Color(0xFF0369A1),
    tagline: 'Yaşam Öyküleri',
    homeBrowseHint: '110+ kitap',
  ),
  BookCategory(
    id: 'sanat',
    title: 'Sanat',
    emoji: '🎨',
    backgroundColor: Color(0xFFFAF5FF),
    titleColor: Color(0xFF7E22CE),
    tagline: 'Estetik Bakış',
    homeBrowseHint: '55+ kitap',
  ),
  BookCategory(
    id: 'saglik',
    title: 'Sağlık',
    emoji: '🍎',
    backgroundColor: Color(0xFFECFDF5),
    titleColor: Color(0xFF047857),
    tagline: 'Yaşam Kalitesi',
    homeBrowseHint: '88+ kitap',
  ),
  BookCategory(
    id: 'din',
    title: 'Din',
    emoji: '🌙',
    backgroundColor: Color(0xFFFDF2F8),
    titleColor: Color(0xFF9D174D),
    tagline: 'İnanç & Kültür',
    homeBrowseHint: '42+ kitap',
  ),
  BookCategory(
    id: 'korku',
    title: 'Korku',
    emoji: '👻',
    backgroundColor: Color(0xFFF8FAFC),
    titleColor: Color(0xFF1E293B),
    tagline: 'Ürpertici Hikayeler',
    homeBrowseHint: '76+ kitap',
  ),
  BookCategory(
    id: 'cocuk',
    title: 'Çocuk',
    emoji: '🎈',
    backgroundColor: Color(0xFFFFFBEB),
    titleColor: Color(0xFFB45309),
    tagline: 'Küçük Okurlar',
    homeBrowseHint: '210+ kitap',
  ),
  BookCategory(
    id: 'mutfak',
    title: 'Mutfak',
    emoji: '👨‍🍳',
    backgroundColor: Color(0xFFFFF1F2),
    titleColor: Color(0xFFE11D48),
    tagline: 'Yemek Kültürü',
    homeBrowseHint: '67+ kitap',
  ),
  BookCategory(
    id: 'macera',
    title: 'Macera',
    emoji: '🤠',
    backgroundColor: Color(0xFFF0FDFA),
    titleColor: Color(0xFF0F766E),
    tagline: 'Sürükleyici Yolculuk',
    homeBrowseHint: '134+ kitap',
  ),
  BookCategory(
    id: 'egitim',
    title: 'Eğitim',
    emoji: '🎓',
    backgroundColor: Color(0xFFEFF6FF),
    titleColor: Color(0xFF1D4ED8),
    tagline: 'Sürekli Gelişim',
    homeBrowseHint: '153+ kitap',
  ),
  BookCategory(
    id: 'hukuk',
    title: 'Hukuk',
    emoji: '⚖️',
    backgroundColor: Color(0xFFF9FAFB),
    titleColor: Color(0xFF4B5563),
    tagline: 'Adalet & Kanun',
    homeBrowseHint: '39+ kitap',
  ),
  BookCategory(
    id: 'diger',
    title: 'Diğer',
    emoji: '📚',
    backgroundColor: Color(0xFFF3F4F6),
    titleColor: Color(0xFF374151),
    tagline: 'Çeşitli Konular',
    homeBrowseHint: '100+ kitap',
  ),
  BookCategory(
    id: 'english_books',
    title: 'English Books',
    emoji: '🌍',
    backgroundColor: Color(0xFFDBEAFE),
    titleColor: Color(0xFF1E40AF),
    tagline: 'English Collection',
    homeBrowseHint: '50+ books',
  ),
  BookCategory(
    id: 'klasik',
    title: 'Klasik',
    emoji: '📜',
    backgroundColor: Color(0xFFFEE2E2),
    titleColor: Color(0xFF991B1B),
    tagline: 'Zamanın Dışı',
    homeBrowseHint: '20+ kitap',
  ),
];

BookCategory? categoryById(String id) {
  for (final c in allBookCategories) {
    if (c.id == id) return c;
  }
  return null;
}

String getSearchTerm(BookCategory category) {
  switch (category.id) {
    case 'roman':
      return 'best selling novels fiction';
    case 'bilim_kurgu':
      return 'science fiction space';
    case 'felsefe':
      return 'philosophy books';
    case 'tarih':
      return 'history world history';
    case 'yazilim':
      return 'programming computer science software';
    case 'psikoloji':
      return 'psychology mental health';
    case 'mitoloji':
      return 'mythology legends';
    case 'polisiye':
      return 'crime mystery detective';
    case 'ekonomi':
      return 'economics finance investing';
    case 'siir':
      return 'classic poetry poems';
    case 'biyografi':
      return 'biography autobiography memoir';
    case 'sanat':
      return 'art history design';
    case 'saglik':
      return 'health wellness nutrition';
    case 'din':
      return 'religion spirituality';
    case 'korku':
      return 'horror thriller fiction';
    case 'cocuk':
      return 'childrens books kids';
    case 'mutfak':
      return 'cookbook recipes culinary';
    case 'macera':
      return 'adventure fiction action';
    case 'egitim':
      return 'education teaching learning';
    case 'hukuk':
      return 'law legal studies';
    case 'english_books':
      return 'best selling books english';
    case 'klasik':
      return 'classic literature';
    default:
      return category.title.toLowerCase();
  }
}
