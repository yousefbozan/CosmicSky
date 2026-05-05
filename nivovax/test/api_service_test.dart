import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nivovax/services/api_service.dart';

void main() {
  group('ApiService.getBookText', () {
    test('returns raw string body when API returns direct string', () async {
      final client = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode('Bu bir test metnidir.'),
          200,
          headers: {'content-type': 'text/plain; charset=utf-8'},
        );
      });

      final text = await ApiService.getBookText('123', client: client);

      expect(text, 'Bu bir test metnidir.');
    });

    test('returns text field from JSON map response', () async {
      final client = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(json.encode({'text': 'Doğrudan text alanı.'})),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final text = await ApiService.getBookText('123', client: client);

      expect(text, 'Doğrudan text alanı.');
    });

    test('returns content field from JSON map response', () async {
      final client = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(json.encode({'content': 'Content alanı geldi.'})),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final text = await ApiService.getBookText('123', client: client);

      expect(text, 'Content alanı geldi.');
    });

    test('returns joined pages when JSON contains pages array', () async {
      final client = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(
            json.encode({
              'pages': ['Birinci paragraf.', 'İkinci paragraf.'],
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final text = await ApiService.getBookText('123', client: client);

      expect(text, 'Birinci paragraf.\n\nİkinci paragraf.');
    });

    test('returns empty string on non-200 response', () async {
      final client = MockClient((request) async {
        return http.Response('Not found', 404);
      });

      final text = await ApiService.getBookText('123', client: client);

      expect(text, '');
    });
  });
}
