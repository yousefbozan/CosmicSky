import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nivovax/models/message_model.dart';

void main() {
  group('MessageModel', () {
    test('toMap and fromMap preserve text payload', () {
      final timestamp = Timestamp.fromDate(
        DateTime.parse('2026-04-19T12:34:56Z'),
      );
      final model = MessageModel(
        senderId: 'sender1',
        receiverId: 'receiver1',
        text: 'Merhaba',
        timestamp: timestamp,
      );

      final map = model.toMap();
      final restored = MessageModel.fromMap(map);

      expect(restored.senderId, 'sender1');
      expect(restored.receiverId, 'receiver1');
      expect(restored.text, 'Merhaba');
      expect(restored.timestamp, timestamp);
    });

    test('fromMap falls back to message key when text is missing', () {
      final timestamp = Timestamp.fromDate(
        DateTime.parse('2026-04-19T12:34:56Z'),
      );
      final map = {
        'senderId': 'sender2',
        'receiverId': 'receiver2',
        'message': 'Eski anahtar',
        'timestamp': timestamp,
      };

      final restored = MessageModel.fromMap(map);

      expect(restored.text, 'Eski anahtar');
      expect(restored.senderId, 'sender2');
      expect(restored.receiverId, 'receiver2');
      expect(restored.timestamp, timestamp);
    });
  });
}
