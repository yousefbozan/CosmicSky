import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nivovax/services/DBHelper.dart'; // Veritabanı yardımı için

class TrendingBookDetailScreen extends StatefulWidget {
  final int? id; // Veritabanı ID'si
  final String title;
  final String author;
  final String imageUrl;
  final int progress; // Mevcut ilerleme durumu
  final String? notes; // Veritabanından gelen notlar

  const TrendingBookDetailScreen({
    super.key,
    this.id,
    required this.title,
    required this.author,
    required this.imageUrl,
    this.progress = 0,
    this.notes,
  });

  @override
  State<TrendingBookDetailScreen> createState() =>
      _TrendingBookDetailScreenState();
}

class _TrendingBookDetailScreenState extends State<TrendingBookDetailScreen> {
  late double _currentProgress;
  late TextEditingController _notesController;
  final TextEditingController _pageInputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentProgress = widget.progress.toDouble();
    _notesController = TextEditingController(text: widget.notes ?? "");
  }

  @override
  void dispose() {
    _notesController.dispose();
    _pageInputController.dispose();
    super.dispose();
  }

  // Veritabanı ilerleme güncelleme fonksiyonu
  Future<void> _updateBookProgress(int value) async {
    if (widget.id != null) {
      // Değerin 0-100 arasında olduğundan emin olalım
      int finalValue = value.clamp(0, 100);
      await DBHelper().updateProgress(widget.id!, finalValue);

      setState(() {
        _currentProgress = finalValue.toDouble();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("İlerleme kaydedildi."),
            backgroundColor: Color(0xFF6366F1),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } else {
      _showErrorSnackBar();
    }
  }

  // Manuel input ile güncelleme
  void _handleManualUpdate() {
    int? newVal = int.tryParse(_pageInputController.text);
    if (newVal != null) {
      _updateBookProgress(newVal);
      _pageInputController.clear();
      FocusScope.of(context).unfocus(); // Klavyeyi kapat
    }
  }

  // Notları kaydetme fonksiyonu
  void _saveNotes(String notes) async {
    if (widget.id != null) {
      await DBHelper().updateBookNotes(widget.id!, notes);
    }
  }

  void _showErrorSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Önce kitabı kütüphanene eklemelisin!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: CachedNetworkImage(
            imageUrl: 'https://i.ibb.co/vzS8nN7/dragon-logo.png',
            width: 40,
            errorWidget: (context, url, error) =>
                const Icon(Icons.menu_book, color: Color(0xFF6366F1)),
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
          IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.black, size: 30),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildSearchBar(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // GERİ DÖN BUTONU
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.arrow_back,
                          size: 20,
                          color: Color(0xFF6366F1),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Ana Sayfaya Dön',
                          style: TextStyle(
                            color: Color(0xFF6366F1),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ANA KİTAP KARTI
                  _buildMainBookCard(),

                  const SizedBox(height: 20),

                  // NOTLAR BÖLÜMÜ
                  _buildNotesSection(),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainBookCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CachedNetworkImage(
                imageUrl: widget.imageUrl,
                height: 250,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 250,
                  color: Colors.grey.shade100,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 250,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.book, size: 50, color: Colors.grey),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildBadge('Kitap Detayı'),
          const SizedBox(height: 15),
          Text(
            widget.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            widget.author,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 25),

          // İlerleme Başlığı ve Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Okuma İlerlemesi",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                "%${_currentProgress.toInt()}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6366F1),
                ),
              ),
            ],
          ),
          _buildProgressSlider(),

          const SizedBox(height: 20),

          // Manuel Sayfa Girişi
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _pageInputController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "Yüzde gir...",
                    filled: true,
                    fillColor: const Color(0xFFF8F9FE),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _handleManualUpdate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                    horizontal: 20,
                  ),
                ),
                child: const Text(
                  "Güncelle",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Kitap Notlarım",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
              ),
            ],
          ),
          child: TextField(
            controller: _notesController,
            maxLines: 5,
            style: const TextStyle(fontSize: 14, height: 1.5),
            decoration: const InputDecoration(
              hintText: "Notlarınızı buraya ekleyin...",
              hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
              border: InputBorder.none,
            ),
            onChanged: (value) => _saveNotes(value),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSlider() {
    return Slider(
      value: _currentProgress,
      min: 0,
      max: 100,
      activeColor: const Color(0xFF6366F1),
      inactiveColor: const Color(0xFFEEF2FF),
      divisions: 100,
      label: "%${_currentProgress.round()}",
      onChanged: (double value) {
        setState(() => _currentProgress = value);
      },
      onChangeEnd: (double value) {
        _updateBookProgress(value.toInt());
      },
    );
  }

  Widget _buildBadge(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFEEF2FF),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Color(0xFF6366F1),
        fontWeight: FontWeight.bold,
        fontSize: 11,
      ),
    ),
  );

  Widget _buildSearchBar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const TextField(
        decoration: InputDecoration(
          icon: Icon(Icons.search, color: Colors.grey),
          hintText: 'Ara...',
          border: InputBorder.none,
        ),
      ),
    ),
  );
}
