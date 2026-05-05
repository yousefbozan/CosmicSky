import 'dart:convert';
import 'package:encrypt/encrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

class SecurityService {
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal();

  final _storage = const FlutterSecureStorage();
  
  // Master Anahtar (Kullanıcıya bildirilecek olan şifre ile türetilir)
  // Gerçek uygulamada bu şifre kullanıcı tarafından belirlenir.
  static const String _defaultMasterPassword = 'Nivovax2026!Master';
  
  Key? _key;
  final _iv = IV.fromLength(16);

  Future<void> init() async {
    String? storedKey = await _storage.read(key: 'master_key');
    if (storedKey == null) {
      final bytes = utf8.encode(_defaultMasterPassword);
      final digest = sha256.convert(bytes);
      storedKey = base64.encode(digest.bytes);
      await _storage.write(key: 'master_key', value: storedKey);
    }
    
    _key = Key.fromBase64(storedKey);

    // Eğer groq key yoksa ve ilk çalışmaysa kaydet
    final existingGroq = await _storage.read(key: 'groq_api_key');
    if (existingGroq == null) {
      await saveSecret('groq_api_key', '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');
    }
  }

  // Uygulama Kilidi İşlemleri
  Future<bool> isAppLockEnabled() async {
    final pass = await _storage.read(key: 'app_lock_password');
    return pass != null;
  }

  Future<void> setAppLockPassword(String password) async {
    final hash = sha256.convert(utf8.encode(password)).toString();
    await _storage.write(key: 'app_lock_password', value: hash);
  }

  Future<bool> verifyAppLock(String password) async {
    final storedHash = await _storage.read(key: 'app_lock_password');
    final inputHash = sha256.convert(utf8.encode(password)).toString();
    return storedHash == inputHash;
  }

  String encryptData(String plainText) {
    if (_key == null) {
      print('❌ SecurityService: Key not initialized!');
      return plainText;
    }
    final encrypter = Encrypter(AES(_key!));
    final encrypted = encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

  String decryptData(String encryptedText) {
    if (_key == null) {
      print('❌ SecurityService: Key not initialized!');
      return encryptedText;
    }
    try {
      final encrypter = Encrypter(AES(_key!));
      final decrypted = encrypter.decrypt64(encryptedText, iv: _iv);
      return decrypted;
    } catch (e) {
      print('❌ SecurityService Decryption Error: $e');
      return "DECRYPTION_ERROR";
    }
  }

  // API Anahtarlarını güvenli sakla
  Future<void> saveSecret(String key, String value) async {
    await _storage.write(key: key, value: encryptData(value));
  }

  Future<String?> getSecret(String key) async {
    final encrypted = await _storage.read(key: key);
    if (encrypted == null) return null;
    return decryptData(encrypted);
  }
}
