# Nivovax AI Database Schema

## Firestore Collections (AI için)

### 1. ai_conversations
Kullanıcı AI sohbetleri

```javascript
{
  "_id": "user_abc123",
  "user_id": "user_abc123",
  "created_at": "2026-01-15T10:00:00Z",
  "updated_at": "2026-01-15T10:30:00Z",
  "message_count": 25,
  "metadata": {
    "mood": "happy",
    "topic": "book_recommendation"
  }
}
```

**Subcollection: messages**
```javascript
{
  "_id": "msg_xyz789",
  "user_id": "user_abc123",
  "role": "user",  // 'user' or 'assistant'
  "content": "Kitap önerisi istiyorum",
  "timestamp": "2026-01-15T10:00:00Z",
  "metadata": {
    "intent": "book_recommendation",
    "sentiment": "neutral"
  }
}
```

### 2. ai_memories
Kullanıcı hafızaları

```javascript
{
  "_id": "mem_456789",
  "user_id": "user_abc123",
  "type": "preference",  // 'preference', 'conversation', 'behavior'
  "content": "Kullanıcı felsefe kitaplarını sever",
  "metadata": {
    "category": "genre",
    "genre": "philosophy",
    "confidence": 0.9,
    "source": "conversation"
  },
  "importance_score": 0.8,  // 0.0 - 1.0
  "access_count": 15,
  "last_accessed": "2026-01-15T10:00:00Z",
  "created_at": "2026-01-01T00:00:00Z",
  "updated_at": "2026-01-15T00:00:00Z"
}
```

### 3. ai_recommendations
AI önerileri

```javascript
{
  "_id": "rec_123456",
  "user_id": "user_abc123",
  "book_id": "book_xyz789",
  "book_title": "Suç ve Ceza",
  "book_author": "Fyodor Dostoyevski",
  "book_cover_url": "https://...",
  "score": 0.9,  // 0.0 - 1.0
  "reason": "Felsefe kitaplarını sevdiğin için önerildi",
  "strategy": "content_based",  // 'content_based', 'collaborative', 'hybrid'
  "is_shown": false,
  "is_clicked": false,
  "is_saved": false,
  "created_at": "2026-01-15T10:00:00Z"
}
```

### 4. ai_user_behaviors
Kullanıcı davranışları

```javascript
{
  "_id": "beh_789012",
  "user_id": "user_abc123",
  "action_type": "view",  // 'view', 'read', 'save', 'review', 'chat'
  "book_id": "book_xyz789",
  "metadata": {
    "duration_seconds": 30,
    "scroll_depth": 0.5,
    "source": "home_screen"
  },
  "timestamp": "2026-01-15T10:00:00Z"
}
```

### 5. ai_sentiment_history
Duygu analizi geçmişi

```javascript
{
  "_id": "sent_345678",
  "user_id": "user_abc123",
  "text": "Bu kitabı çok sevdim",
  "sentiment": "positive",  // 'positive', 'negative', 'neutral'
  "score": 0.8,  // -1.0 to 1.0
  "confidence": 0.9,
  "source": "review",  // 'chat', 'review', 'message'
  "metadata": {
    "positive_count": 2,
    "negative_count": 0
  },
  "created_at": "2026-01-15T10:00:00Z"
}
```

---

## Firestore Indexes

### ai_memories
```javascript
{
  "collectionGroup": "ai_memories",
  "queryScope": "COLLECTION",
  "fields": [
    {"fieldPath": "user_id", "order": "ASCENDING"},
    {"fieldPath": "type", "order": "ASCENDING"},
    {"fieldPath": "importance_score", "order": "DESCENDING"}
  ]
}
```

### ai_recommendations
```javascript
{
  "collectionGroup": "ai_recommendations",
  "queryScope": "COLLECTION",
  "fields": [
    {"fieldPath": "user_id", "order": "ASCENDING"},
    {"fieldPath": "score", "order": "DESCENDING"},
    {"fieldPath": "created_at", "order": "DESCENDING"}
  ]
}
```

### ai_user_behaviors
```javascript
{
  "collectionGroup": "ai_user_behaviors",
  "queryScope": "COLLECTION",
  "fields": [
    {"fieldPath": "user_id", "order": "ASCENDING"},
    {"fieldPath": "timestamp", "order": "DESCENDING"}
  ]
}
```

---

## PostgreSQL Tables (Analytics için)

### ai_analytics_events
```sql
CREATE TABLE ai_analytics_events (
    id BIGSERIAL PRIMARY KEY,
    user_id VARCHAR(255) NOT NULL,
    event_type VARCHAR(100) NOT NULL,  -- 'chat_message', 'recommendation_click', 'memory_save'
    event_data JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    INDEX idx_user_id (user_id),
    INDEX idx_event_type (event_type),
    INDEX idx_created_at (created_at)
);
```

### ai_recommendation_performance
```sql
CREATE TABLE ai_recommendation_performance (
    id BIGSERIAL PRIMARY KEY,
    user_id VARCHAR(255) NOT NULL,
    recommendation_id VARCHAR(255) NOT NULL,
    book_id VARCHAR(255) NOT NULL,
    strategy VARCHAR(50) NOT NULL,
    score FLOAT NOT NULL,
    is_shown BOOLEAN DEFAULT FALSE,
    is_clicked BOOLEAN DEFAULT FALSE,
    is_saved BOOLEAN DEFAULT FALSE,
    time_to_click_seconds INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    INDEX idx_user_id (user_id),
    INDEX idx_strategy (strategy),
    INDEX idx_score (score DESC)
);
```

### ai_user_insights
```sql
CREATE TABLE ai_user_insights (
    id BIGSERIAL PRIMARY KEY,
    user_id VARCHAR(255) UNIQUE NOT NULL,
    total_chats INTEGER DEFAULT 0,
    total_messages INTEGER DEFAULT 0,
    avg_sentiment_score FLOAT,
    favorite_genres JSONB DEFAULT '[]',
    favorite_authors JSONB DEFAULT '[]',
    reading_pattern VARCHAR(50),  -- 'morning', 'evening', 'night'
    mood_trend VARCHAR(50),  -- 'improving', 'stable', 'declining'
    last_ai_interaction TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    INDEX idx_user_id (user_id)
);
```

---

## Redis Cache Keys

### Chat Cache
```
chat:history:{user_id}:{conversation_id}
TTL: 1 hour
```

### Recommendation Cache
```
recommendations:{user_id}
TTL: 30 minutes
```

### User Preferences Cache
```
user:preferences:{user_id}
TTL: 2 hours
```

### Memory Cache
```
memory:recent:{user_id}
TTL: 1 hour
```

---

## Data Relationships

```
users (mevcut)
  ├─ ai_conversations (1:N)
  │   └─ messages (1:N)
  ├─ ai_memories (1:N)
  ├─ ai_recommendations (1:N)
  ├─ ai_user_behaviors (1:N)
  └─ ai_sentiment_history (1:N)

books (mevcut)
  ├─ ai_recommendations (1:N)
  └─ ai_user_behaviors (1:N)
```

---

## Security Rules (Firestore)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // AI Conversations
    match /ai_conversations/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      match /messages/{messageId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
    
    // AI Memories
    match /ai_memories/{memoryId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.user_id;
    }
    
    // AI Recommendations
    match /ai_recommendations/{recId} {
      allow read: if request.auth != null && request.auth.uid == resource.data.user_id;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && request.auth.uid == resource.data.user_id;
    }
    
    // AI User Behaviors
    match /ai_user_behaviors/{behId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.user_id;
    }
    
    // AI Sentiment History
    match /ai_sentiment_history/{sentId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.user_id;
    }
  }
}
```

---

## Data Retention Policy

### Firestore
- **ai_conversations/messages**: 90 gün
- **ai_memories**: 1 yıl (consolidate)
- **ai_recommendations**: 30 gün
- **ai_user_behaviors**: 6 ay
- **ai_sentiment_history**: 6 ay

### PostgreSQL
- **ai_analytics_events**: 1 yıl
- **ai_recommendation_performance**: 6 ay
- **ai_user_insights**: Permanent (updated)

### Redis
- **Chat cache**: 1 saat
- **Recommendation cache**: 30 dakika
- **User preferences cache**: 2 saat
