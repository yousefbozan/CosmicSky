import 'package:flutter/material.dart';

class AppController extends ChangeNotifier {
  // Kullanıcının sayfa ziyaretlerini takip eden sayaçlar
  int searchPageVisits = 0;
  int profilePageVisits = 0;
  DateTime? lastActivity;

  // Cihaz içi yönlendirme mantığı (Local Logic)
  void trackUserAction(String pageName) {
    lastActivity = DateTime.now();
    
    if (pageName == 'search') {
      searchPageVisits++;
      if (searchPageVisits >= 5) {
        _notifyLocalSuggestion("Harika keşifler yapıyorsun! Biraz da kitap okumaya ne dersin? 📖");
        searchPageVisits = 0; // Sayaç sıfırla
      }
    } else if (pageName == 'profile') {
      profilePageVisits++;
      if (profilePageVisits >= 3) {
        _notifyLocalSuggestion("Profilin harika görünüyor! Arkadaşlarını takip etmeyi unutma. 👥");
        profilePageVisits = 0;
      }
    }
    
    notifyListeners();
  }

  // UI'da gösterilecek anlık mesajlar için (Opsiyonel)
  String? _lastSuggestion;
  String? get lastSuggestion => _lastSuggestion;

  void _notifyLocalSuggestion(String message) {
    _lastSuggestion = message;
    notifyListeners();
    
    // Mesajı bir süre sonra temizle
    Future.delayed(const Duration(seconds: 5), () {
      _lastSuggestion = null;
      notifyListeners();
    });
  }
}
