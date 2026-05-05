# API Endpoint List

## Base URL
```
Production: https://api.nivovax.com/v1
Development: http://localhost:8000/v1
```

## Authentication
All endpoints except `/auth/*` require JWT token in header:
```
Authorization: Bearer <token>
```

---

## 1. Authentication Endpoints

### Register
```http
POST /api/v1/auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "SecurePass123!",
  "username": "john_doe",
  "display_name": "John Doe"
}

Response 201:
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "user": {
      "id": "user_abc123",
      "email": "user@example.com",
      "username": "john_doe"
    },
    "token": "jwt_token_here"
  }
}
```

### Login
```http
POST /api/v1/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "SecurePass123!"
}

Response 200:
{
  "success": true,
  "data": {
    "user": {...},
    "token": "jwt_token_here"
  }
}
```

### Logout
```http
POST /api/v1/auth/logout
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "message": "Logged out successfully"
}
```

### Refresh Token
```http
POST /api/v1/auth/refresh
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "data": {
    "token": "new_jwt_token_here"
  }
}
```

### Forgot Password
```http
POST /api/v1/auth/forgot-password
Content-Type: application/json

{
  "email": "user@example.com"
}

Response 200:
{
  "success": true,
  "message": "Password reset email sent"
}
```

### Reset Password
```http
POST /api/v1/auth/reset-password
Content-Type: application/json

{
  "token": "reset_token",
  "new_password": "NewSecurePass123!"
}

Response 200:
{
  "success": true,
  "message": "Password reset successfully"
}
```

---

## 2. User Endpoints

### Get Profile
```http
GET /api/v1/users/me
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "data": {
    "id": "user_abc123",
    "email": "user@example.com",
    "username": "john_doe",
    "display_name": "John Doe",
    "avatar_url": "https://...",
    "bio": "Kitap tutkunu",
    "stats": {
      "books_read": 25,
      "followers": 150,
      "following": 80
    }
  }
}
```

### Update Profile
```http
PUT /api/v1/users/me
Authorization: Bearer <token>
Content-Type: application/json

{
  "display_name": "John Doe",
  "bio": "Updated bio",
  "avatar_url": "https://..."
}

Response 200:
{
  "success": true,
  "data": {...user_data...}
}
```

### Get User by ID
```http
GET /api/v1/users/{user_id}
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "data": {...user_data...}
}
```

### Get Reading History
```http
GET /api/v1/users/me/reading-history
Authorization: Bearer <token>
Query Params:
  - status: reading | completed | to_read | abandoned
  - limit: 20
  - offset: 0

Response 200:
{
  "success": true,
  "data": {
    "books": [...],
    "total": 25,
    "page": 1
  }
}
```

### Get User Stats
```http
GET /api/v1/users/me/stats
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "data": {
    "books_read": 25,
    "pages_read": 7500,
    "reading_time_minutes": 4800,
    "favorite_genres": ["philosophy", "psychology"],
    "reading_streak_days": 15
  }
}
```

---

## 3. Book Endpoints

### Get Books
```http
GET /api/v1/books
Query Params:
  - genre: philosophy
  - author: Dostoyevski
  - rating_min: 4.0
  - limit: 20
  - offset: 0
  - sort: rating | popular | recent

Response 200:
{
  "success": true,
  "data": {
    "books": [...],
    "total": 100,
    "page": 1
  }
}
```

### Get Book by ID
```http
GET /api/v1/books/{book_id}
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "data": {
    "id": "book_xyz789",
    "title": "Suç ve Ceza",
    "author": "Fyodor Dostoyevski",
    "description": "...",
    "genre": ["fiction", "philosophy"],
    "rating": 4.5,
    "rating_count": 1250,
    "is_saved": false,
    "is_read": false
  }
}
```

### Search Books
```http
GET /api/v1/books/search
Query Params:
  - q: search query
  - limit: 20
  - offset: 0

Response 200:
{
  "success": true,
  "data": {
    "books": [...],
    "total": 45
  }
}
```

### Get Book Content
```http
GET /api/v1/books/{book_id}/read
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "data": {
    "book": {...},
    "content": "Kitap içeriği...",
    "ai_summary": "AI özeti..."
  }
}
```

### Save Book
```http
POST /api/v1/books/{book_id}/save
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "message": "Book saved successfully"
}
```

### Unsave Book
```http
DELETE /api/v1/books/{book_id}/save
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "message": "Book unsaved successfully"
}
```

### Rate Book
```http
POST /api/v1/books/{book_id}/rate
Authorization: Bearer <token>
Content-Type: application/json

{
  "rating": 5
}

Response 200:
{
  "success": true,
  "message": "Rating submitted successfully"
}
```

---

## 4. AI Endpoints

### Chat with AI
```http
POST /api/v1/ai/chat
Authorization: Bearer <token>
Content-Type: application/json

{
  "message": "Kitap önerisi istiyorum",
  "conversation_id": "optional_conversation_id"
}

Response 200:
{
  "success": true,
  "data": {
    "response": "Tabii! İşte sana bazı öneriler...",
    "conversation_id": "conv_901234",
    "sentiment": "positive",
    "suggestions": [
      "Daha fazla felsefe kitabı öner",
      "Psikoloji kitapları hakkında bilgi ver"
    ]
  }
}
```

### Get Recommendations
```http
POST /api/v1/ai/recommendations
Authorization: Bearer <token>
Content-Type: application/json

{
  "strategy": "hybrid",  // collaborative | content_based | hybrid
  "limit": 10,
  "category": "philosophy"
}

Response 200:
{
  "success": true,
  "data": {
    "recommendations": [
      {
        "book": {...},
        "score": 0.9,
        "reason": "Felsefe kitaplarını sevdiğin için önerildi"
      }
    ],
    "strategy": "hybrid"
  }
}
```

### Analyze Sentiment
```http
POST /api/v1/ai/sentiment
Authorization: Bearer <token>
Content-Type: application/json

{
  "text": "Bu kitabı çok sevdim"
}

Response 200:
{
  "success": true,
  "data": {
    "sentiment": "positive",
    "confidence": 0.95,
    "emotions": {
      "joy": 0.8,
      "excitement": 0.6
    },
    "mood": "happy"
  }
}
```

### Get AI Analytics
```http
GET /api/v1/ai/analytics
Authorization: Bearer <token>
Query Params:
  - period: 7d | 30d | 90d

Response 200:
{
  "success": true,
  "data": {
    "total_conversations": 25,
    "avg_sentiment_score": 0.7,
    "top_topics": ["book_recommendation", "reading_tips"],
    "ai_effectiveness": 0.85
  }
}
```

---

## 5. Memory Endpoints

### Get Memories
```http
GET /api/v1/memories
Authorization: Bearer <token>
Query Params:
  - type: preference | conversation | pattern
  - limit: 20
  - offset: 0

Response 200:
{
  "success": true,
  "data": {
    "memories": [...],
    "total": 50
  }
}
```

### Search Memories
```http
GET /api/v1/memories/search
Authorization: Bearer <token>
Query Params:
  - q: search query
  - limit: 10

Response 200:
{
  "success": true,
  "data": {
    "memories": [...]
  }
}
```

### Delete Memory
```http
DELETE /api/v1/memories/{memory_id}
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "message": "Memory deleted successfully"
}
```

### Consolidate Memories
```http
POST /api/v1/memories/consolidate
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "message": "Memories consolidated successfully",
  "data": {
    "consolidated_count": 15
  }
}
```

---

## 6. Review Endpoints

### Create Review
```http
POST /api/v1/books/{book_id}/reviews
Authorization: Bearer <token>
Content-Type: application/json

{
  "rating": 5,
  "review_text": "Muhteşem bir kitap...",
  "is_spoiler": false
}

Response 201:
{
  "success": true,
  "data": {
    "id": "review_789012",
    "rating": 5,
    "review_text": "...",
    "created_at": "2026-01-15T00:00:00Z"
  }
}
```

### Get Book Reviews
```http
GET /api/v1/books/{book_id}/reviews
Query Params:
  - limit: 20
  - offset: 0
  - sort: recent | helpful

Response 200:
{
  "success": true,
  "data": {
    "reviews": [...],
    "total": 125
  }
}
```

### Update Review
```http
PUT /api/v1/reviews/{review_id}
Authorization: Bearer <token>
Content-Type: application/json

{
  "rating": 4,
  "review_text": "Updated review..."
}

Response 200:
{
  "success": true,
  "data": {...updated_review...}
}
```

### Delete Review
```http
DELETE /api/v1/reviews/{review_id}
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "message": "Review deleted successfully"
}
```

### Like Review
```http
POST /api/v1/reviews/{review_id}/like
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "data": {
    "likes": 46
  }
}
```

---

## 7. Social Endpoints

### Follow User
```http
POST /api/v1/users/{user_id}/follow
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "message": "User followed successfully"
}
```

### Unfollow User
```http
DELETE /api/v1/users/{user_id}/follow
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "message": "User unfollowed successfully"
}
```

### Get Followers
```http
GET /api/v1/users/{user_id}/followers
Query Params:
  - limit: 20
  - offset: 0

Response 200:
{
  "success": true,
  "data": {
    "followers": [...],
    "total": 150
  }
}
```

### Get Following
```http
GET /api/v1/users/{user_id}/following
Query Params:
  - limit: 20
  - offset: 0

Response 200:
{
  "success": true,
  "data": {
    "following": [...],
    "total": 80
  }
}
```

---

## 8. Analytics Endpoints

### Track Event
```http
POST /api/v1/analytics/events
Authorization: Bearer <token>
Content-Type: application/json

{
  "event_type": "book_open",
  "event_data": {
    "book_id": "book_xyz789",
    "source": "home_screen"
  }
}

Response 200:
{
  "success": true,
  "message": "Event tracked successfully"
}
```

### Get User Analytics
```http
GET /api/v1/analytics/me
Authorization: Bearer <token>
Query Params:
  - period: 7d | 30d | 90d

Response 200:
{
  "success": true,
  "data": {
    "books_read": 5,
    "pages_read": 1200,
    "reading_time_hours": 15,
    "top_genres": ["philosophy", "psychology"],
    "reading_pattern": "evening"
  }
}
```

---

## 9. Settings Endpoints

### Get Settings
```http
GET /api/v1/users/me/settings
Authorization: Bearer <token>

Response 200:
{
  "success": true,
  "data": {
    "theme": "dark",
    "language": "tr",
    "notifications": true,
    "privacy": "public"
  }
}
```

### Update Settings
```http
PUT /api/v1/users/me/settings
Authorization: Bearer <token>
Content-Type: application/json

{
  "theme": "light",
  "language": "en",
  "notifications": false
}

Response 200:
{
  "success": true,
  "data": {...updated_settings...}
}
```

---

## Error Responses

All endpoints return errors in this format:

```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Human readable error message",
    "details": {}
  }
}
```

### Common Error Codes
- `UNAUTHORIZED`: Invalid or missing token
- `FORBIDDEN`: Insufficient permissions
- `NOT_FOUND`: Resource not found
- `VALIDATION_ERROR`: Invalid input data
- `RATE_LIMIT_EXCEEDED`: Too many requests
- `INTERNAL_SERVER_ERROR`: Server error

### Rate Limiting
- Standard: 100 requests per minute
- Auth endpoints: 5 requests per minute
- AI endpoints: 20 requests per minute
