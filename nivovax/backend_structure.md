# Nivovax Backend Structure (FastAPI)

```
nivovax-backend/
├── app/
│   ├── __init__.py
│   ├── main.py                    # FastAPI app entry point
│   ├── config.py                  # Configuration settings
│   │
│   ├── core/                      # Core functionality
│   │   ├── __init__.py
│   │   ├── security.py            # JWT, Password hashing
│   │   ├── dependencies.py        # Dependency injection
│   │   └── exceptions.py          # Custom exceptions
│   │
│   ├── api/                       # API Routes
│   │   ├── __init__.py
│   │   ├── deps.py                # API dependencies
│   │   ├── v1/                    # API Version 1
│   │   │   ├── __init__.py
│   │   │   ├── router.py          # Main router
│   │   │   ├── auth.py            # Authentication endpoints
│   │   │   ├── users.py           # User endpoints
│   │   │   ├── books.py           # Book endpoints
│   │   │   ├── ai.py              # AI endpoints
│   │   │   ├── recommendations.py # Recommendation endpoints
│   │   │   └── analytics.py       # Analytics endpoints
│   │   │
│   ├── services/                  # Business Logic (Service Layer)
│   │   ├── __init__.py
│   │   ├── auth_service.py        # Authentication service
│   │   ├── user_service.py        # User management
│   │   ├── book_service.py        # Book management
│   │   ├── ai_service.py          # AI orchestration
│   │   ├── memory_service.py      # Memory management
│   │   ├── recommendation_service.py # Recommendation logic
│   │   └── analytics_service.py   # Analytics logic
│   │
│   ├── engines/                   # AI Engines
│   │   ├── __init__.py
│   │   ├── base.py                # Base engine interface
│   │   ├── chat_engine.py         # Chat AI engine
│   │   ├── sentiment_engine.py    # Sentiment analysis
│   │   ├── memory_engine.py       # Memory management
│   │   └── recommendation_engine.py # Recommendation engine
│   │
│   ├── models/                    # Database Models
│   │   ├── __init__.py
│   │   ├── user.py                # User model
│   │   ├── book.py                # Book model
│   │   ├── review.py              # Review model
│   │   ├── interaction.py         # User interaction model
│   │   └── memory.py              # Memory model
│   │
│   ├── schemas/                   # Pydantic Schemas (DTO)
│   │   ├── __init__.py
│   │   ├── user.py                # User schemas
│   │   ├── book.py                # Book schemas
│   │   ├── ai.py                  # AI schemas
│   │   └── recommendation.py      # Recommendation schemas
│   │
│   ├── repositories/              # Data Access Layer
│   │   ├── __init__.py
│   │   ├── base.py                # Base repository
│   │   ├── user_repository.py     # User data access
│   │   ├── book_repository.py     # Book data access
│   │   └── memory_repository.py   # Memory data access
│   │
│   ├── database/                  # Database connections
│   │   ├── __init__.py
│   │   ├── firestore.py           # Firestore connection
│   │   ├── postgres.py            # PostgreSQL connection
│   │   └── redis.py               # Redis connection
│   │
│   ├── utils/                     # Utilities
│   │   ├── __init__.py
│   │   ├── logger.py              # Logging configuration
│   │   ├── cache.py               # Cache utilities
│   │   └── validators.py          # Custom validators
│   │
│   └── tests/                     # Tests
│       ├── __init__.py
│       ├── conftest.py            # Test configuration
│       ├── test_api/              # API tests
│       ├── test_services/         # Service tests
│       └── test_engines/          # Engine tests
│
├── alembic/                       # Database migrations (PostgreSQL)
│   ├── versions/
│   └── env.py
│
├── requirements.txt               # Python dependencies
├── .env.example                   # Environment variables template
├── .env                           # Environment variables (gitignored)
├── docker-compose.yml             # Docker configuration
├── Dockerfile                     # Docker image
├── pyproject.toml                 # Project configuration
└── README.md                      # Documentation
```

## Katman Görevleri

### 1. **api/ (Presentation Layer)**
- HTTP isteklerini alır
- Input validation yapar
- Service layer'a çağrı yapar
- Response formatlar
- Error handling yapar

### 2. **services/ (Business Logic Layer)**
- İş mantığını içerir
- Birden fazla repository/engine koordine eder
- Transaction yönetimi yapar
- Business rules uygular

### 3. **engines/ (AI Layer)**
- AI modellerini içerir
- LLM, ML modellerini yönetir
- Memory, sentiment, recommendation logic
- Model caching ve optimization

### 4. **repositories/ (Data Access Layer)**
- Database işlemlerini yapar
- CRUD operasyonları
- Query optimization
- Data transformation

### 5. **models/ (Database Models)**
- Database tablo yapıları
- ORM/ODM mappings
- Relationships

### 6. **schemas/ (DTO Layer)**
- API input/output validation
- Serialization/Deserialization
- Data transformation

### 7. **core/ (Infrastructure)**
- Security, logging, caching
- Configuration management
- Common utilities
