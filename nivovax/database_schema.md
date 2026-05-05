# Database Schema Design

## Database Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Application Layer                         │
└────────────────────┬────────────────────────────────────────┘
                     │
    ┌────────────────┼────────────────┐
    │                │                │
┌───▼────┐    ┌─────▼──────┐    ┌───▼──────────┐
│Firestore│   │PostgreSQL  │    │   Redis     │
│ (Users, │   │(Analytics, │    │  (Cache)    │
│ Books,  │   │Recs, Logs) │    │             │
│ Reviews)│   │            │    │             │
└─────────┘    └────────────┘    └─────────────┘
```

## 1. Firestore Schema (NoSQL)

### Collections

#### users
```javascript
{
  "_id": "user_abc123",
  "email": "user@example.com",
  "username": "john_doe",
  "handle": "@johndoe",
  "display_name": "John Doe",
  "avatar_url": "https://...",
  "bio": "Kitap tutkunu",
  "created_at": "2026-01-01T00:00:00Z",
  "updated_at": "2026-01-15T00:00:00Z",
  "last_active": "2026-01-15T10:30:00Z",
  "settings": {
    "theme": "dark",
    "language": "tr",
    "notifications": true,
    "privacy": "public"
  },
  "preferences": {
    "favorite_genres": ["philosophy", "psychology"],
    "favorite_authors": ["Dostoyevski", "Kafka"],
    "reading_goals": {
      "monthly": 5,
      "yearly": 60
    }
  },
  "stats": {
    "books_read": 25,
    "pages_read": 7500,
    "reviews_written": 12,
    "followers": 150,
    "following": 80
  }
}
```

#### books
```javascript
{
  "_id": "book_xyz789",
  "title": "Suç ve Ceza",
  "author": "Fyodor Dostoyevski",
  "isbn": "978-3-16-148410-0",
  "description": "Raskolnikov'un hikayesi...",
  "cover_url": "https://...",
  "genre": ["fiction", "philosophy", "classic"],
  "language": "tr",
  "page_count": 672,
  "published_year": 1866,
  "rating": 4.5,
  "rating_count": 1250,
  "google_books_id": "abc123",
  "content": "Kitap içeriği...",
  "summary": "Özet...",
  "tags": ["rus edebiyatı", "klasik", "felsefe"],
  "created_at": "2026-01-01T00:00:00Z",
  "updated_at": "2026-01-10T00:00:00Z"
}
```

#### user_books (User's reading history)
```javascript
{
  "_id": "ub_123456",
  "user_id": "user_abc123",
  "book_id": "book_xyz789",
  "status": "completed",  // reading, completed, to_read, abandoned
  "progress": 100,
  "pages_read": 672,
  "started_at": "2026-01-05T00:00:00Z",
  "completed_at": "2026-01-15T00:00:00Z",
  "rating": 5,
  "review": "Muhteşem bir kitap...",
  "notes": "Öne çıkan bölümler...",
  "is_favorite": true,
  "reading_time_minutes": 480,
  "mood_when_completed": "inspired"
}
```

#### reviews
```javascript
{
  "_id": "review_789012",
  "user_id": "user_abc123",
  "book_id": "book_xyz789",
  "rating": 5,
  "review_text": "Muhteşem bir kitap...",
  "likes": 45,
  "comments": 12,
  "created_at": "2026-01-15T00:00:00Z",
  "updated_at": "2026-01-15T00:00:00Z",
  "is_spoiler": false
}
```

#### memories
```javascript
{
  "_id": "mem_345678",
  "user_id": "user_abc123",
  "type": "preference",  // conversation, preference, reading_history, sentiment, pattern
  "content": "Kullanıcı felsefe kitaplarını sever",
  "metadata": {
    "category": "genre",
    "confidence": 0.9,
    "source": "conversation"
  },
  "embedding": [0.1, 0.2, 0.3, ...],  // Vector embedding
  "importance_score": 0.8,
  "access_count": 15,
  "last_accessed": "2026-01-15T00:00:00Z",
  "created_at": "2026-01-01T00:00:00Z",
  "updated_at": "2026-01-15T00:00:00Z"
}
```

#### conversations
```javascript
{
  "_id": "conv_901234",
  "user_id": "user_abc123",
  "messages": [
    {
      "role": "user",
      "content": "Kitap önerisi istiyorum",
      "timestamp": "2026-01-15T10:00:00Z"
    },
    {
      "role": "assistant",
      "content": "Tabii! İşte sana bazı öneriler...",
      "timestamp": "2026-01-15T10:00:05Z"
    }
  ],
  "sentiment": "positive",
  "context": {
    "topic": "book_recommendation",
    "mood": "excited"
  },
  "created_at": "2026-01-15T10:00:00Z",
  "updated_at": "2026-01-15T10:05:00Z"
}
```

## 2. PostgreSQL Schema (Relational)

### Tables

#### analytics_events
```sql
CREATE TABLE analytics_events (
    id BIGSERIAL PRIMARY KEY,
    user_id VARCHAR(255) NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    event_data JSONB,
    session_id VARCHAR(255),
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    INDEX idx_user_id (user_id),
    INDEX idx_event_type (event_type),
    INDEX idx_created_at (created_at)
);

-- Event types: page_view, book_open, review_write, chat_message, recommendation_click
```

#### recommendations
```sql
CREATE TABLE recommendations (
    id BIGSERIAL PRIMARY KEY,
    user_id VARCHAR(255) NOT NULL,
    book_id VARCHAR(255) NOT NULL,
    recommendation_type VARCHAR(50) NOT NULL,  -- collaborative, content_based, hybrid
    score FLOAT NOT NULL,
    reason TEXT,
    is_shown BOOLEAN DEFAULT FALSE,
    is_clicked BOOLEAN DEFAULT FALSE,
    is_saved BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    INDEX idx_user_id (user_id),
    INDEX idx_book_id (book_id),
    INDEX idx_score (score DESC),
    INDEX idx_created_at (created_at)
);
```

#### user_analytics
```sql
CREATE TABLE user_analytics (
    id BIGSERIAL PRIMARY KEY,
    user_id VARCHAR(255) UNIQUE NOT NULL,
    total_books_read INTEGER DEFAULT 0,
    total_pages_read INTEGER DEFAULT 0,
    total_reading_time_minutes INTEGER DEFAULT 0,
    favorite_genres JSONB DEFAULT '[]',
    reading_streak_days INTEGER DEFAULT 0,
    last_reading_date DATE,
    avg_rating_given FLOAT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    INDEX idx_user_id (user_id)
);
```

#### sentiment_history
```sql
CREATE TABLE sentiment_history (
    id BIGSERIAL PRIMARY KEY,
    user_id VARCHAR(255) NOT NULL,
    sentiment VARCHAR(50) NOT NULL,  -- positive, negative, neutral
    confidence FLOAT,
    context TEXT,
    source VARCHAR(100),  -- chat, review, message
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    INDEX idx_user_id (user_id),
    INDEX idx_sentiment (sentiment),
    INDEX idx_created_at (created_at)
);
```

#### system_logs
```sql
CREATE TABLE system_logs (
    id BIGSERIAL PRIMARY KEY,
    level VARCHAR(20) NOT NULL,  -- INFO, WARNING, ERROR, CRITICAL
    service VARCHAR(100) NOT NULL,
    message TEXT NOT NULL,
    error_details JSONB,
    user_id VARCHAR(255),
    ip_address INET,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    INDEX idx_level (level),
    INDEX idx_service (service),
    INDEX idx_created_at (created_at)
);
```

## 3. Redis Schema (Cache)

### Keys

#### User Session
```
session:{user_id} -> {
  "user_id": "user_abc123",
  "token": "jwt_token...",
  "expires_at": "2026-01-16T00:00:00Z"
}
TTL: 24 hours
```

#### Book Cache
```
book:{book_id} -> {
  "book_data": {...},
  "cached_at": "2026-01-15T10:00:00Z"
}
TTL: 1 hour
```

#### Recommendation Cache
```
recommendations:{user_id} -> [
  {"book_id": "book1", "score": 0.9},
  {"book_id": "book2", "score": 0.85}
]
TTL: 30 minutes
```

#### Rate Limiting
```
rate_limit:{user_id}:{endpoint} -> {
  "count": 10,
  "reset_at": "2026-01-15T11:00:00Z"
}
TTL: 1 hour
```

## 4. Indexing Strategy

### Firestore Indexes
```json
{
  "indexes": [
    {
      "collectionGroup": "user_books",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "user_id", "order": "ASCENDING"},
        {"fieldPath": "status", "order": "ASCENDING"},
        {"fieldPath": "created_at", "order": "DESCENDING"}
      ]
    },
    {
      "collectionGroup": "reviews",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "book_id", "order": "ASCENDING"},
        {"fieldPath": "created_at", "order": "DESCENDING"}
      ]
    },
    {
      "collectionGroup": "memories",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "user_id", "order": "ASCENDING"},
        {"fieldPath": "importance_score", "order": "DESCENDING"}
      ]
    }
  ]
}
```

### PostgreSQL Indexes
```sql
-- Composite indexes
CREATE INDEX idx_analytics_user_event_time 
ON analytics_events(user_id, event_type, created_at DESC);

CREATE INDEX idx_recommendations_user_score 
ON recommendations(user_id, score DESC, created_at DESC);

-- Partial indexes
CREATE INDEX idx_active_users 
ON user_analytics(user_id) 
WHERE last_reading_date > CURRENT_DATE - INTERVAL '30 days';

-- GIN indexes for JSONB
CREATE INDEX idx_analytics_data_gin 
ON analytics_events USING GIN (event_data);
```

## 5. Data Migration Strategy

### Firestore → PostgreSQL Migration
```python
# Migration script
async def migrate_analytics_data():
    """
    Migrate analytics data from Firestore to PostgreSQL
    """
    # 1. Read from Firestore
    # 2. Transform data
    # 3. Write to PostgreSQL
    # 4. Verify data integrity
    pass
```

### Backup Strategy
```python
# Backup script
async def backup_databases():
    """
    Backup all databases
    - Firestore: Export to JSON
    - PostgreSQL: pg_dump
    - Redis: RDB file
    """
    pass
```

## 6. Data Retention Policy

### Firestore
- **Users:** Permanent
- **Books:** Permanent
- **Reviews:** Permanent
- **Memories:** 1 year (auto-consolidate)
- **Conversations:** 90 days

### PostgreSQL
- **Analytics Events:** 1 year
- **Recommendations:** 30 days
- **Sentiment History:** 6 months
- **System Logs:** 90 days

### Redis
- **Sessions:** 24 hours
- **Book Cache:** 1 hour
- **Recommendations Cache:** 30 minutes
- **Rate Limit:** 1 hour
