import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../services/ai/groq_service.dart';
import '../book_reader_screen.dart';

class AiBookSummaryScreen extends StatefulWidget {
  final String title;
  final String author;
  final Book? existingBook;

  const AiBookSummaryScreen({
    super.key,
    required this.title,
    required this.author,
    this.existingBook,
  });

  @override
  State<AiBookSummaryScreen> createState() => _AiBookSummaryScreenState();
}

class _AiBookSummaryScreenState extends State<AiBookSummaryScreen> {
  final GroqService _groqService = GroqService();
  String? _summary;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    try {
      final summary = await _groqService.summarizeBook(widget.title, widget.author);
      if (mounted) {
        setState(() {
          _summary = summary;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = "Özet yüklenirken bir hata oluştu.";
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _startReading() async {
    Book bookToRead;

    if (widget.existingBook != null && 
        (widget.existingBook!.tamIcerik.length >= 1000 || widget.existingBook!.icerik.length >= 1000)) {
      bookToRead = widget.existingBook!;
    } else {
      // İçerik yetersiz veya kitap yok, AI ile oluştur
      setState(() {
        _isLoading = true;
        _summary = "Kitap içeriği hazırlanıyor, lütfen bekleyin...";
      });

      try {
        final content = await _groqService.generateBookContent(widget.title, widget.author);
        
        bookToRead = widget.existingBook?.copyWith(
          tamIcerik: content,
          icerik: content,
        ) ?? Book(
          id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
          kitapAdi: widget.title,
          yazar: widget.author,
          coverUrl: '',
          icerik: content,
          tamIcerik: content,
          kategori: 'AI Seçimi',
          sayfaSayisi: (content.length / 500).ceil(),
          sayfalar: [content],
          onizlemeLinki: '',
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("İçerik oluşturulurken bir hata oluştu.")),
        );
        setState(() => _isLoading = false);
        return;
      }
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BookReaderScreen(
            title: bookToRead.kitapAdi,
            content: bookToRead.tamIcerik.isNotEmpty ? bookToRead.tamIcerik : bookToRead.icerik,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFF6366F1)),
                  const SizedBox(height: 20),
                  Text(
                    _summary ?? "AI Özet hazırlıyor...",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.auto_awesome, color: Color(0xFF6366F1)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              widget.author,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    "Kitap Özeti",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6366F1),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _summary ?? "",
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _startReading,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Okumaya Başla",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "Vazgeç",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
