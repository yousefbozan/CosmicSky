# Memory System Design

## Mimarisi

```
┌─────────────────────────────────────────────────────────────┐
│                    Memory System                            │
│  (memory_service.py) - Orchestrates memory operations       │
└────────────────────┬────────────────────────────────────────┘
                     │
    ┌────────────────┼────────────────┐
    │                │                │
┌───▼────┐    ┌─────▼──────┐    ┌───▼──────────┐
│ Short  │    │  Long      │    │ Vector      │
│ Term   │    │  Term      │    │ Store       │
│ Memory │    │  Memory    │    │ (Embeddings) │
└───┬────┘    └─────┬──────┘    └───┬──────────┘
    │               │                │
    │         ┌─────▼──────┐    ┌───▼──────────┐
    │         │  User      │    │ Semantic    │
    │         │ Preferences│    │ Search      │
    │         └─────┬──────┘    └───┬──────────┘
    │               │                │
┌───▼───────────────▼────────────────▼──────────┐
│              Storage Layer                      │
│  - Firestore (User memories)                    │
│  - PostgreSQL (Memory analytics)                │
│  - Redis (Cache)                                │
│  - Vector DB (Pinecone/Weaviate) - Future      │
└────────────────────────────────────────────────┘
```

## Memory Types

### 1. Short-Term Memory
- **Purpose:** Conversation context, recent interactions
- **Duration:** Current session (few hours)
- **Storage:** Redis
- **Size:** Last 10-20 interactions

### 2. Long-Term Memory
- **Purpose:** User preferences, reading history, patterns
- **Duration:** Permanent
- **Storage:** Firestore
- **Size:** Unlimited (with consolidation)

### 3. Semantic Memory
- **Purpose:** Knowledge extraction, concept learning
- **Duration:** Permanent
- **Storage:** Vector DB (Pinecone/Weaviate)
- **Size:** Unlimited

## Memory Schema

```python
# app/models/memory.py
from datetime import datetime
from typing import Dict, Any, Optional
from pydantic import BaseModel, Field

class MemoryType(str):
    CONVERSATION = "conversation"
    PREFERENCE = "preference"
    READING_HISTORY = "reading_history"
    SENTIMENT = "sentiment"
    PATTERN = "pattern"

class Memory(BaseModel):
    """Memory model"""
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    user_id: str
    type: MemoryType
    content: str
    metadata: Dict[str, Any] = Field(default_factory=dict)
    embedding: Optional[List[float]] = None  # Vector embedding
    importance_score: float = Field(default=0.5, ge=0, le=1)
    access_count: int = Field(default=0)
    last_accessed: datetime = Field(default_factory=datetime.utcnow)
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)

    class Config:
        json_schema_extra = {
            "example": {
                "user_id": "user123",
                "type": "preference",
                "content": "Kullanıcı felsefe kitaplarını sever",
                "metadata": {"category": "philosophy", "frequency": 5},
                "importance_score": 0.8
            }
        }

class MemoryConsolidation(BaseModel):
    """Memory consolidation model"""
    source_memories: List[str]
    consolidated_memory: str
    consolidation_type: str  # merge, summarize, extract
    created_at: datetime = Field(default_factory=datetime.utcnow)
```

## Memory Service Implementation

```python
# app/services/memory_service.py
from typing import Dict, Any, List, Optional
from datetime import datetime, timedelta
from app.models.memory import Memory, MemoryType
from app.repositories.memory_repository import MemoryRepository
from app.engines.memory_engine import MemoryEngine

class MemoryService:
    """
    Memory Management Service
    
    Features:
    - Save interactions to memory
    - Retrieve relevant memories
    - Semantic search
    - Memory consolidation
    - Importance scoring
    - Memory cleanup
    """

    def __init__(
        self,
        memory_repository: MemoryRepository,
        memory_engine: MemoryEngine
    ):
        self.memory_repo = memory_repository
        self.memory_engine = memory_engine
        self.max_memories_per_user = 1000
        self.consolidation_threshold = 100  # Consolidate after 100 memories

    async def save_interaction(
        self,
        user_id: str,
        message: str,
        response: str,
        sentiment: str,
        metadata: Optional[Dict] = None
    ) -> Memory:
        """
        Save conversation interaction to memory
        
        Args:
            user_id: User ID
            message: User message
            response: AI response
            sentiment: Sentiment analysis result
            metadata: Additional metadata
        
        Returns:
            Saved memory
        """
        content = f"User: {message}\nAI: {response}"
        
        memory = Memory(
            user_id=user_id,
            type=MemoryType.CONVERSATION,
            content=content,
            metadata={
                "sentiment": sentiment,
                "message": message,
                "response": response,
                **(metadata or {})
            }
        )
        
        # Calculate importance score
        memory.importance_score = await self._calculate_importance(memory)
        
        # Save to database
        saved_memory = await self.memory_repo.create(memory)
        
        # Check if consolidation needed
        user_memory_count = await self.memory_repo.count_by_user(user_id)
        if user_memory_count >= self.consolidation_threshold:
            await self._consolidate_memories(user_id)
        
        return saved_memory

    async def save_preference(
        self,
        user_id: str,
        preference: str,
        category: str,
        confidence: float = 0.8
    ) -> Memory:
        """
        Save user preference to memory
        
        Args:
            user_id: User ID
            preference: Preference description
            category: Category (e.g., "genre", "author", "mood")
            confidence: Confidence score (0-1)
        
        Returns:
            Saved memory
        """
        memory = Memory(
            user_id=user_id,
            type=MemoryType.PREFERENCE,
            content=preference,
            metadata={
                "category": category,
                "confidence": confidence
            },
            importance_score=confidence
        )
        
        return await self.memory_repo.create(memory)

    async def get_relevant_memories(
        self,
        user_id: str,
        query: str,
        limit: int = 5,
        min_importance: float = 0.3
    ) -> List[Memory]:
        """
        Retrieve relevant memories using semantic search
        
        Args:
            user_id: User ID
            query: Search query
            limit: Max number of memories
            min_importance: Minimum importance score
        
        Returns:
            List of relevant memories
        """
        # Search using vector similarity
        search_result = await self.memory_engine.process({
            "operation": "search",
            "user_id": user_id,
            "query": query,
            "limit": limit
        })
        
        memories = search_result.get("memories", [])
        
        # Filter by importance
        filtered = [
            m for m in memories 
            if m.importance_score >= min_importance
        ]
        
        # Update access count
        for memory in filtered:
            await self._update_access_count(memory.id)
        
        return filtered[:limit]

    async def get_user_preferences(
        self,
        user_id: str,
        category: Optional[str] = None
    ) -> List[Memory]:
        """
        Get user preferences
        
        Args:
            user_id: User ID
            category: Optional category filter
        
        Returns:
            List of preference memories
        """
        filters = {
            "user_id": user_id,
            "type": MemoryType.PREFERENCE
        }
        
        if category:
            filters["metadata__category"] = category
        
        return await self.memory_repo.find_many(filters)

    async def _calculate_importance(self, memory: Memory) -> float:
        """
        Calculate importance score for memory
        
        Factors:
        - Sentiment (negative interactions more important)
        - Length (longer interactions more important)
        - Keywords (important keywords increase score)
        - Recency (recent interactions slightly more important)
        """
        score = 0.5  # Base score
        
        # Sentiment factor
        sentiment = memory.metadata.get("sentiment", "neutral")
        if sentiment == "negative":
            score += 0.3  # Negative interactions important
        elif sentiment == "positive":
            score += 0.1
        
        # Length factor
        content_length = len(memory.content)
        if content_length > 200:
            score += 0.2
        elif content_length > 100:
            score += 0.1
        
        # Keywords factor
        important_keywords = [
            "sevmem", "beğenmem", "sorun", "yardım",
            "önemli", "hatırla", "tercih"
        ]
        content_lower = memory.content.lower()
        keyword_count = sum(1 for kw in important_keywords if kw in content_lower)
        score += min(keyword_count * 0.1, 0.3)
        
        # Normalize to 0-1
        return min(score, 1.0)

    async def _update_access_count(self, memory_id: str) -> None:
        """Update memory access count"""
        await self.memory_repo.update(
            memory_id,
            {
                "access_count": {"$inc": 1},
                "last_accessed": datetime.utcnow()
            }
        )

    async def _consolidate_memories(self, user_id: str) -> None:
        """
        Consolidate old memories
        - Merge similar memories
        - Summarize conversation memories
        - Extract patterns
        """
        # Get old memories (accessed > 30 days ago)
        cutoff_date = datetime.utcnow() - timedelta(days=30)
        old_memories = await self.memory_repo.find_many({
            "user_id": user_id,
            "last_accessed": {"$lt": cutoff_date}
        })
        
        if not old_memories:
            return
        
        # Group by type
        by_type = {}
        for memory in old_memories:
            if memory.type not in by_type:
                by_type[memory.type] = []
            by_type[memory.type].append(memory)
        
        # Consolidate conversation memories
        if MemoryType.CONVERSATION in by_type:
            await self._consolidate_conversations(
                user_id,
                by_type[MemoryType.CONVERSATION]
            )
        
        # Consolidate preference memories
        if MemoryType.PREFERENCE in by_type:
            await self._consolidate_preferences(
                user_id,
                by_type[MemoryType.PREFERENCE]
            )

    async def _consolidate_conversations(
        self,
        user_id: str,
        memories: List[Memory]
    ) -> None:
        """Consolidate conversation memories"""
        # Extract patterns and summarize
        # Implementation would use LLM to summarize
        pass

    async def _consolidate_preferences(
        self,
        user_id: str,
        memories: List[Memory]
    ) -> None:
        """Consolidate preference memories"""
        # Merge similar preferences
        # Implementation
        pass

    async def cleanup_old_memories(self, user_id: str) -> int:
        """
        Cleanup memories with low importance and old access
        
        Returns:
            Number of memories deleted
        """
        cutoff_date = datetime.utcnow() - timedelta(days=90)
        deleted = await self.memory_repo.delete_many({
            "user_id": user_id,
            "importance_score": {"$lt": 0.2},
            "last_accessed": {"$lt": cutoff_date}
        })
        
        return deleted
```

## Memory Repository

```python
# app/repositories/memory_repository.py
from typing import List, Optional, Dict, Any
from app.models.memory import Memory
from app.repositories.base import BaseRepository

class MemoryRepository(BaseRepository[Memory]):
    """Memory repository for data access"""

    def __init__(self, db):
        super().__init__(db, Memory, "memories")

    async def find_by_user(
        self,
        user_id: str,
        limit: int = 100
    ) -> List[Memory]:
        """Find memories by user ID"""
        return await self.find_many(
            {"user_id": user_id},
            limit=limit,
            sort=[("created_at", -1)]
        )

    async def count_by_user(self, user_id: str) -> int:
        """Count memories by user ID"""
        return await self.count({"user_id": user_id})

    async def find_by_type(
        self,
        user_id: str,
        memory_type: str
    ) -> List[Memory]:
        """Find memories by type"""
        return await self.find_many({
            "user_id": user_id,
            "type": memory_type
        })

    async def semantic_search(
        self,
        user_id: str,
        query_embedding: List[float],
        limit: int = 10
    ) -> List[Memory]:
        """
        Semantic search using vector similarity
        
        Args:
            user_id: User ID
            query_embedding: Query vector embedding
            limit: Max results
        
        Returns:
            Similar memories
        """
        # Implementation would use vector DB
        # For now, return all memories and filter in service
        return await self.find_by_user(user_id, limit)
```

## Memory Usage Examples

```python
# Save conversation
memory = await memory_service.save_interaction(
    user_id="user123",
    message="Felsefe kitaplarını çok severim",
    response="Harika! Felsefe kitapları gerçekten derin düşündürücü...",
    sentiment="positive"
)

# Save preference
preference = await memory_service.save_preference(
    user_id="user123",
    preference="Kullanıcı felsefe ve psikoloji kitaplarını sever",
    category="genre",
    confidence=0.9
)

# Get relevant memories
memories = await memory_service.get_relevant_memories(
    user_id="user123",
    query="Kitap önerisi istiyorum",
    limit=5
)

# Get user preferences
preferences = await memory_service.get_user_preferences(
    user_id="user123",
    category="genre"
)

# Cleanup old memories
deleted = await memory_service.cleanup_old_memories("user123")
```
