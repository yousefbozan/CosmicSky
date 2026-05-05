import 'package:flutter/material.dart';
import 'package:nivovax/data/book_categories.dart';
import '../services/DBHelper.dart';

class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  // HATAYI ÇÖZEN SATIR: Controller eklendi
  final _imageUrlController = TextEditingController();
  double _progress = 0;
  String _categoryId = 'diger';

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Yeni Kitap Ekle",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Kitap Bilgileri",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6366F1),
              ),
            ),
            const SizedBox(height: 20),

            // Kitap Adı Input
            _buildTextField(_titleController, "Kitap Adı", Icons.book_outlined),
            const SizedBox(height: 15),

            // Yazar Input
            _buildTextField(_authorController, "Yazar", Icons.person_outline),
            const SizedBox(height: 15),

            // Kapak Resmi URL Input (YENİ EKLENDİ)
            _buildTextField(
              _imageUrlController,
              "Kapak Resmi URL (İnternet Linki)",
              Icons.image_outlined,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _categoryId,
              decoration: InputDecoration(
                labelText: 'Kitap türü (radar grafiği için)',
                prefixIcon: const Icon(
                  Icons.category_outlined,
                  color: Color(0xFF6366F1),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              items: allBookCategories
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.id,
                      child: Text('${c.emoji} ${c.title}'),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _categoryId = v);
              },
            ),
            const SizedBox(height: 30),

            // İlerleme Slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Okuma İlerlemesi",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  "%${_progress.toInt()}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6366F1),
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            Slider(
              value: _progress,
              max: 100,
              divisions: 100,
              activeColor: const Color(0xFF6366F1),
              inactiveColor: Colors.grey.shade200,
              onChanged: (value) => setState(() => _progress = value),
            ),

            const SizedBox(height: 40),

            // Kaydet Butonu
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 5,
                ),
                onPressed: () async {
                  // Kontrol: Başlık, Yazar ve URL boş değilse
                  if (_titleController.text.isNotEmpty &&
                      _authorController.text.isNotEmpty &&
                      _imageUrlController.text.isNotEmpty) {
                    // DBHelper entegrasyonu
                    await DBHelper().addBook(
                      _titleController.text,
                      _authorController.text,
                      _imageUrlController.text,
                      category: _categoryId,
                    );

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Kitap kütüphaneye eklendi!"),
                          backgroundColor: Colors.green,
                        ),
                      );
                      Navigator.pop(context); // Sayfayı kapat
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Lütfen tüm alanları (URL dahil) eksiksiz doldurun.",
                        ),
                      ),
                    );
                  }
                },
                child: const Text(
                  "Kütüphaneye Ekle",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF6366F1)),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade100),
        ),
      ),
    );
  }
}
