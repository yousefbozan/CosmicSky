import 'package:flutter/material.dart';
import 'package:nivovax/screens/profile_screen.dart';
import 'TrendingBookDetailScreen.dart';

// NOT: Kendi ekranların varsa bu sınıfları silebilir veya importlarını ekleyebilirsin.

void main() {
  runApp(
    const MaterialApp(home: HomeContent(), debugShowCheckedModeBanner: false),
  );
}

// =============================================================
// 1. CUSTOM DRAWER (SAĞDAN AÇILAN MENÜ)
// =============================================================
class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          bottomLeft: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFAD76FF), Color(0xFF6366F1)],
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 15),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'NIVOVAX',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'Hoş geldin bro!',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.bookmark_outline),
            title: const Text('Kaydedilenler'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Ayarlar'),
            onTap: () {},
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Çıkış Yap', style: TextStyle(color: Colors.red)),
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// =============================================================
// 2. ANA SAYFA (HOME CONTENT)
// =============================================================
class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> books = [
    {
      'title': 'Sefiller',
      'author': 'Victor Hugo',
      'icon': '📖',
      'color': Color(0xFFBBDEFB),
    },
    {
      'title': '1984',
      'author': 'George Orwell',
      'icon': '🚀',
      'color': Color(0xFFE1BEE7),
    },
    {
      'title': 'Suç ve Ceza',
      'author': 'Dostoyevski',
      'icon': '🧠',
      'color': Color(0xFFFFF9C4),
    },
    {
      'title': 'Küçük Prens',
      'author': 'A. de Saint-Exupéry',
      'icon': '✒️',
      'color': Color(0xFFFFCCBC),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      endDrawer: const CustomDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Image.network(
            'https://i.ibb.co/vzS8nN7/dragon-logo.png',
            width: 40,
          ),
        ),
        title: const Text(
          'NIVOVAX',
          style: TextStyle(
            color: Color(0xFF6366F1),
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(
                Icons.menu_rounded,
                color: Colors.black,
                size: 30,
              ),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchField(),
            _buildYourSpecialBanner(context),
            _buildSectionTitle('Kategoriler'),
            _buildYourCategoryGrid(context),
            const SizedBox(height: 30),
            _buildTrendingSectionTitle(),
            const SizedBox(height: 15),
            _buildTrendingBookCard(
              context,
              'Sessizliğin Şiirleri',
              'Nazım Hikmet',
              '145 tartışma',
              'https://images.unsplash.com/photo-1544947950-fa07a98d237f?q=80&w=1000&auto=format&fit=crop',
            ),
            _buildTrendingBookCard(
              context,
              'Aşk ve Gurur',
              'Jane Austen',
              '124 tartışma',
              'https://images.unsplash.com/photo-1543002588-bfa74002ed7e?q=80&w=1000&auto=format&fit=crop',
            ),
            const SizedBox(height: 30),
            _buildSectionTitle('Haftanın En Seçkin Kitapları'),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: books.length,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemBuilder: (context, index) => _BounceWrapper(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TrendingBookDetailScreen(
                        title: books[index]['title'],
                        author: books[index]['author'],
                        imageUrl:
                            'https://images.unsplash.com/photo-1524995997946-a1c2e315a42f?q=80&w=1000&auto=format&fit=crop',
                      ),
                    ),
                  );
                },
                child: _buildBookListItem(books[index]),
              ),
            ),
            const SizedBox(height: 30),
            _buildSectionTitle('👑 Haftanın En Seçkin Profili'),
            _buildYourWeeklyReaderCard(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- Yardımcı Widget Fonksiyonları ---
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
          ],
        ),
        child: const TextField(
          decoration: InputDecoration(
            icon: Icon(Icons.search, color: Colors.grey),
            hintText: 'Kitap, yazar veya topluluk ara...',
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  Widget _buildYourSpecialBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFAD76FF), Color(0xFF8B5CF6), Color(0xFF3B82F6)],
        ),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.4),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: Stack(
          children: [
            Positioned(
              left: -30,
              top: -30,
              child: CircleAvatar(
                radius: 80,
                backgroundColor: Colors.white.withOpacity(0.15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Okumanın sosyal bir\ndeneyime dönüştüğü dünya',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Kitaplar burada toplulukla birlikte yaşayan deneyimler.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _BounceWrapper(
                    onTap: () => _scrollController.animateTo(
                      800,
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeInOutQuart,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                            child: Text(
                              'Keşfetmeye Başla',
                              style: TextStyle(
                                color: Color(0xFF4338CA),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Container(
                            height: 30,
                            width: 1,
                            color: Colors.grey.withOpacity(0.2),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 15),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: Color(0xFF4338CA),
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYourCategoryGrid(BuildContext context) {
    final cats = [
      {
        't': 'Roman',
        'i': '📖',
        'c': '234 Kitap',
        'color': const Color(0xFFEEF2FF),
      },
      {
        't': 'Felsefe',
        'i': '🧠',
        'c': '89 Kitap',
        'color': const Color(0xFFFFF7ED),
      },
      {
        't': 'Bilim Kurgu',
        'i': '🚀',
        'c': '156 Kitap',
        'color': const Color(0xFFF5F3FF),
      },
      {
        't': 'Şiir',
        'i': '✒️',
        'c': '145 Kitap',
        'color': const Color(0xFFECFDF5),
      },
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 1.4,
      ),
      itemCount: cats.length,
      itemBuilder: (context, index) => _BounceWrapper(
        onTap: () {},
        child: Container(
          decoration: BoxDecoration(
            color: cats[index]['color'] as Color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                cats[index]['i'].toString(),
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(height: 5),
              Text(
                cats[index]['t'].toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                cats[index]['c'].toString(),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendingBookCard(
    BuildContext context,
    String title,
    String author,
    String discussions,
    String imageUrl,
  ) {
    return _BounceWrapper(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TrendingBookDetailScreen(
              title: title,
              author: author,
              imageUrl: imageUrl,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(20),
              ),
              child: Image.network(
                imageUrl,
                width: 90,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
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
                    const SizedBox(height: 5),
                    Text(
                      discussions,
                      style: const TextStyle(
                        color: Color(0xFF6366F1),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            const SizedBox(width: 15),
          ],
        ),
      ),
    );
  }

  Widget _buildBookListItem(Map<String, dynamic> book) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: book['color'],
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(book['icon'], style: const TextStyle(fontSize: 30)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book['title'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  book['author'],
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildYourWeeklyReaderCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.amber.shade100),
        ),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundImage: NetworkImage(
                'https://i.pravatar.cc/150?u=zeynep',
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Zeynep Yılmaz',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Text('@zeynepy', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _readerStat('📚', '4', 'Kitap'),
                _readerStat('💬', '12', 'Yorum'),
                _readerStat('🏆', '2845', 'Puan'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _readerStat(String emoji, String value, String label) => Column(
    children: [
      Text(emoji, style: const TextStyle(fontSize: 20)),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
    ],
  );

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(left: 20, top: 20, bottom: 15),
    child: Text(
      title,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
    ),
  );

  Widget _buildTrendingSectionTitle() => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      children: [
        Icon(Icons.trending_up_rounded, color: Color(0xFF6366F1)),
        SizedBox(width: 10),
        Text(
          'Trend Olanlar',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}

// --- Bounce Wrapper ---
class _BounceWrapper extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _BounceWrapper({required this.child, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        child: child,
      ),
    );
  }
}
