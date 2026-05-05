import 'package:flutter/material.dart';

enum InfoType { privacy, about, contact }

class InfoScreen extends StatelessWidget {
  final InfoType type;
  const InfoScreen({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    String title = '';
    String content = '';
    IconData icon = Icons.info_outline;

    switch (type) {
      case InfoType.privacy:
        title = 'Gizlilik Politikası';
        icon = Icons.security_outlined;
        content = '''
        1. Veri Toplama: Nivovax, kullanıcı deneyimini iyileştirmek için e-posta, isim ve kullanım istatistiklerini toplar.
        
        2. Veri İşleme: Kişisel verileriniz, Firebase (Google) altyapısında güvenli bir şekilde saklanır ve asla üçüncü taraflarla paylaşılmaz.
        
        3. Konum Bilgisi: Konum bilginiz sadece profilinizde şehir bilgisini göstermek için kullanılır ve saklanmaz.
        
        4. Haklarınız: Dilediğiniz zaman hesabınızı silebilir ve verilerinizin kaldırılmasını talep edebilirsiniz.
        ''';
        break;
      case InfoType.about:
        title = 'Kullanım Koşulları';
        icon = Icons.gavel_rounded;
        content = '''
        1. Hizmet Kullanımı: Nivovax, kitap okuma alışkanlıklarını takip etmek ve sosyal paylaşım yapmak için kullanılır.
        
        2. Yasaklı İçerik: Akışta hakaret, müstehcenlik veya telif haklarını ihlal eden içerik paylaşmak yasaktır.
        
        3. Hesap Güvenliği: Şifrenizin güvenliğinden siz sorumlusunuz.
        
        4. Değişiklik Hakları: Nivovax, bu koşulları dilediği zaman güncelleme hakkını saklı tutar.
        ''';
        break;
      case InfoType.contact:
        title = 'Bize Ulaşın';
        icon = Icons.contact_support_outlined;
        content = '''
        Herhangi bir sorun veya öneriniz mi var? Bize yazmaktan çekinmeyin!
        
        E-posta: ybozan183@gmail.com
        Sana en geç 24 saat içinde dönüş yapacağız.
        ''';
        break;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 60, color: const Color(0xFF6366F1)),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                content,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, height: 1.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
