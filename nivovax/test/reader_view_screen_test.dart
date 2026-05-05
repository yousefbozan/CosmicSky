import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nivovax/models/book.dart';
import 'package:nivovax/screens/reader_view_screen.dart';

void main() {
  testWidgets('ReaderViewScreen shows book title and text content', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    final book = Book(
      id: 'book1',
      kitapAdi: 'Test Kitabı',
      yazar: 'Test Yazar',
      coverUrl: '',
      icerik: 'Test açıklaması',
      sayfaSayisi: 2,
      sayfalar: ['Birinci paragraf.', 'İkinci paragraf.'],
      kategori: '',
    );

    await tester.pumpWidget(MaterialApp(home: ReaderViewScreen(book: book)));

    await tester.pumpAndSettle();

    expect(find.text('Test Kitabı'), findsWidgets);
    expect(find.text('Birinci paragraf.'), findsOneWidget);
    expect(find.text('İkinci paragraf.'), findsOneWidget);
  });
}
