import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

class EBookReaderScreen extends StatefulWidget {
  final Book book;

  const EBookReaderScreen({super.key, required this.book});

  @override
  State<EBookReaderScreen> createState() => _EBookReaderScreenState();
}

class _EBookReaderScreenState extends State<EBookReaderScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  double _fontSize = 18.0;
  bool _isDarkMode = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadSettings();
  }

  // Ayarları ve son kalınan sayfayı yükle
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _fontSize = prefs.getDouble('reader_font_size') ?? 18.0;
      _isDarkMode = prefs.getBool('reader_dark_mode') ?? false;
      _currentPage = prefs.getInt('last_page_${widget.book.id}') ?? 0;
    });

    // Sayfa yüklendikten sonra kalınan yere git
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients) {
        _pageController.jumpToPage(_currentPage);
      }
    });
  }

  // Son kalınan sayfayı kaydet
  Future<void> _saveCurrentPage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_page_${widget.book.id}', page);
  }

  // Font boyutunu kaydet
  Future<void> _saveFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('reader_font_size', size);
  }

  // Dark mode ayarını kaydet
  Future<void> _saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reader_dark_mode', isDark);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color bgColor = _isDarkMode
        ? const Color(0xFF121212)
        : const Color(0xFFFDFBF7);
    final Color textColor = _isDarkMode
        ? Colors.white.withValues(alpha: 0.9)
        : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // OKUMA ALANI
          GestureDetector(
            onTap: () => setState(() => _showControls = !_showControls),
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.book.pages.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
                _saveCurrentPage(index);
              },
              itemBuilder: (context, index) {
                return _buildPageContent(widget.book.pages[index], textColor);
              },
            ),
          ),

          // ÜST KONTROLLER
          if (_showControls) _buildTopBar(context),

          // ALT KONTROLLER
          if (_showControls) _buildBottomControls(bgColor, textColor),

          // SAYFA NUMARASI (Her zaman görünür veya kontrollere bağlı)
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.4,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_currentPage + 1} / ${widget.book.pages.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageContent(String content, Color textColor) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 80, 24, 80),
      child: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Text(
            content,
            textAlign: TextAlign.justify,
            style: TextStyle(
              color: textColor,
              fontSize: _fontSize,
              height: 1.6,
              fontFamily: 'Georgia', // E-kitaplar için ideal font
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
        decoration: BoxDecoration(
          color: _isDarkMode ? Colors.black87 : Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: Row(
          children: [
            IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: _isDarkMode ? Colors.white : Colors.black87,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            Expanded(
              child: Text(
                widget.book.title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: Icon(
                _isDarkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                color: _isDarkMode ? Colors.amber : Colors.indigo,
              ),
              onPressed: () {
                setState(() => _isDarkMode = !_isDarkMode);
                _saveDarkMode(_isDarkMode);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls(Color bgColor, Color textColor) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _isDarkMode ? Colors.black87 : Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.text_fields_rounded, size: 16),
                Expanded(
                  child: Slider(
                    value: _fontSize,
                    min: 14.0,
                    max: 32.0,
                    activeColor: const Color(0xFF6366F1),
                    onChanged: (value) {
                      setState(() => _fontSize = value);
                      _saveFontSize(value);
                    },
                  ),
                ),
                const Icon(Icons.text_fields_rounded, size: 24),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              "Yazı Boyutu: ${_fontSize.toInt()}",
              style: TextStyle(
                fontSize: 12,
                color: textColor.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
