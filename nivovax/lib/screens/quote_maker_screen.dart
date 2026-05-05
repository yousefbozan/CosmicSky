import 'package:flutter/material.dart';
import '../services/post_service.dart';
import '../services/auth_service.dart';
import '../l10n/app_localizations.dart';

class QuoteMakerScreen extends StatefulWidget {
  const QuoteMakerScreen({super.key});

  @override
  State<QuoteMakerScreen> createState() => _QuoteMakerScreenState();
}

class _QuoteMakerScreenState extends State<QuoteMakerScreen> {
  final TextEditingController _quoteController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final AuthService _authService = AuthService();

  int _selectedGradientIndex = 0;
  TextAlign _textAlign = TextAlign.center;

  final List<List<Color>> _gradients = [
    [const Color(0xFF6366F1), const Color(0xFFAD76FF)],
    [const Color(0xFFF43F5E), const Color(0xFFFB923C)],
    [const Color(0xFF10B981), const Color(0xFF3B82F6)],
    [const Color(0xFF1F2937), const Color(0xFF4B5563)],
    [const Color(0xFFFCE7F3), const Color(0xFFFDF2F8)], // Light
  ];

  Future<void> _saveQuote() async {
    // Misafir kullanıcı kontrolü
    if (_authService.isGuest) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Bu özelliği kullanmak için lütfen üye olun veya giriş yapın!',
            ),
            backgroundColor: Color(0xFF6366F1),
          ),
        );
        // Giriş sayfasına yönlendir
        Navigator.pushReplacementNamed(context, '/login');
      }
      return;
    }

    if (_quoteController.text.isEmpty) return;

    try {
      await PostService().createPost(
        quoteText: _quoteController.text.trim(),
        bookTitle: _authorController.text.trim(),
        bookAuthor: _authorController.text.trim(),
      );

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n?.translate('quote_shared') ??
                  'Alıntınız başarıyla paylaşıldı. 🚀',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLight = _selectedGradientIndex == 4;
    final textColor = isLight ? Colors.black87 : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.translate('share_quote') ?? 'Alıntı Oluştur'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 350,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _gradients[_selectedGradientIndex],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: _gradients[_selectedGradientIndex].first.withValues(
                      alpha: 0.3,
                    ),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.format_quote_rounded,
                    color: Colors.white60,
                    size: 40,
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _quoteController.text.isEmpty
                            ? 'Buraya harika bir alıntı yaz bro...'
                            : _quoteController.text,
                        textAlign: _textAlign,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _authorController.text.isEmpty
                          ? ''
                          : '- ${_authorController.text}',
                      textAlign: _textAlign,
                      style: TextStyle(
                        color: textColor.withValues(alpha: 0.8),
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: _quoteController,
              onChanged: (_) => setState(() {}),
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Alıntı',
                hintText: 'Kitaptan bir söz...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _authorController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Yazar / Kitap',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 24),
            const Text(
              'Arka Plan Seç',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _gradients.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => setState(() => _selectedGradientIndex = index),
                    child: Container(
                      width: 50,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: _gradients[index]),
                        shape: BoxShape.circle,
                        border: _selectedGradientIndex == index
                            ? Border.all(color: Colors.black, width: 2)
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 40),

            ElevatedButton.icon(
              onPressed: _saveQuote,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              icon: const Icon(Icons.cloud_upload_rounded),
              label: const Text('Akışta Paylaş'),
            ),
          ],
        ),
      ),
    );
  }
}
