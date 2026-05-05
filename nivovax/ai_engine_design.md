# AI Engine Design

## Mimarisi

```
┌─────────────────────────────────────────────────────────────┐
│                     AI Orchestrator                         │
│  (ai_service.py) - Coordinates all AI operations           │
└────────────────────┬────────────────────────────────────────┘
                     │
    ┌────────────────┼────────────────┐
    │                │                │
┌───▼────┐    ┌─────▼──────┐    ┌───▼──────────┐
│ Chat   │    │ Sentiment  │    │  Memory     │
│ Engine │    │  Engine    │    │   Engine    │
└───┬────┘    └─────┬──────┘    └───┬──────────┘
    │               │                │
    │         ┌─────▼──────┐    ┌───▼──────────┐
    │         │ Emotion    │    │ Vector      │
    │         │ Analysis   │    │ Store       │
    │         └─────┬──────┘    └───┬──────────┘
    │               │                │
┌───▼───────────────▼────────────────▼──────────┐
│              LLM Provider Layer                 │
│  - Gemini 1.5 (Google)                          │
│  - GPT-4 (OpenAI) - Future                      │
│  - Local LLM (Llama, Mistral) - Future         │
└────────────────────────────────────────────────┘
```

## 1. Base Engine Interface

```python
# app/engines/base.py
from abc import ABC, abstractmethod
from typing import Dict, Any, List

class BaseAIEngine(ABC):
    """Base interface for all AI engines"""

    @abstractmethod
    async def process(self, input_data: Dict[str, Any]) -> Dict[str, Any]:
        """Process input and return output"""
        pass

    @abstractmethod
    async def health_check(self) -> bool:
        """Check if engine is healthy"""
        pass

    @abstractmethod
    def get_model_info(self) -> Dict[str, str]:
        """Get model information"""
        pass
```

## 2. Chat Engine

```python
# app/engines/chat_engine.py
from typing import Dict, Any, List, Optional
from app.engines.base import BaseAIEngine
from app.services.memory_service import MemoryService

class ChatEngine(BaseAIEngine):
    """
    Chat AI Engine - Handles conversational AI
    Features:
    - Context-aware responses
    - Memory integration
    - Personality customization
    - Sentiment-aware responses
    """

    def __init__(self, memory_service: MemoryService):
        self.memory_service = memory_service
        self.model_name = "gemini-1.5-pro"
        self.system_prompt = """
        Sen Nivovax AI asistanısın. Kitaplar, okuma ve kişisel gelişim konusunda uzmanısın.
        
        Kişilik özellikleri:
        - Samimi ve motive edici
        - Kitap tutkunu
        - Empatik ve anlayışlı
        - Öğretici ama yargılayıcı değil
        
        Kullanıcıya göre:
        - Okuma geçmişini hatırla
        - Duygu durumuna göre yanıt ver
        - Kişisel tercihlerini bil
        """

    async def process(self, input_data: Dict[str, Any]) -> Dict[str, Any]:
        """
        Process chat message
        
        Args:
            input_data: {
                "user_id": str,
                "message": str,
                "context": Optional[Dict],
                "conversation_history": Optional[List[Dict]]
            }
        
        Returns:
            {
                "response": str,
                "sentiment": str,
                "memory_used": List[str],
                "suggestions": Optional[List[str]]
            }
        """
        user_id = input_data.get("user_id")
        message = input_data.get("message")
        conversation_history = input_data.get("conversation_history", [])

        # 1. Retrieve user memories
        memories = await self.memory_service.get_relevant_memories(
            user_id=user_id,
            query=message,
            limit=5
        )

        # 2. Analyze sentiment
        sentiment = await self._analyze_sentiment(message)

        # 3. Build context
        context = self._build_context(memories, conversation_history, sentiment)

        # 4. Generate response using LLM
        response = await self._generate_response(message, context)

        # 5. Save interaction to memory
        await self.memory_service.save_interaction(
            user_id=user_id,
            message=message,
            response=response,
            sentiment=sentiment
        )

        return {
            "response": response,
            "sentiment": sentiment,
            "memory_used": [m["content"] for m in memories],
            "suggestions": await self._generate_suggestions(response)
        }

    async def _analyze_sentiment(self, text: str) -> str:
        """Analyze sentiment of text"""
        # Simple sentiment analysis
        # Can be enhanced with ML models
        positive_words = ["mutlu", "harika", "sevdim", "beğendim", "güzel"]
        negative_words = ["üzgün", "kötü", "sevmem", "beğenmem", "berbat"]

        text_lower = text.lower()
        if any(word in text_lower for word in positive_words):
            return "positive"
        elif any(word in text_lower for word in negative_words):
            return "negative"
        return "neutral"

    def _build_context(self, memories: List, history: List, sentiment: str) -> str:
        """Build context for LLM"""
        context_parts = [self.system_prompt]

        if memories:
            context_parts.append("\nKullanıcı Hafızası:")
            for mem in memories:
                context_parts.append(f"- {mem['content']}")

        if sentiment == "positive":
            context_parts.append("\nKullanıcı şu an mutlu, motive edici yanıt ver.")
        elif sentiment == "negative":
            context_parts.append("\nKullanıcı şu an üzgün, empatik yanıt ver.")

        return "\n".join(context_parts)

    async def _generate_response(self, message: str, context: str) -> str:
        """Generate response using LLM"""
        # Call Gemini API
        # Implementation here
        pass

    async def _generate_suggestions(self, response: str) -> List[str]:
        """Generate follow-up suggestions"""
        # Generate 2-3 follow-up suggestions based on response
        return []

    async def health_check(self) -> bool:
        """Check if engine is healthy"""
        # Check LLM API availability
        return True

    def get_model_info(self) -> Dict[str, str]:
        """Get model information"""
        return {
            "model": self.model_name,
            "provider": "Google",
            "type": "Chat"
        }
```

## 3. Sentiment Engine

```python
# app/engines/sentiment_engine.py
from typing import Dict, Any
from app.engines.base import BaseAIEngine

class SentimentEngine(BaseAIEngine):
    """
    Sentiment Analysis Engine
    Features:
    - Text sentiment analysis
    - Emotion detection
    - Mood tracking
    """

    def __init__(self):
        self.model_name = "sentiment-analyzer"

    async def process(self, input_data: Dict[str, Any]) -> Dict[str, Any]:
        """
        Analyze sentiment
        
        Args:
            input_data: {
                "text": str,
                "user_id": Optional[str]
            }
        
        Returns:
            {
                "sentiment": str,  # positive, negative, neutral
                "confidence": float,
                "emotions": Dict[str, float],
                "mood": str
            }
        """
        text = input_data.get("text", "")

        # Analyze sentiment
        sentiment = await self._analyze_sentiment(text)
        emotions = await self._detect_emotions(text)
        mood = self._determine_mood(sentiment, emotions)

        return {
            "sentiment": sentiment,
            "confidence": 0.85,
            "emotions": emotions,
            "mood": mood
        }

    async def _analyze_sentiment(self, text: str) -> str:
        """Analyze overall sentiment"""
        # Implementation
        pass

    async def _detect_emotions(self, text: str) -> Dict[str, float]:
        """Detect specific emotions"""
        # Implementation
        return {
            "joy": 0.1,
            "sadness": 0.2,
            "anger": 0.05,
            "fear": 0.1,
            "surprise": 0.3
        }

    def _determine_mood(self, sentiment: str, emotions: Dict) -> str:
        """Determine overall mood"""
        # Implementation
        return "calm"

    async def health_check(self) -> bool:
        return True

    def get_model_info(self) -> Dict[str, str]:
        return {
            "model": self.model_name,
            "provider": "Custom",
            "type": "Sentiment"
        }
```

## 4. Memory Engine

```python
# app/engines/memory_engine.py
from typing import Dict, Any, List
from app.engines.base import BaseAIEngine

class MemoryEngine(BaseAIEngine):
    """
    Memory Management Engine
    Features:
    - Short-term memory (conversation context)
    - Long-term memory (user preferences, reading history)
    - Vector similarity search
    - Memory consolidation
    """

    def __init__(self):
        self.model_name = "memory-manager"
        self.short_term_limit = 10  # Last 10 interactions
        self.long_term_limit = 1000  # Max 1000 memories

    async def process(self, input_data: Dict[str, Any]) -> Dict[str, Any]:
        """
        Process memory operation
        
        Args:
            input_data: {
                "operation": str,  # save, retrieve, search, consolidate
                "user_id": str,
                "content": Optional[str],
                "metadata": Optional[Dict],
                "query": Optional[str],
                "limit": Optional[int]
            }
        
        Returns:
            {
                "success": bool,
                "memories": List[Dict],
                "operation": str
            }
        """
        operation = input_data.get("operation")
        user_id = input_data.get("user_id")

        if operation == "save":
            return await self._save_memory(input_data)
        elif operation == "retrieve":
            return await self._retrieve_memories(user_id, input_data)
        elif operation == "search":
            return await self._search_memories(user_id, input_data)
        elif operation == "consolidate":
            return await self._consolidate_memories(user_id)

    async def _save_memory(self, data: Dict) -> Dict:
        """Save memory to database"""
        # Implementation
        return {"success": True, "operation": "save"}

    async def _retrieve_memories(self, user_id: str, data: Dict) -> Dict:
        """Retrieve memories for user"""
        # Implementation
        return {"success": True, "memories": [], "operation": "retrieve"}

    async def _search_memories(self, user_id: str, data: Dict) -> Dict:
        """Search memories using vector similarity"""
        # Implementation
        return {"success": True, "memories": [], "operation": "search"}

    async def _consolidate_memories(self, user_id: str) -> Dict:
        """Consolidate similar memories"""
        # Implementation
        return {"success": True, "operation": "consolidate"}

    async def health_check(self) -> bool:
        return True

    def get_model_info(self) -> Dict[str, str]:
        return {
            "model": self.model_name,
            "provider": "Custom",
            "type": "Memory"
        }
```

## 5. Recommendation Engine

```python
# app/engines/recommendation_engine.py
from typing import Dict, Any, List
from app.engines.base import BaseAIEngine

class RecommendationEngine(BaseAIEngine):
    """
    Recommendation Engine
    Features:
    - Collaborative filtering
    - Content-based filtering
    - Hybrid approach
    - Real-time personalization
    """

    def __init__(self):
        self.model_name = "recommender-v1"
        self.strategies = ["collaborative", "content-based", "hybrid"]

    async def process(self, input_data: Dict[str, Any]) -> Dict[str, Any]:
        """
        Generate recommendations
        
        Args:
            input_data: {
                "user_id": str,
                "strategy": Optional[str],
                "limit": Optional[int],
                "category": Optional[str],
                "mood": Optional[str]
            }
        
        Returns:
            {
                "recommendations": List[Dict],
                "strategy": str,
                "confidence": float
            }
        """
        user_id = input_data.get("user_id")
        strategy = input_data.get("strategy", "hybrid")
        limit = input_data.get("limit", 10)

        if strategy == "collaborative":
            recommendations = await self._collaborative_filtering(user_id, limit)
        elif strategy == "content-based":
            recommendations = await self._content_based_filtering(user_id, limit)
        else:
            recommendations = await self._hybrid_filtering(user_id, limit)

        return {
            "recommendations": recommendations,
            "strategy": strategy,
            "confidence": 0.85
        }

    async def _collaborative_filtering(self, user_id: str, limit: int) -> List:
        """Collaborative filtering"""
        # Implementation
        return []

    async def _content_based_filtering(self, user_id: str, limit: int) -> List:
        """Content-based filtering"""
        # Implementation
        return []

    async def _hybrid_filtering(self, user_id: str, limit: int) -> List:
        """Hybrid approach"""
        # Implementation
        return []

    async def health_check(self) -> bool:
        return True

    def get_model_info(self) -> Dict[str, str]:
        return {
            "model": self.model_name,
            "provider": "Custom",
            "type": "Recommendation"
        }
```
