import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final query = 'subject:adventure+fiction';
  final url = Uri.parse('https://www.googleapis.com/books/v1/volumes?q=\$query&maxResults=20');
  
  try {
    print('Fetching from \$url');
    final response = await http.get(url);
    print('Status Code: \${response.statusCode}');
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final items = data['items'] as List?;
      print('Found \${items?.length ?? 0} items');
      if (items != null && items.isNotEmpty) {
        print('First item title: \${items[0]["volumeInfo"]["title"]}');
      }
    } else {
      print('Error body: \${response.body}');
    }
  } catch (e) {
    print('Exception: \$e');
  }
}
