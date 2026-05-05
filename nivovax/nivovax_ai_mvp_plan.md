# Nivovax AI MVP Geliştirme Planı

## MVP Hedefi
Mevcut Nivovax uygulamasına minimal değişiklik ile rule-based bir AI sistemi entegre etmek.

---

## MVP Kapsamı

### İçerir
✅ Rule-based chat engine (harici AI servisi yok)
✅ Basit memory sistemi (local storage)
✅ AI chat ekranı
✅ Kullanıcı tercihlerini kaydetme
✅ Mevcut UI tasarımını koruma

### İçermez
❌ Python backend entegrasyonu (sonraki aşama)
❌ Firestore entegrasyonu (sonraki aşama)
❌ ML-based recommendations (sonraki aşama)
❌ Advanced sentiment analysis (sonraki aşama)

---

## 4 Haftalık MVP Planı

### Hafta 1: Foundation (2 Gün)
**Görevler:**
- [ ] AI klasörlerini oluştur
- [ ] AI modellerini oluştur (AiMessage, AiMemory)
- [ ] ChatEngine'i oluştur (rule-based)
- [ ] MemoryEngine'i oluştur (local)
- [ ] main.dart'a AI servislerini başlat

**Teslimatlar:**
- `lib/models/ai/ai_message.dart`
- `lib/models/ai/ai_memory.dart`
- `lib/core/ai/chat_engine.dart`
- `lib/core/ai/memory_engine.dart`
- `lib/main.dart` güncellendi

---

### Hafta 2: Services & Screens (2 Gün)
**Görevler:**
- [ ] AiChatService oluştur
- [ ] AiMemoryService oluştur
- [ ] AiChatScreen oluştur
- [ ] HomeScreen'e AI chat butonu ekle
- [ ] Navigation ayarla

**Teslimatlar:**
- `lib/services/ai/ai_chat_service.dart`
- `lib/services/ai/ai_memory_service.dart`
- `lib/screens/ai/ai_chat_screen.dart`
- `lib/screens/home_screen.dart` güncellendi

---

### Hafta 3: Testing & Polish (2 Gün)
**Görevler:**
- [ ] Chat fonksiyonlarını test et
- [ ] Memory fonksiyonlarını test et
- [ ] UI/UX iyileştirmeleri
- [ ] Error handling ekle
- [ ] Loading states ekle

**Teslimatlar:**
- Tüm testler geçti
- Error handling tamamlandı
- UI/UX iyileştirildi

---

### Hafta 4: Deployment (2 Gün)
**Görevler:**
- [ ] Code review
- [ ] Performance test
- [ ] Beta test (10 kullanıcı)
- [ ] Bug fix
- [ ] Production release

**Teslimatlar:**
- Production release
- Kullanıcı feedback'i

---

## Detaylı Task Listesi

### Phase 1: Setup (Gün 1-2)

#### 1.1 Klasör Yapısı
```bash
mkdir lib/models/ai
mkdir lib/services/ai
mkdir lib/core/ai
mkdir lib/screens/ai
mkdir lib/widgets/ai
```

#### 1.2 AI Modelleri
- [ ] `lib/models/ai/ai_message.dart` oluştur
  - id, userId, role, content, timestamp, metadata
  - fromJson, toJson metodları
  
- [ ] `lib/models/ai/ai_memory.dart` oluştur
  - id, userId, type, content, importanceScore, createdAt
  - fromJson, toJson metodları

#### 1.3 AI Core Engines
- [ ] `lib/core/ai/chat_engine.dart` oluştur
  - Intent detection (greeting, book_recommendation, thanks)
  - Response generation (random from templates)
  - Simulate AI delay (500ms)

- [ ] `lib/core/ai/memory_engine.dart` oluştur
  - Short-term memory (50 items)
  - Long-term memory (200 items)
  - Importance score calculation
  - Memory consolidation

#### 1.4 Main.dart Integration
- [ ] AI servislerini başlat
- [ ] HomeScreen'e servisleri geç
- [ ] Uygulamayı test et

---

### Phase 2: Services & Screens (Gün 3-4)

#### 2.1 AI Services
- [ ] `lib/services/ai/ai_chat_service.dart` oluştur
  - chat() metodu
  - getChatHistory() metodu
  - Local message storage

- [ ] `lib/services/ai/ai_memory_service.dart` oluştur
  - saveMemory() metodu
  - getMemories() metodu

#### 2.2 AI Chat Screen
- [ ] `lib/screens/ai/ai_chat_screen.dart` oluştur
  - Message list
  - Input field
  - Send button
  - Loading indicator
  - Error handling

#### 2.3 Navigation
- [ ] HomeScreen'e AI Chat butonu ekle
- [ ] MaterialPageRoute ile navigation ayarla
- [ ] Test et

---

### Phase 3: Testing & Polish (Gün 5-6)

#### 3.1 Unit Tests
- [ ] ChatEngine test
  - Intent detection
  - Response generation
  
- [ ] MemoryEngine test
  - Memory save
  - Memory retrieve
  - Importance score

#### 3.2 Integration Tests
- [ ] Chat service test
- [ ] Memory service test
- [ ] End-to-end chat flow

#### 3.3 UI/UX Improvements
- [ ] Chat bubble styling
- [ ] Loading animation
- [ ] Error messages
- [ ] Empty state

#### 3.4 Error Handling
- [ ] Network errors
- [ ] Invalid input
- [ ] Timeout handling

---

### Phase 4: Deployment (Gün 7-8)

#### 4.1 Code Review
- [ ] Code review checklist
- [ ] Performance review
- [ ] Security review

#### 4.2 Testing
- [ ] Performance test
- [ ] Memory leak test
- [ ] Crash test

#### 4.3 Beta Test
- [ ] 10 beta kullanıcı seç
- [ ] Feedback form oluştur
- [ ] Bug tracking

#### 4.4 Release
- [ ] Bug fix
- [ ] Version bump
- [ ] Release notes
- [ ] Production deployment

---

## Success Metrics

### MVP Metrics
- **AI Chat Usage:** 50% of users try AI chat at least once
- **Chat Retention:** 30% of users send more than 3 messages
- **Memory Storage:** 20% of users save preferences
- **Error Rate:** < 5%

### Technical Metrics
- **App Startup Time:** < 3 seconds
- **Chat Response Time:** < 1 second
- **Memory Usage:** < 50MB increase
- **Crash Rate:** < 1%

---

## Risk Management

### Risk 1: Performance Impact
- **Mitigation:** Lazy loading, async operations
- **Backup:** Remove AI feature if performance drops > 20%

### Risk 2: User Adoption
- **Mitigation:** Clear onboarding, helpful responses
- **Backup:** AI feature optional, easy to disable

### Risk 3: Data Loss
- **Mitigation:** Local storage backup
- **Backup:** Clear warning before data reset

---

## Rollback Plan

Eğer MVP başarısız olursa:
1. AI klasörlerini sil
2. main.dart'dan AI servislerini kaldır
3. HomeScreen'den AI butonunu kaldır
4. Git rollback

---

## Sonraki Aşama (Post-MVP)

### Backend Entegrasyonu
- FastAPI backend kurulumu
- Firestore entegrasyonu
- API endpoint'leri
- Authentication

### Advanced Features
- ML-based recommendations
- Advanced sentiment analysis
- Collaborative filtering
- Vector search

---

## Bütçe

### Development
- **Geliştirme Süresi:** 8 gün
- **Geliştirici Saat:** 64 saat
- **Maliyet:** $0 (kendi geliştirme)

### Infrastructure
- **Hosting:** Mevcut Firebase
- **Cost:** $0 (local storage)

### Total MVP Cost: $0

---

## Timeline

```
Hafta 1: Foundation
  Gün 1-2: Klasörler, Modeller, Engines

Hafta 2: Services & Screens
  Gün 3-4: Services, Chat Screen, Navigation

Hafta 3: Testing & Polish
  Gün 5-6: Tests, UI/UX, Error Handling

Hafta 4: Deployment
  Gün 7-8: Review, Beta Test, Release
```

---

## Özet

Bu MVP planı:
✅ 4 haftada tamamlanabilir
✅ Mevcut UI'ı bozmaz
✅ Minimal değişiklik gerektirir
✅ $0 maliyet
✅ Kolay rollback
✅ Gelecekte genişletilebilir

**Sonraki Adım:** Hafta 1'den başla
