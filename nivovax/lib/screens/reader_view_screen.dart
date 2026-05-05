import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

class ReaderViewScreen extends StatefulWidget {
  final Book book;

  const ReaderViewScreen({super.key, required this.book});

  @override
  State<ReaderViewScreen> createState() => _ReaderViewScreenState();
}

class _ReaderViewScreenState extends State<ReaderViewScreen> {
  final ScrollController _scrollController = ScrollController();
  double _fontSize = 18.0;
  String _fontFamily = 'Georgia';
  bool _isDarkMode = false;
  bool _showControls = true;
  bool _isLoading = true;
  String _remoteText = '';
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _initializeReader();
    _scrollController.addListener(_saveScrollPosition);
  }

  Future<void> _initializeReader() async {
    final prefs = await SharedPreferences.getInstance();
    final fontSize = prefs.getDouble('reader_font_size') ?? 18.0;
    final fontFamily = prefs.getString('reader_font_family') ?? 'Georgia';
    final isDarkMode = prefs.getBool('reader_dark_mode') ?? false;
    String remoteText = '';
    String? loadError;

    // Firestore'dan içerik al
    if (widget.book.sayfalar.isEmpty) {
      // Önce tamIcerik'i dene, yoksa icerik'i kullan
      remoteText = widget.book.tamIcerik.isNotEmpty
          ? widget.book.tamIcerik
          : widget.book.icerik;
    }

    if (!mounted) return;

    setState(() {
      _fontSize = fontSize;
      _fontFamily = fontFamily;
      _isDarkMode = isDarkMode;
      _remoteText = remoteText;
      _loadError = loadError;
      _isLoading = false;
    });

    // Son kalınan pozisyona git
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final savedOffset =
          prefs.getDouble('last_scroll_${widget.book.id}') ?? 0.0;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(savedOffset);
      }
    });
  }

  void _saveScrollPosition() {
    if (_scrollController.hasClients) {
      SharedPreferences.getInstance().then((prefs) {
        prefs.setDouble(
          'last_scroll_${widget.book.id}',
          _scrollController.offset,
        );
      });
    }
  }

  Future<void> _saveFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('reader_font_size', size);
  }

  Future<void> _saveFontFamily(String family) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('reader_font_family', family);
  }

  Future<void> _saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reader_dark_mode', isDark);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color bgColor = _isDarkMode
        ? const Color(0xFF111111)
        : const Color(0xFFF6F7FC);
    final Color textColor = _isDarkMode
        ? Colors.white.withValues(alpha: 0.92)
        : const Color(0xFF202B3A);

    final List<String> content = widget.book.sayfalar.isNotEmpty
        ? widget.book.sayfalar
        : _remoteText
              .split('\n\n')
              .where((line) => line.trim().isNotEmpty)
              .toList();

    return Scaffold(
      backgroundColor: bgColor,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.book_outlined,
                      size: 56,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _loadError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                      ),
                      child: const Text('Geri Dön'),
                    ),
                  ],
                ),
              ),
            )
          : Stack(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _showControls = !_showControls),
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 100, 24, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.book.title,
                          style: TextStyle(
                            fontSize: _fontSize + 8,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            fontFamily: _fontFamily,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.book.author,
                          style: TextStyle(
                            fontSize: _fontSize - 2,
                            color: textColor.withValues(alpha: 0.72),
                            fontFamily: _fontFamily,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ...content.map(
                          (paragraph) => Padding(
                            padding: const EdgeInsets.only(bottom: 22),
                            child: Text(
                              paragraph.trim(),
                              style: TextStyle(
                                color: textColor,
                                fontSize: _fontSize,
                                height: 1.9,
                                fontFamily: _fontFamily,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showControls) _buildTopBar(context),
                if (_showControls) _buildBottomSettings(bgColor, textColor),
              ],
            ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top,
          bottom: 10,
        ),
        decoration: BoxDecoration(
          color: _isDarkMode
              ? Colors.black.withValues(alpha: 0.8)
              : Colors.white.withValues(alpha: 0.9),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton(
              icon: Icon(
                Icons.close_rounded,
                color: _isDarkMode ? Colors.white : Colors.black87,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            const Spacer(),
            Text(
              widget.book.title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _isDarkMode ? Colors.white : Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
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

  Widget _buildBottomSettings(Color bgColor, Color textColor) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: _isDarkMode
              ? Colors.black.withValues(alpha: 0.9)
              : Colors.white.withValues(alpha: 0.95),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
            ),
          ],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text(
                  'A',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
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
                const Text(
                  'A',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownMenu<String>(
              initialSelection: _fontFamily,
              onSelected: (String? value) {
                if (value != null) {
                  setState(() => _fontFamily = value);
                  _saveFontFamily(value);
                }
              },
              dropdownMenuEntries: const [
                DropdownMenuEntry(value: 'Georgia', label: 'Georgia'),
                DropdownMenuEntry(value: 'Roboto', label: 'Roboto'),
                DropdownMenuEntry(value: 'Open Sans', label: 'Open Sans'),
                DropdownMenuEntry(value: 'Lato', label: 'Lato'),
              ],
              label: const Text('Yazı Tipi'),
              width: double.infinity,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildThemeOption(false, 'Gündüz', Colors.white, Colors.black),
                _buildThemeOption(
                  true,
                  'Gece',
                  const Color(0xFF1A1A1A),
                  Colors.white,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(bool isDark, String label, Color bg, Color text) {
    final isSelected = _isDarkMode == isDark;
    return GestureDetector(
      onTap: () {
        setState(() => _isDarkMode = isDark);
        _saveDarkMode(isDark);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(
            color: isSelected
                ? const Color(0xFF6366F1)
                : Colors.grey.withValues(alpha: 0.3),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(color: text, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
