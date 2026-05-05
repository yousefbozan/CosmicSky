# Nivovax AI FastAPI Backend

## Backend Klasör Yapısı

```
nivovax-backend/
├── app/
│   ├── __init__.py
│   ├── main.py                    # FastAPI app entry point
│   ├── config.py                  # Configuration
│   ├── core/
│   │   ├── __init__.py
│   │   ├── security.py            # JWT, authentication
│   │   └── database.py            # Database connections
│   ├── models/
│   │   ├── __init__.py
│   │   ├── ai_message.py          # AI message models
│   │   ├── ai_memory.py           # AI memory models
│   │   └── recommendation.py      # Recommendation models
│   ├── schemas/
│   │   ├── __init__.py
│   │   ├── ai_schemas.py          # Request/Response schemas
│   │   └── user_schemas.py        # User schemas
│   ├── services/
│   │   ├── __init__.py
│   │   ├── ai_service.py          # Main AI service
│   │   ├── chat_service.py        # Chat service
│   │   ├── memory_service.py      # Memory service
│   │   └── recommendation_service.py # Recommendation service
│   ├── engines/
│   │   ├── __init__.py
│   │   ├── chat_engine.py         # Chat logic
│   │   ├── memory_engine.py       # Memory logic
│   │   └── recommendation_engine.py # Recommendation logic
│   ├── repositories/
│   │   ├── __init__.py
│   │   ├── firestore_repo.py      # Firestore operations
│   │   └── postgres_repo.py       # PostgreSQL operations
│   └── api/
│       ├── __init__.py
│       ├── deps.py                # Dependencies
│       └── v1/
│           ├── __init__.py
│           ├── router.py          # Main router
│           ├── auth.py            # Auth endpoints
│           ├── chat.py            # Chat endpoints
│           ├── memory.py          # Memory endpoints
│           └── recommendations.py # Recommendation endpoints
├── requirements.txt
├── Dockerfile
└── .env
```

---

## 1. Main Application (app/main.py)

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api.v1.router import api_router
from app.core.config import settings

app = FastAPI(
    title="Nivovax AI API",
    description="AI-powered book recommendation system",
    version="1.0.0"
)

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Production'da specific origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(api_router, prefix="/api/v1")

@app.get("/health")
async def health_check():
    return {"status": "healthy", "version": "1.0.0"}
```

---

## 2. Configuration (app/config.py)

```python
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    # Firebase
    FIREBASE_PROJECT_ID: str
    FIREBASE_API_KEY: str
    FIREBASE_AUTH_DOMAIN: str
    FIREBASE_STORAGE_BUCKET: str
    
    # PostgreSQL
    POSTGRES_HOST: str = "localhost"
    POSTGRES_PORT: int = 5432
    POSTGRES_DB: str = "nivovax"
    POSTGRES_USER: str = "postgres"
    POSTGRES_PASSWORD: str
    
    # Redis
    REDIS_HOST: str = "localhost"
    REDIS_PORT: int = 6379
    REDIS_DB: int = 0
    
    # JWT
    JWT_SECRET_KEY: str
    JWT_ALGORITHM: str = "HS256"
    JWT_ACCESS_TOKEN_EXPIRE_MINUTES: int = 30
    
    # AI
    AI_MODEL_TYPE: str = "rule_based"  # rule_based, gemini, local
    
    class Config:
        env_file = ".env"

settings = Settings()
```

---

## 3. AI Chat Endpoint (app/api/v1/chat.py)

```python
from fastapi import APIRouter, Depends, HTTPException
from app.schemas.ai_schemas import ChatRequest, ChatResponse
from app.services.chat_service import ChatService
from app.api.deps import get_current_user

router = APIRouter()

@router.post("/chat", response_model=ChatResponse)
async def chat(
    request: ChatRequest,
    current_user: dict = Depends(get_current_user),
    chat_service: ChatService = Depends()
):
    """
    AI ile sohbet et
    """
    try:
        response = await chat_service.chat(
            user_id=current_user["uid"],
            message=request.message,
            conversation_id=request.conversation_id
        )
        return ChatResponse(
            success=True,
            response=response,
            conversation_id=request.conversation_id
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/chat/history")
async def get_chat_history(
    conversation_id: str,
    current_user: dict = Depends(get_current_user),
    chat_service: ChatService = Depends()
):
    """
    Sohbet geçmişini getir
    """
    try:
        history = await chat_service.get_history(
            user_id=current_user["uid"],
            conversation_id=conversation_id
        )
        return {"success": True, "history": history}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
```

---

## 4. AI Memory Endpoint (app/api/v1/memory.py)

```python
from fastapi import APIRouter, Depends, HTTPException
from app.schemas.ai_schemas import MemoryRequest, MemoryResponse
from app.services.memory_service import MemoryService
from app.api.deps import get_current_user

router = APIRouter()

@router.post("/memory", response_model=MemoryResponse)
async def save_memory(
    request: MemoryRequest,
    current_user: dict = Depends(get_current_user),
    memory_service: MemoryService = Depends()
):
    """
    Kullanıcı hafızasını kaydet
    """
    try:
        await memory_service.save_memory(
            user_id=current_user["uid"],
            memory_type=request.type,
            content=request.content,
            metadata=request.metadata
        )
        return MemoryResponse(success=True, message="Memory saved")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/memory")
async def get_memories(
    memory_type: str = None,
    current_user: dict = Depends(get_current_user),
    memory_service: MemoryService = Depends()
):
    """
    Kullanıcı hafızasını getir
    """
    try:
        memories = await memory_service.get_memories(
            user_id=current_user["uid"],
            memory_type=memory_type
        )
        return {"success": True, "memories": memories}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
```

---

## 5. AI Recommendation Endpoint (app/api/v1/recommendations.py)

```python
from fastapi import APIRouter, Depends, HTTPException
from app.schemas.ai_schemas import RecommendationRequest, RecommendationResponse
from app.services.recommendation_service import RecommendationService
from app.api.deps import get_current_user

router = APIRouter()

@router.post("/recommendations", response_model=RecommendationResponse)
async def get_recommendations(
    request: RecommendationRequest,
    current_user: dict = Depends(get_current_user),
    recommendation_service: RecommendationService = Depends()
):
    """
    Kişiselleştirilmiş kitap önerileri al
    """
    try:
        recommendations = await recommendation_service.get_recommendations(
            user_id=current_user["uid"],
            strategy=request.strategy,
            limit=request.limit
        )
        return RecommendationResponse(
            success=True,
            recommendations=recommendations,
            strategy=request.strategy
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
```

---

## 6. Chat Service (app/services/chat_service.py)

```python
from typing import Optional
from app.engines.chat_engine import ChatEngine
from app.repositories.firestore_repo import FirestoreRepository

class ChatService:
    def __init__(self):
        self.chat_engine = ChatEngine()
        self.firestore_repo = FirestoreRepository()
    
    async def chat(
        self,
        user_id: str,
        message: str,
        conversation_id: Optional[str] = None
    ) -> str:
        # 1. Save user message
        await self.firestore_repo.save_message(
            user_id=user_id,
            role="user",
            content=message,
            conversation_id=conversation_id
        )
        
        # 2. Get AI response
        response = await self.chat_engine.generate_response(
            user_id=user_id,
            message=message,
            conversation_id=conversation_id
        )
        
        # 3. Save AI response
        await self.firestore_repo.save_message(
            user_id=user_id,
            role="assistant",
            content=response,
            conversation_id=conversation_id
        )
        
        return response
    
    async def get_history(
        self,
        user_id: str,
        conversation_id: str
    ) -> list:
        return await self.firestore_repo.get_messages(
            user_id=user_id,
            conversation_id=conversation_id
        )
```

---

## 7. Chat Engine (app/engines/chat_engine.py)

```python
from typing import Optional
import re

class ChatEngine:
    def __init__(self):
        # Rule-based responses
        self.responses = {
            "greeting": [
                "Merhaba! Bugün sana nasıl yardımcı olabilirim?",
                "Selam! Kitap önerisi mi istersin?",
                "Hoş geldin! Nivovax AI seninle."
            ],
            "book_recommendation": [
                "Hangi tür kitapları seversin? Felsefe, psikoloji, roman?",
                "Son zamanlarda okuduğun en iyi kitap hangisiydi?",
                "Favori yazarların kimler?"
            ],
            "thanks": [
                "Rica ederim! Başka bir şey sorabilirsin.",
                "Ne demek, her zaman buradayım!",
                "Görüşmek üzere!"
            ],
            "default": [
                "Bunu anlayamadım. Başka şekilde sorabilir misin?",
                "Kitaplarla ilgili sorular sorabilirsin.",
                "Ne tür bir yardıma ihtiyacın var?"
            ]
        }
    
    async def generate_response(
        self,
        user_id: str,
        message: str,
        conversation_id: Optional[str] = None
    ) -> str:
        # Simple rule-based logic
        message_lower = message.lower()
        
        # Detect intent
        if self._is_greeting(message_lower):
            return self._get_random_response("greeting")
        elif self._is_book_recommendation(message_lower):
            return self._get_random_response("book_recommendation")
        elif self._is_thanks(message_lower):
            return self._get_random_response("thanks")
        else:
            return self._get_random_response("default")
    
    def _is_greeting(self, message: str) -> bool:
        greetings = ["merhaba", "selam", "hey", "hi", "hello"]
        return any(g in message for g in greetings)
    
    def _is_book_recommendation(self, message: str) -> bool:
        keywords = ["kitap", "öneri", "tavsiye", "recommendation"]
        return any(k in message for k in keywords)
    
    def _is_thanks(self, message: str) -> bool:
        thanks = ["teşekkür", "sağol", "thanks", "thank"]
        return any(t in message for t in thanks)
    
    def _get_random_response(self, category: str) -> str:
        import random
        return random.choice(self.responses[category])
```

---

## 8. Recommendation Engine (app/engines/recommendation_engine.py)

```python
from typing import List
from app.repositories.firestore_repo import FirestoreRepository

class RecommendationEngine:
    def __init__(self):
        self.firestore_repo = FirestoreRepository()
    
    async def get_recommendations(
        self,
        user_id: str,
        strategy: str = "content_based",
        limit: int = 10
    ) -> List[dict]:
        if strategy == "content_based":
            return await self._content_based_recommendations(user_id, limit)
        elif strategy == "collaborative":
            return await self._collaborative_recommendations(user_id, limit)
        else:
            return await self._hybrid_recommendations(user_id, limit)
    
    async def _content_based_recommendations(
        self,
        user_id: str,
        limit: int
    ) -> List[dict]:
        # Get user's reading history
        history = await self.firestore_repo.get_user_books(user_id)
        
        # Extract genres
        genres = set()
        for book in history:
            genres.update(book.get("genre", []))
        
        # Get books with similar genres
        recommendations = await self.firestore_repo.get_books_by_genres(
            list(genres),
            limit=limit
        )
        
        return recommendations
    
    async def _collaborative_recommendations(
        self,
        user_id: str,
        limit: int
    ) -> List[dict]:
        # Find similar users based on reading history
        # Recommend books they liked
        # Simplified: return popular books
        return await self.firestore_repo.get_popular_books(limit)
    
    async def _hybrid_recommendations(
        self,
        user_id: str,
        limit: int
    ) -> List[dict]:
        # Combine content-based and collaborative
        content_recs = await self._content_based_recommendations(user_id, limit // 2)
        collab_recs = await self._collaborative_recommendations(user_id, limit // 2)
        
        # Merge and deduplicate
        all_recs = content_recs + collab_recs
        seen = set()
        unique_recs = []
        
        for rec in all_recs:
            if rec["id"] not in seen:
                seen.add(rec["id"])
                unique_recs.append(rec)
        
        return unique_recs[:limit]
```

---

## 9. Firestore Repository (app/repositories/firestore_repo.py)

```python
from typing import List, Optional
import firebase_admin
from firebase_admin import credentials, firestore

class FirestoreRepository:
    def __init__(self):
        if not firebase_admin._apps:
            cred = credentials.Certificate("firebase-service-account.json")
            firebase_admin.initialize_app(cred)
        self.db = firestore.client()
    
    async def save_message(
        self,
        user_id: str,
        role: str,
        content: str,
        conversation_id: Optional[str] = None
    ):
        conv_id = conversation_id or f"user_{user_id}"
        self.db.collection("ai_conversations").document(conv_id)\
            .collection("messages").add({
                "user_id": user_id,
                "role": role,
                "content": content,
                "timestamp": firestore.SERVER_TIMESTAMP
            })
    
    async def get_messages(
        self,
        user_id: str,
        conversation_id: str
    ) -> List[dict]:
        docs = self.db.collection("ai_conversations").document(conversation_id)\
            .collection("messages").order_by("timestamp", direction="DESCENDING").limit(50).get()
        return [doc.to_dict() for doc in docs]
    
    async def get_user_books(self, user_id: str) -> List[dict]:
        docs = self.db.collection("user_books").where("user_id", "==", user_id).get()
        return [doc.to_dict() for doc in docs]
    
    async def get_books_by_genres(self, genres: List[str], limit: int) -> List[dict]:
        # Simplified: get all books and filter
        docs = self.db.collection("books").limit(limit).get()
        return [doc.to_dict() for doc in docs]
    
    async def get_popular_books(self, limit: int) -> List[dict]:
        docs = self.db.collection("books").order_by("rating", direction="DESCENDING").limit(limit).get()
        return [doc.to_dict() for doc in docs]
```

---

## 10. Schemas (app/schemas/ai_schemas.py)

```python
from pydantic import BaseModel
from typing import Optional, List

class ChatRequest(BaseModel):
    message: str
    conversation_id: Optional[str] = None

class ChatResponse(BaseModel):
    success: bool
    response: str
    conversation_id: Optional[str] = None

class MemoryRequest(BaseModel):
    type: str  # preference, conversation, behavior
    content: str
    metadata: Optional[dict] = None

class MemoryResponse(BaseModel):
    success: bool
    message: str

class RecommendationRequest(BaseModel):
    strategy: str = "hybrid"  # content_based, collaborative, hybrid
    limit: int = 10

class RecommendationResponse(BaseModel):
    success: bool
    recommendations: List[dict]
    strategy: str
```

---

## 11. Requirements.txt

```txt
fastapi==0.109.0
uvicorn[standard]==0.27.0
pydantic==2.5.3
pydantic-settings==2.1.0
firebase-admin==6.4.0
sqlalchemy==2.0.25
asyncpg==0.29.0
redis==5.0.1
python-multipart==0.0.6
python-jose[cryptography]==3.3.0
passlib[bcrypt]==1.7.4
```

---

## 12. Dockerfile

```dockerfile
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

---

## 13. .env.example

```env
# Firebase
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_API_KEY=your_api_key
FIREBASE_AUTH_DOMAIN=your_auth_domain
FIREBASE_STORAGE_BUCKET=your_storage_bucket

# PostgreSQL
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=nivovax
POSTGRES_USER=postgres
POSTGRES_PASSWORD=your_password

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_DB=0

# JWT
JWT_SECRET_KEY=your_secret_key_here
JWT_ALGORITHM=HS256
JWT_ACCESS_TOKEN_EXPIRE_MINUTES=30

# AI
AI_MODEL_TYPE=rule_based
```

---

## 14. Çalıştırma

```bash
# Virtual environment oluştur
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# Dependencies yükle
pip install -r requirements.txt

# .env dosyası oluştur
cp .env.example .env
# .env dosyasını doldur

# Başlat
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

---

## API Endpointleri

### Chat
- `POST /api/v1/chat` - AI ile sohbet et
- `GET /api/v1/chat/history` - Sohbet geçmişini getir

### Memory
- `POST /api/v1/memory` - Hafıza kaydet
- `GET /api/v1/memory` - Hafızayı getir

### Recommendations
- `POST /api/v1/recommendations` - Öneriler al
