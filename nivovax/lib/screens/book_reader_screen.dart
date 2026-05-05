import 'package:flutter/material.dart';

class BookReaderScreen extends StatefulWidget {
  final String title;
  final String content;

  const BookReaderScreen({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  State<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen> {
  double _fontSize = 18;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFF6366F1),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_increase),
            onPressed: () {
              setState(() {
                _fontSize = (_fontSize + 2).clamp(14, 28);
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_decrease),
            onPressed: () {
              setState(() {
                _fontSize = (_fontSize - 2).clamp(14, 28);
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Text(
          widget.content.isEmpty ? 'İçerik yok.' : widget.content,
          style: TextStyle(
            fontSize: _fontSize,
            height: 1.8,
            fontFamily: 'Georgia',
            color: const Color(0xFF1F2937),
          ),
        ),
      ),
    );
  }
}
