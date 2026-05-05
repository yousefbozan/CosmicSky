import 'package:flutter/material.dart';

class SelectedBookDetailScreen extends StatelessWidget {
  final String title;
  final String author;
  final String icon; // Mevcut listendeki emojiler için
  final Color bgColor;

  const SelectedBookDetailScreen({
    super.key,
    required this.title,
    required this.author,
    required this.icon,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'HAFTANIN SEÇKİNİ',
          style: TextStyle(
            color: Color(0xFF6366F1),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // KİTAP İKON VE BAŞLIK KARTI
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: bgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(icon, style: const TextStyle(fontSize: 60)),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    author,
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ANALİZ VE VERİ KARTI
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📊 Haftalık İlgi Analizi',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _statItem(
                        'Arama Artışı',
                        '%84',
                        Icons.trending_up,
                        Colors.green,
                      ),
                      _statItem(
                        'Merak Eden',
                        '1.2K kişi',
                        Icons.remove_red_eye,
                        Colors.blue,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),
                  const Text(
                    'Neden Bu Hafta Okumalısın?',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF6366F1),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Bu kitap, topluluk içerisinde en çok alıntı yapılan eserler arasında. İçerdiği derin felsefi alt yapı, haftalık tartışma konumuz olan "Varoluş" ile tam bir uyum içerisinde.',
                    style: TextStyle(height: 1.5, color: Colors.black87),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // AKSİYON BUTONLARI
            Row(
              children: [
                Expanded(
                  child: _actionButton(
                    'Hemen Oku',
                    const Color(0xFF6366F1),
                    Colors.white,
                    Icons.menu_book_rounded,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _actionButton(
                    'Kütüphaneye Ekle',
                    Colors.white,
                    const Color(0xFF6366F1),
                    Icons.add_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _actionButton(String text, Color bg, Color textCol, IconData icon) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF6366F1)),
        boxShadow: [
          BoxShadow(
            color: bg.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: textCol, size: 20),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(color: textCol, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
