# Security Recommendations

## 1. Authentication & Authorization

### JWT Token Security
```python
# app/core/security.py
from datetime import datetime, timedelta
from typing import Optional
from jose import JWTError, jwt
from passlib.context import CryptContext

class SecurityConfig:
    SECRET_KEY = os.getenv("JWT_SECRET_KEY")  # Minimum 32 characters
    ALGORITHM = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES = 30
    REFRESH_TOKEN_EXPIRE_DAYS = 7

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def create_access_token(data: dict, expires_delta: Optional[timedelta] = None):
    to_encode = data.copy()
    expire = datetime.utcnow() + (expires_delta or timedelta(minutes=30))
    to_encode.update({"exp": expire, "type": "access"})
    encoded_jwt = jwt.encode(to_encode, SecurityConfig.SECRET_KEY, algorithm=SecurityConfig.ALGORITHM)
    return encoded_jwt

def create_refresh_token(data: dict):
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(days=7)
    to_encode.update({"exp": expire, "type": "refresh"})
    encoded_jwt = jwt.encode(to_encode, SecurityConfig.SECRET_KEY, algorithm=SecurityConfig.ALGORITHM)
    return encoded_jwt

def verify_token(token: str):
    try:
        payload = jwt.decode(token, SecurityConfig.SECRET_KEY, algorithms=[SecurityConfig.ALGORITHM])
        return payload
    except JWTError:
        return None
```

### Password Security
```python
# Password requirements:
# - Minimum 8 characters
# - At least 1 uppercase letter
# - At least 1 lowercase letter
# - At least 1 number
# - At least 1 special character

import re

def validate_password(password: str) -> tuple[bool, str]:
    if len(password) < 8:
        return False, "Password must be at least 8 characters"
    if not re.search(r"[A-Z]", password):
        return False, "Password must contain at least 1 uppercase letter"
    if not re.search(r"[a-z]", password):
        return False, "Password must contain at least 1 lowercase letter"
    if not re.search(r"\d", password):
        return False, "Password must contain at least 1 number"
    if not re.search(r"[!@#$%^&*(),.?\":{}|<>]", password):
        return False, "Password must contain at least 1 special character"
    return True, "Password is valid"
```

### Rate Limiting
```python
# app/core/rate_limit.py
from fastapi import Request, HTTPException
from app.database.redis import redis_client

class RateLimiter:
    def __init__(self, redis_client):
        self.redis = redis_client
    
    async def check_rate_limit(
        self,
        user_id: str,
        endpoint: str,
        max_requests: int = 100,
        window_seconds: int = 60
    ):
        key = f"rate_limit:{user_id}:{endpoint}"
        current = await self.redis.incr(key)
        
        if current == 1:
            await self.redis.expire(key, window_seconds)
        
        if current > max_requests:
            raise HTTPException(
                status_code=429,
                detail="Rate limit exceeded"
            )
```

## 2. Data Encryption

### Sensitive Data Encryption
```python
# app/core/encryption.py
from cryptography.fernet import Fernet
import os

class EncryptionService:
    def __init__(self):
        self.key = os.getenv("ENCRYPTION_KEY").encode()
        self.cipher = Fernet(self.key)
    
    def encrypt(self, data: str) -> str:
        return self.cipher.encrypt(data.encode()).decode()
    
    def decrypt(self, encrypted_data: str) -> str:
        return self.cipher.decrypt(encrypted_data.encode()).decode()

# Use for:
# - User email (optional)
# - Personal notes
# - Sensitive preferences
```

### API Key Security
```python
# Never hardcode API keys
# Use environment variables

# .env file (gitignored)
GEMINI_API_KEY=your_gemini_api_key
OPENAI_API_KEY=your_openai_api_key
FIREBASE_PROJECT_ID=your_project_id
JWT_SECRET_KEY=your_jwt_secret_key_32_chars_minimum
ENCRYPTION_KEY=your_encryption_key

# app/config.py
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    GEMINI_API_KEY: str
    OPENAI_API_KEY: str
    FIREBASE_PROJECT_ID: str
    JWT_SECRET_KEY: str
    ENCRYPTION_KEY: str
    
    class Config:
        env_file = ".env"
        case_sensitive = True

settings = Settings()
```

## 3. API Security

### CORS Configuration
```python
# app/main.py
from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "https://nivovax.com",
        "https://www.nivovax.com",
        "http://localhost:3000",  # Development
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

### Input Validation
```python
# Use Pydantic for validation
from pydantic import BaseModel, EmailStr, Field, validator

class UserCreate(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=8, max_length=100)
    username: str = Field(..., min_length=3, max_length=30)
    
    @validator('username')
    def username_alphanumeric(cls, v):
        if not v.isalnum():
            raise ValueError('Username must be alphanumeric')
        return v
    
    @validator('password')
    def password_strength(cls, v):
        if not any(c.isupper() for c in v):
            raise ValueError('Password must contain uppercase letter')
        if not any(c.isdigit() for c in v):
            raise ValueError('Password must contain digit')
        return v
```

### SQL Injection Prevention
```python
# Use parameterized queries (SQLAlchemy ORM handles this)
# Never concatenate user input into SQL queries

from sqlalchemy.orm import Session

def get_user(db: Session, user_id: str):
    # ✅ Safe - parameterized query
    return db.query(User).filter(User.id == user_id).first()
    
    # ❌ Unsafe - SQL injection risk
    # return db.execute(f"SELECT * FROM users WHERE id = '{user_id}'")
```

### XSS Prevention
```python
# Sanitize user input before storing
from bleach import clean

def sanitize_html(text: str) -> str:
    return clean(text, tags=[], attributes={}, strip=True)

# Use for:
# - User reviews
# - User bio
# - Chat messages
```

## 4. Firebase Security Rules

### Firestore Security Rules
```javascript
// firestore.rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null && request.auth.uid == userId;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Books collection (public read, authenticated write)
    match /books/{bookId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // User books (user can only access their own)
    match /user_books/{docId} {
      allow read, write: if request.auth != null && 
        resource.data.user_id == request.auth.uid;
    }
    
    // Reviews
    match /reviews/{reviewId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        resource.data.user_id == request.auth.uid;
    }
    
    // Memories (user can only access their own)
    match /memories/{memoryId} {
      allow read, write: if request.auth != null && 
        resource.data.user_id == request.auth.uid;
    }
  }
}
```

### Authentication Rules
```javascript
// firebase auth rules
// Enable email/password authentication
// Enable Google OAuth
// Enable anonymous authentication (optional for MVP)
// Disable phone authentication (if not needed)
```

## 5. Network Security

### HTTPS Only
```python
# Force HTTPS in production
# app/config.py
class Settings(BaseSettings):
    ENVIRONMENT: str = "development"
    
    @property
    def is_production(self):
        return self.ENVIRONMENT == "production"

# app/main.py
from fastapi import Request

@app.middleware("http")
async def https_redirect_middleware(request: Request, call_next):
    if settings.is_production and request.url.scheme != "https":
        return RedirectResponse(
            url=request.url.replace(scheme="https"),
            status_code=301
        )
    response = await call_next(request)
    return response
```

### API Key Rotation
```python
# Implement API key rotation every 90 days
# Store multiple valid keys simultaneously during rotation

class APIKeyManager:
    def __init__(self):
        self.primary_key = os.getenv("API_KEY_PRIMARY")
        self.secondary_key = os.getenv("API_KEY_SECONDARY")
    
    def get_valid_key(self) -> str:
        # Check which key is currently valid
        return self.primary_key
```

## 6. Privacy & GDPR Compliance

### Data Minimization
```python
# Only collect necessary data
class UserCreate(BaseModel):
    email: EmailStr  # Required
    password: str  # Required
    username: str  # Required
    display_name: Optional[str] = None  # Optional
    bio: Optional[str] = None  # Optional
    # Don't collect unnecessary data like:
    # - Full address
    # - Phone number (unless needed)
    # - Date of birth (unless needed)
```

### Right to be Forgotten
```python
# app/services/user_service.py
async def delete_user_account(user_id: str):
    """
    Delete user account and all associated data
    - User profile
    - Reading history
    - Reviews
    - Memories
    - Analytics data
    """
    # Delete from Firestore
    await user_repository.delete(user_id)
    
    # Delete associated data
    await user_book_repository.delete_by_user(user_id)
    await review_repository.delete_by_user(user_id)
    await memory_repository.delete_by_user(user_id)
    
    # Delete from PostgreSQL analytics
    await analytics_repository.delete_by_user(user_id)
```

### Data Export
```python
async def export_user_data(user_id: str) -> dict:
    """
    Export all user data in GDPR-compliant format
    """
    return {
        "user": await user_repository.find_by_id(user_id),
        "reading_history": await user_book_repository.find_by_user(user_id),
        "reviews": await review_repository.find_by_user(user_id),
        "memories": await memory_repository.find_by_user(user_id),
        "analytics": await analytics_repository.find_by_user(user_id),
        "exported_at": datetime.utcnow().isoformat()
    }
```

## 7. Logging & Monitoring

### Security Logging
```python
import logging
from app.core.logger import get_logger

logger = get_logger(__name__)

async def log_security_event(
    event_type: str,
    user_id: str,
    details: dict,
    ip_address: str
):
    logger.warning(
        f"Security Event: {event_type}",
        extra={
            "user_id": user_id,
            "details": details,
            "ip_address": ip_address,
            "timestamp": datetime.utcnow().isoformat()
        }
    )
    
    # Also store in database for audit trail
    await system_logs_repository.create({
        "level": "WARNING",
        "service": "security",
        "message": f"Security event: {event_type}",
        "error_details": details,
        "user_id": user_id,
        "ip_address": ip_address
    })

# Log security events:
# - Failed login attempts
# - Suspicious activity
# - Rate limit violations
# - Unauthorized access attempts
# - Password changes
```

### Alerting
```python
# Set up alerts for:
# - Multiple failed login attempts (5 in 5 minutes)
# - Unusual API usage patterns
# - Database connection failures
# - High error rates (> 5%)
# - Memory/CPU usage > 80%

async def check_security_alerts():
    # Check for suspicious patterns
    failed_logins = await get_recent_failed_logins(minutes=5)
    if len(failed_logins) > 5:
        await send_security_alert(
            "Multiple failed login attempts detected",
            failed_logins
        )
```

## 8. Mobile Security (Flutter)

### Secure Storage
```dart
// Flutter secure storage
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final storage = FlutterSecureStorage(
  aOptions: AndroidOptions(
    encryptedSharedPreferences: true,
  ),
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.first_unlock,
  ),
);

// Store sensitive data
await storage.write(key: 'auth_token', value: token);

// Retrieve
String? token = await storage.read(key: 'auth_token');
```

### Certificate Pinning
```dart
// Implement SSL certificate pinning
import 'package:http/io_client.dart';
import 'dart:io';

SecurityContext context = SecurityContext.defaultContext;
context.setTrustedCertificatesBytes(certificateBytes);

HttpClient client = HttpClient(context: context);
IOClient ioClient = IOClient(client);
```

### Root/Jailbreak Detection
```dart
// Check for rooted/jailbroken device
import 'package:device_info_plus/device_info_plus.dart';

Future<bool> isDeviceSecure() async {
  if (Platform.isAndroid) {
    AndroidDeviceInfo androidInfo = await DeviceInfoPlugin().androidInfo;
    // Check for root indicators
    return !androidInfo.isPhysicalDevice; // Simplified
  } else if (Platform.isIOS) {
    // Check for jailbreak indicators
    return true;
  }
  return true;
}
```

## 9. Best Practices

### Development
- ✅ Use environment variables for secrets
- ✅ Never commit .env files
- ✅ Use .env.example as template
- ✅ Implement proper error handling
- ✅ Validate all inputs
- ✅ Use parameterized queries
- ✅ Implement rate limiting
- ✅ Log security events

### Production
- ✅ Use HTTPS only
- ✅ Enable CORS properly
- ✅ Implement API key rotation
- ✅ Regular security audits
- ✅ Keep dependencies updated
- ✅ Monitor for vulnerabilities
- ✅ Have incident response plan
- ✅ Regular backups

### Never Do
- ❌ Hardcode secrets in code
- ❌ Commit API keys
- ❌ Use weak passwords
- ❌ Disable authentication for convenience
- ❌ Ignore security warnings
- ❌ Use deprecated libraries
- ❌ Store passwords in plain text
- ❌ Disable SSL verification
