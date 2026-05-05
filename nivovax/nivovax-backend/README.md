# Nivovax Backend - OpenRouter API

Nivovax uygulaması için OpenRouter API tabanlı AI kitap analizi backend servisi.

## Kurulum

1. **Bağımlılıkları yükle:**
   ```bash
   cd nivovax-backend
   npm install
   ```

2. **OpenRouter API Key al:**
   - [OpenRouter.ai](https://openrouter.ai/keys) adresine git
   - Ücretsiz hesap oluştur
   - API key'i al

3. **.env dosyasını düzenle:**
   ```env
   OPENROUTER_API_KEY=sk-or-v1-xxxxxxxxxxxxxxxxxxxxxxxx
   PORT=3000
   ```

## Çalıştırma

**Development mode (otomatik yeniden başlatma):**
```bash
npm run dev
```

**Production mode:**
```bash
npm start
```

Backend `http://0.0.0.0:3000` adresinde çalışır.

## API Endpoints

### POST /api/ai/analyze-book

Kitap için AI analizi al (2500 karakter).

**Request:**
```json
{
  "bookName": "Sefiller",
  "author": "Victor Hugo"
}
```

**Response:**
```json
{
  "success": true,
  "analysis": "📚 **Kitap Hakkında Geniş Bakış**\n\n...",
  "model": "deepseek/deepseek-chat:free"
}
```

**Error Response:**
```json
{
  "success": false,
  "error": "Nivovax AI şu an dinleniyor, lütfen tekrar dene"
}
```

## Kullanılan Modeller

1. **Birincil:** `deepseek/deepseek-chat:free` (ücretsiz, hızlı)
2. **Alternatif:** `mistralai/mistral-7b-instruct:free` (fallback)

Rate limit veya hata durumunda otomatik olarak alternative modele geçiş yapılır.

## Flutter Entegrasyonu

Flutter tarafında `lib/services/open_router_service.dart` kullanılır:

```dart
final analysis = await OpenRouterService.analyzeBook(
  bookName,
  author,
);
```

Backend URL: `http://10.0.2.2:3000/api/ai/analyze-book` (Android emülatör için)

## Hata Yönetimi

- **404/400:** API yapılandırma hatası
- **429/402:** Rate limit - otomatik alternatif modele geçiş
- **Timeout:** 60 saniye
- **Network:** "Nivovax AI şu an dinleniyor, lütfen tekrar dene"
