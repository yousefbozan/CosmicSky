# Scalability Recommendations

## 1. Horizontal Scaling

### Load Balancing
```yaml
# docker-compose.yml
version: '3.8'
services:
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
    depends_on:
      - backend-1
      - backend-2
      - backend-3

  backend-1:
    build: ./backend
    environment:
      - INSTANCE_ID=1

  backend-2:
    build: ./backend
    environment:
      - INSTANCE_ID=2

  backend-3:
    build: ./backend
    environment:
      - INSTANCE_ID=3
```

### Nginx Configuration
```nginx
# nginx.conf
upstream backend {
    least_conn;
    server backend-1:8000;
    server backend-2:8000;
    server backend-3:8000;
}

server {
    listen 80;
    server_name api.nivovax.com;

    location / {
        proxy_pass http://backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

## 2. Database Scaling

### Firestore Scaling
```python
# Firestore automatically scales
# Best practices:
# - Use composite indexes for complex queries
# - Limit result sets with pagination
# - Avoid large documents (>1MB)
# - Use subcollections for related data

# Example: Pagination
async def get_books_paginated(page: int = 1, page_size: int = 20):
    start_after = None
    if page > 1:
        last_doc = await get_last_doc(page - 1, page_size)
        start_after = last_doc
    
    books = await firestore.collection('books')\
        .order_by('created_at', direction='DESCENDING')\
        .start_after(start_after)\
        .limit(page_size)\
        .get()
    
    return books
```

### PostgreSQL Scaling
```sql
-- Read replicas for read-heavy operations
-- Primary for writes, replicas for reads

-- Connection pooling
-- Use PgBouncer for connection pooling
-- Max connections per instance: 100
-- Pool size: 20

-- Partitioning for large tables
CREATE TABLE analytics_events_partitioned (
    id BIGSERIAL,
    user_id VARCHAR(255),
    event_type VARCHAR(100),
    created_at TIMESTAMP WITH TIME ZONE
) PARTITION BY RANGE (created_at);

-- Monthly partitions
CREATE TABLE analytics_events_2026_01 PARTITION OF analytics_events_partitioned
    FOR VALUES FROM ('2026-01-01') TO ('2026-02-01');
```

### Redis Scaling
```python
# Redis Cluster for horizontal scaling
# Sentinel for high availability

# Configuration
REDIS_CLUSTER = [
    {"host": "redis-1", "port": 6379},
    {"host": "redis-2", "port": 6379},
    {"host": "redis-3", "port": 6379},
]

# Use Redis Sentinel for failover
REDIS_SENTINEL = {
    "masters": [
        {"name": "mymaster", "host": "redis-1", "port": 26379}
    ]
}
```

## 3. Caching Strategy

### Multi-Level Caching
```python
# app/utils/cache.py
from functools import wraps
import json
import hashlib

class CacheManager:
    def __init__(self, redis_client, local_cache_size=1000):
        self.redis = redis_client
        self.local_cache = {}  # Simple in-memory cache
        self.local_cache_size = local_cache_size
    
    async def get(self, key: str) -> Optional[Any]:
        # Level 1: Local cache (fastest)
        if key in self.local_cache:
            return self.local_cache[key]
        
        # Level 2: Redis cache
        cached = await self.redis.get(key)
        if cached:
            data = json.loads(cached)
            self.local_cache[key] = data  # Promote to local cache
            return data
        
        return None
    
    async def set(self, key: str, value: Any, ttl: int = 3600):
        # Set in both caches
        self.local_cache[key] = value
        
        # Limit local cache size
        if len(self.local_cache) > self.local_cache_size:
            self.local_cache.pop(next(iter(self.local_cache)))
        
        await self.redis.setex(key, ttl, json.dumps(value))

def cache_result(ttl: int = 3600):
    def decorator(func):
        @wraps(func)
        async def wrapper(*args, **kwargs):
            # Generate cache key
            key_parts = [func.__name__] + [str(arg) for arg in args]
            key = hashlib.md5("|".join(key_parts).encode()).hexdigest()
            
            # Try cache
            cached = await cache_manager.get(key)
            if cached:
                return cached
            
            # Execute function
            result = await func(*args, **kwargs)
            
            # Cache result
            await cache_manager.set(key, result, ttl)
            
            return result
        return wrapper
    return decorator

# Usage
@cache_result(ttl=1800)  # 30 minutes
async def get_popular_books():
    return await book_repository.find_popular()
```

### Cache Invalidation
```python
# Invalidate cache when data changes
async def update_book(book_id: str, data: dict):
    # Update database
    await book_repository.update(book_id, data)
    
    # Invalidate related caches
    cache_keys = [
        f"book:{book_id}",
        f"popular_books",
        f"books_by_genre:{data.get('genre')}",
    ]
    
    for key in cache_keys:
        await cache_manager.delete(key)
```

## 4. Asynchronous Processing

### Background Tasks with Celery
```python
# app/tasks/celery_app.py
from celery import Celery

celery_app = Celery(
    "nivovax",
    broker="redis://localhost:6379/0",
    backend="redis://localhost:6379/1"
)

# app/tasks/ai_tasks.py
@celery_app.task
def generate_recommendations_async(user_id: str):
    """Generate recommendations in background"""
    # Heavy AI processing
    recommendations = recommendation_engine.generate(user_id)
    
    # Cache results
    cache_manager.set(f"recommendations:{user_id}", recommendations)
    
    return recommendations

@celery_app.task
def consolidate_memories_async(user_id: str):
    """Consolidate memories in background"""
    memory_service.consolidate_memories(user_id)
```

### Message Queue with RabbitMQ
```python
# app/utils/message_queue.py
import pika

class MessageQueue:
    def __init__(self, rabbitmq_url: str):
        self.connection = pika.BlockingConnection(pika.URLParameters(rabbitmq_url))
        self.channel = self.connection.channel()
    
    def publish(self, queue: str, message: dict):
        self.channel.queue_declare(queue=queue, durable=True)
        self.channel.basic_publish(
            exchange='',
            routing_key=queue,
            body=json.dumps(message),
            properties=pika.BasicProperties(
                delivery_mode=2  # Persistent
            )
        )
    
    def consume(self, queue: str, callback):
        self.channel.queue_declare(queue=queue, durable=True)
        self.channel.basic_consume(
            queue=queue,
            on_message_callback=callback,
            auto_ack=True
        )
        self.channel.start_consuming()

# Usage
mq = MessageQueue("amqp://localhost")
mq.publish("analytics_events", {"event_type": "book_open", "user_id": "user123"})
```

## 5. Microservices Architecture

### Service Split
```
nivovax-services/
├── auth-service/          # Authentication & Authorization
├── user-service/          # User management
├── book-service/          # Book catalog
├── ai-service/            # AI & ML operations
├── recommendation-service/# Recommendation engine
├── analytics-service/     # Analytics & reporting
└── notification-service/  # Notifications
```

### Service Communication
```python
# Use gRPC for inter-service communication (fast, efficient)
# Use REST for external API calls

# proto/user.proto
syntax = "proto3";

service UserService {
  rpc GetUser(GetUserRequest) returns (GetUserResponse);
  rpc UpdateUser(UpdateUserRequest) returns (UpdateUserResponse);
}

message GetUserRequest {
  string user_id = 1;
}

message GetUserResponse {
  User user = 1;
}

# Python implementation
import grpc
from proto import user_pb2, user_pb2_grpc

class UserServiceClient:
    def __init__(self, host: str, port: int):
        self.channel = grpc.insecure_channel(f"{host}:{port}")
        self.stub = user_pb2_grpc.UserServiceStub(self.channel)
    
    async def get_user(self, user_id: str):
        request = user_pb2.GetUserRequest(user_id=user_id)
        response = await self.stub.GetUser(request)
        return response.user
```

## 6. CDN & Static Assets

### Cloudflare CDN
```python
# Serve static assets via CDN
# app/config.py
class Settings(BaseSettings):
    CDN_URL: str = "https://cdn.nivovax.com"
    STATIC_BUCKET: str = "nivovax-static"

# Upload to CDN
import boto3

s3_client = boto3.client('s3')

async def upload_to_cdn(file_path: str, object_key: str):
    s3_client.upload_file(
        file_path,
        settings.STATIC_BUCKET,
        object_key,
        ExtraArgs={
            'CacheControl': 'max-age=31536000',  # 1 year
            'ContentType': 'image/jpeg'
        }
    )
    return f"{settings.CDN_URL}/{object_key}"
```

### Image Optimization
```python
# Optimize images before serving
from PIL import Image
import io

def optimize_image(image_path: str, max_width: int = 800):
    img = Image.open(image_path)
    
    # Resize if needed
    if img.width > max_width:
        ratio = max_width / img.width
        new_height = int(img.height * ratio)
        img = img.resize((max_width, new_height), Image.LANCZOS)
    
    # Convert to WebP (better compression)
    output = io.BytesIO()
    img.save(output, format='WebP', quality=85)
    
    return output.getvalue()
```

## 7. Database Optimization

### Connection Pooling
```python
# SQLAlchemy connection pool
from sqlalchemy import create_engine
from sqlalchemy.pool import QueuePool

engine = create_engine(
    DATABASE_URL,
    poolclass=QueuePool,
    pool_size=20,
    max_overflow=10,
    pool_pre_ping=True,  # Check connection health
    pool_recycle=3600,   # Recycle connections after 1 hour
)
```

### Query Optimization
```python
# Use indexes efficiently
# Avoid N+1 queries
# Use select_related/prefetch_loading

# ❌ Bad (N+1 queries)
users = db.query(User).all()
for user in users:
    books = db.query(Book).filter(Book.user_id == user.id).all()

# ✅ Good (single query with join)
users = db.query(User).options(
    selectinload(User.books)
).all()

# Use pagination
async def get_books(page: int = 1, page_size: int = 20):
    offset = (page - 1) * page_size
    return db.query(Book)\
        .offset(offset)\
        .limit(page_size)\
        .all()
```

## 8. Monitoring & Alerting

### Prometheus Metrics
```python
# app/utils/metrics.py
from prometheus_client import Counter, Histogram, Gauge

# Define metrics
request_count = Counter(
    'api_requests_total',
    'Total API requests',
    ['method', 'endpoint', 'status']
)

request_duration = Histogram(
    'api_request_duration_seconds',
    'API request duration',
    ['method', 'endpoint']
)

active_connections = Gauge(
    'active_connections',
    'Active database connections'
)

# Middleware to track metrics
@app.middleware("http")
async def metrics_middleware(request: Request, call_next):
    start_time = time.time()
    
    response = await call_next(request)
    
    duration = time.time() - start_time
    
    request_count.labels(
        method=request.method,
        endpoint=request.url.path,
        status=response.status_code
    ).inc()
    
    request_duration.labels(
        method=request.method,
        endpoint=request.url.path
    ).observe(duration)
    
    return response
```

### Health Checks
```python
@app.get("/health")
async def health_check():
    checks = {
        "database": await check_database(),
        "redis": await check_redis(),
        "firebase": await check_firebase(),
        "ai_service": await check_ai_service()
    }
    
    all_healthy = all(checks.values())
    status_code = 200 if all_healthy else 503
    
    return JSONResponse(
        status_code=status_code,
        content={
            "status": "healthy" if all_healthy else "unhealthy",
            "checks": checks
        }
    )
```

## 9. Auto Scaling

### Kubernetes Deployment
```yaml
# k8s/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nivovax-backend
spec:
  replicas: 3
  selector:
    matchLabels:
      app: nivovax-backend
  template:
    metadata:
      labels:
        app: nivovax-backend
    spec:
      containers:
      - name: backend
        image: nivovax/backend:latest
        ports:
        - containerPort: 8000
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /health
            port: 8000
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /health
            port: 8000
          initialDelaySeconds: 5
          periodSeconds: 5

---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: nivovax-backend-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: nivovax-backend
  minReplicas: 3
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: 80
```

## 10. Performance Optimization

### Response Compression
```python
# app/main.py
from fastapi.middleware.gzip import GZipMiddleware

app.add_middleware(GZipMiddleware, minimum_size=1000)
```

### Database Read Replicas
```python
# Configure read replicas for read-heavy operations
class DatabaseConfig:
    PRIMARY_DB_URL = os.getenv("PRIMARY_DB_URL")
    REPLICA_DB_URLS = os.getenv("REPLICA_DB_URLS", "").split(",")

def get_read_db():
    """Get a read replica connection"""
    replica_urls = DatabaseConfig.REPLICA_DB_URLS
    if replica_urls:
        # Round-robin selection
        replica_url = replica_urls[hash(threading.get_id()) % len(replica_urls)]
        return create_engine(replica_url)
    return create_engine(DatabaseConfig.PRIMARY_DB_URL)

# Use for read operations
async def get_books():
    db = get_read_db()
    return db.query(Book).all()

# Use primary for write operations
async def create_book(data: dict):
    db = create_engine(DatabaseConfig.PRIMARY_DB_URL)
    return db.execute(insert(Book).values(data))
```

## Scaling Milestones

### Phase 1: 0-1,000 Users
- Single server
- Firestore only
- Basic caching

### Phase 2: 1,000-10,000 Users
- Load balancer
- 2-3 backend instances
- Redis cache
- PostgreSQL for analytics

### Phase 3: 10,000-100,000 Users
- Microservices split
- CDN for static assets
- Read replicas
- Background tasks (Celery)

### Phase 4: 100,000+ Users
- Kubernetes cluster
- Auto scaling
- Vector DB for semantic search
- Advanced monitoring
