import 'package:flutter/material.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Kütüphanem',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            labelColor: Color(0xFF6366F1),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF6366F1),
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Okuyorum'),
              Tab(text: 'İstek Listesi'),
              Tab(text: 'Bitenler'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildReadingNowList(),
            _buildWishlist(),
            _buildCompletedList(),
          ],
        ),
      ),
    );
  }

  // 1. ŞU AN OKUNANLAR (İlerleme Çubuğu ile)
  Widget _buildReadingNowList() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildLibraryBookCard(
          "Suç ve Ceza",
          "Dostoyevski",
          "https://images.unsplash.com/photo-1544947950-fa07a98d237f?q=80&w=1000",
          progress: 0.65,
          pageInfo: "342 / 520 sayfa",
        ),
        _buildLibraryBookCard(
          "1984",
          "George Orwell",
          "https://images.unsplash.com/photo-1543002588-bfa74002ed7e?q=80&w=1000",
          progress: 0.20,
          pageInfo: "64 / 320 sayfa",
        ),
      ],
    );
  }

  // 2. İSTEK LİSTESİ
  Widget _buildWishlist() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildLibraryBookCard(
          "Sefiller",
          "Victor Hugo",
          "https://images.unsplash.com/photo-1589829085413-56de8ae18c73?q=80&w=1000",
          isWishlist: true,
        ),
      ],
    );
  }

  // 3. BİTENLER
  Widget _buildCompletedList() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildLibraryBookCard(
          "Küçük Prens",
          "Antoine de Saint-Exupéry",
          "https://images.unsplash.com/photo-1512820790803-83ca734da794?q=80&w=1000",
          isCompleted: true,
        ),
      ],
    );
  }

  // ORTAK KİTAP KARTI TASARIMI
  Widget _buildLibraryBookCard(
    String title,
    String author,
    String img, {
    double? progress,
    String? pageInfo,
    bool isWishlist = false,
    bool isCompleted = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(20),
            ),
            child: Image.network(
              img,
              width: 80,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(15),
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

                  const SizedBox(height: 10),
                  if (progress != null) ...[
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey.shade200,
                      color: const Color(0xFF6366F1),
                      minHeight: 6,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      pageInfo!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                  if (isWishlist)
                    const Text(
                      "📌 Listeye Eklendi",
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (isCompleted)
                    const Text(
                      "✅ Okundu",
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const Icon(Icons.more_vert, color: Colors.grey),
          const SizedBox(width: 10),
        ],
      ),
    );
  }
}
