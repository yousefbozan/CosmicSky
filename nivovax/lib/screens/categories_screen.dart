import 'package:flutter/material.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Kategoriler listesi
    final List<Map<String, dynamic>> categories = [
      {
        't': 'Roman',
        'i': '📖',
        'c': const Color(0xFFE0E7FF),
        'tc': const Color(0xFF3730A3),
        'd': 'Kurgu Dünyası',
      },
      {
        't': 'Bilim Kurgu',
        'i': '🚀',
        'c': const Color(0xFFEDE9FE),
        'tc': const Color(0xFF5B21B6),
        'd': 'Gelecek & Uzay',
      },
      {
        't': 'Felsefe',
        'i': '🧠',
        'c': const Color(0xFFFEF3C7),
        'tc': const Color(0xFF92400E),
        'd': 'Derin Düşünce',
      },
      {
        't': 'Tarih',
        'i': '📜',
        'c': const Color(0xFFF3F4F6),
        'tc': const Color(0xFF374151),
        'd': 'Geçmişin İzleri',
      },
      {
        't': 'Yazılım',
        'i': '💻',
        'c': const Color(0xFFE0F2FE),
        'tc': const Color(0xFF075985),
        'd': 'Kod ve Teknoloji',
      },
      {
        't': 'Psikoloji',
        'i': '🧘',
        'c': const Color(0xFFFCE7F3),
        'tc': const Color(0xFF9D174D),
        'd': 'Zihin Analizi',
      },
      {
        't': 'Mitoloji',
        'i': '🔱',
        'c': const Color(0xFFECFDF5),
        'tc': const Color(0xFF065F46),
        'd': 'Efsaneler',
      },
      {
        't': 'Polisiye',
        'i': '🔍',
        'c': const Color(0xFFFEF2F2),
        'tc': const Color(0xFF991B1B),
        'd': 'Gizem & Suç',
      },
      {
        't': 'Ekonomi',
        'i': '📈',
        'c': const Color(0xFFFFF7ED),
        'tc': const Color(0xFF9A3412),
        'd': 'Para ve Finans',
      },
      {
        't': 'Şiir',
        'i': '✒️',
        'c': const Color(0xFFF5F3FF),
        'tc': const Color(0xFF6D28D9),
        'd': 'Duygu Dünyası',
      },
      {
        't': 'Biyografi',
        'i': '👤',
        'c': const Color(0xFFF0F9FF),
        'tc': const Color(0xFF0369A1),
        'd': 'Yaşam Öyküleri',
      },
      {
        't': 'Sanat',
        'i': '🎨',
        'c': const Color(0xFFFAF5FF),
        'tc': const Color(0xFF7E22CE),
        'd': 'Estetik Bakış',
      },
      {
        't': 'Sağlık',
        'i': '🍎',
        'c': const Color(0xFFECFDF5),
        'tc': const Color(0xFF047857),
        'd': 'Yaşam Kalitesi',
      },
      {
        't': 'Din',
        'i': '🌙',
        'c': const Color(0xFFFDF2F8),
        'tc': const Color(0xFF9D174D),
        'd': 'İnanç & Kültür',
      },
      {
        't': 'Korku',
        'i': '👻',
        'c': const Color(0xFFF8FAFC),
        'tc': const Color(0xFF1E293B),
        'd': 'Ürpertici Hikayeler',
      },
      {
        't': 'Çocuk',
        'i': '🎈',
        'c': const Color(0xFFFFFBEB),
        'tc': const Color(0xFFB45309),
        'd': 'Küçük Okurlar',
      },
      {
        't': 'Mutfak',
        'i': '👨‍🍳',
        'c': const Color(0xFFFFF1F2),
        'tc': const Color(0xFFE11D48),
        'd': 'Yemek Kültürü',
      },
      {
        't': 'Macera',
        'i': '🤠',
        'c': const Color(0xFFF0FDFA),
        'tc': const Color(0xFF0F766E),
        'd': 'Sürükleyici Yolculuk',
      },
      {
        't': 'Eğitim',
        'i': '🎓',
        'c': const Color(0xFFEFF6FF),
        'tc': const Color(0xFF1D4ED8),
        'd': 'Sürekli Gelişim',
      },
      {
        't': 'Hukuk',
        'i': '⚖️',
        'c': const Color(0xFFF9FAFB),
        'tc': const Color(0xFF4B5563),
        'd': 'Adalet & Kanun',
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Padding(
          padding: EdgeInsets.only(left: 8.0),
          child: Text(
            'Kategoriler',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w900,
              fontSize: 28,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Arama çubuğu
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: '20+ kategori arasında ara...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ),
          ),

          // Grid kategoriler
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 0.85,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final item = categories[index];
                return _buildCategoryCard(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(Map<String, dynamic> item) {
    return Container(
      decoration: BoxDecoration(
        color: item['c'],
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(item['i'], style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text(
            item['t'],
            style: TextStyle(
              color: item['tc'],
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item['d'],
            textAlign: TextAlign.center,
            style: TextStyle(
              color: (item['tc'] as Color).withOpacity(0.6),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
