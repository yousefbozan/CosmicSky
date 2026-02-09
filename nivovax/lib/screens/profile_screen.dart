import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // AYARLAR MENÜSÜNÜ AÇAN FONKSİYON
  void _showSettingsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // HATA BURADAYDI: .only(bottom: 20) olarak düzelttik
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              _settingsTile(
                Icons.notifications_none_rounded,
                'Bildirim Ayarları',
                Colors.blue,
                () {},
              ),
              _settingsTile(
                Icons.lock_outline_rounded,
                'Gizlilik ve Güvenlik',
                Colors.green,
                () {},
              ),
              _settingsTile(
                Icons.language_rounded,
                'Dil Seçenekleri',
                Colors.orange,
                () {},
              ),
              _settingsTile(
                Icons.help_outline_rounded,
                'Yardım Merkezi',
                Colors.purple,
                () {},
              ),
              const Divider(),
              _settingsTile(Icons.logout_rounded, 'Çıkış Yap', Colors.red, () {
                Navigator.pop(context);
                // Çıkış işlemleri buraya
              }),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _settingsTile(
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Profilim',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () => _showSettingsMenu(context), // BURADA ÇAĞIRIYORUZ
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // PROFİL ÜST ALANI
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF6366F1),
                        width: 2,
                      ),
                    ),
                    child: const CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(
                        'https://i.pravatar.cc/150?u=zeynep',
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Zeynep Yılmaz',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    '@zeynepy',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            ),

            // İSTATİSTİKLER
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatCard(
                    'Okunan',
                    '42',
                    Colors.blue.shade50,
                    Colors.blue,
                  ),
                  _buildStatCard(
                    'Takipçi',
                    '1.2k',
                    Colors.purple.shade50,
                    Colors.purple,
                  ),
                  _buildStatCard(
                    'Puan',
                    '2845',
                    Colors.orange.shade50,
                    Colors.orange,
                  ),
                ],
              ),
            ),

            // OKUDUĞUM KİTAPLAR BAŞLIĞI
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Okuduğum Kitaplar',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  TextButton(onPressed: () {}, child: const Text('Tümünü Gör')),
                ],
              ),
            ),

            // KİTAP LİSTESİ
            _buildBookItem(
              'Sessizliğin Şiirleri',
              'Elif Şafak',
              '85%',
              Colors.amber.shade100,
            ),
            _buildBookItem(
              'Gökyüzü Yolcuları',
              'Jules Verne',
              '100%',
              Colors.blue.shade100,
            ),
            _buildBookItem(
              'Zamanın İzi',
              'İlber Ortaylı',
              '30%',
              Colors.green.shade100,
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Önceki _buildStatCard ve _buildBookItem fonksiyonlarını buraya eklemeyi unutma bro (Aynısı kalacak)
  Widget _buildStatCard(
    String label,
    String value,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildBookItem(
    String title,
    String author,
    String progress,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 70,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.book, color: Colors.white),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  author,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              progress,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
