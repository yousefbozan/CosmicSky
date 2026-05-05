import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/book_service.dart';
import '../models/book.dart';
import 'book_detail_screen.dart';
import 'package:shimmer/shimmer.dart';

Widget _buildShimmerLoading() {
  return ListView.builder(
    padding: const EdgeInsets.all(20),
    itemCount: 6, // 6 tane hayalet kart gösterelim
    itemBuilder: (context, index) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 120,
          child: Row(
            children: [
              Container(
                width: 90,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 20,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 8),
                    Container(width: 100, height: 15, color: Colors.white),
                    const Spacer(),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Container(
                        width: 70,
                        height: 30,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class SearchResultScreen extends StatelessWidget {
  final String query;
  const SearchResultScreen({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    final BookService bookService = BookService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text('"$query" Sonuçları'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: bookService.searchBooks(query),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Eski mavi halka gitti, yerine şık shimmer geldi.
            return _buildShimmerLoading();
          }

          final booksData = snapshot.data ?? [];
          if (booksData.isEmpty) {
            return const Center(child: Text("Sonuç bulunamadı."));
          }

          final books = booksData.map((e) => Book.fromGoogleBooks(e)).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return _buildSimpleBookCard(context, book);
            },
          );
        },
      ),
    );
  }

  // Daha önce yazdığımız kart yapısını burada da kullanıyoruz
  Widget _buildSimpleBookCard(BuildContext context, Book book) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (c) => BookDetailScreen(book: book)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: book.kapakResmi,
                width: 60,
                height: 90,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(width: 60, height: 90, color: Colors.grey[100]),
                errorWidget: (context, url, error) => Container(
                  width: 60,
                  height: 90,
                  color: Colors.grey[200],
                  child: const Icon(Icons.book, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.kitapAdi,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 2,
                  ),
                  Text(
                    book.yazar,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
