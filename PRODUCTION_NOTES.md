# Production Deployment Notes

This document provides additional considerations for deploying Google Drive Cloner in production environments.

## Google Drive API Quota Considerations

### Understanding Quotas

Google Drive API has the following default quotas (subject to change):

- **Queries per day**: 1,000,000,000
- **Queries per 100 seconds per user**: 1,000
- **Queries per 100 seconds**: 10,000

### Impact on Large Transfers

When cloning a 1 TB folder:

1. **Folder Listing**: ~1-10 API calls per 1000 files
2. **Server-Side Copy**: 1 API call per file (fastest)
3. **Download/Upload**: 2 API calls + N chunks per file

**Example**: Copying 10,000 files of 100 MB each (1 TB total)
- Server-side copy: ~10,010 API calls
- Download/Upload: ~20,020 API calls + chunk overhead

### Quota Optimization Strategies

1. **Use Server-Side Copy**: Default behavior, 2x faster, fewer API calls
2. **Batch Operations**: Group similar operations when possible
3. **Exponential Backoff**: Already implemented with `tenacity` library
4. **Caching**: Cache folder structure for repeated operations
5. **Request Quota Increase**: Available through Google Cloud Console

### Monitoring Quotas

```python
# Add to app/drive_client.py for quota monitoring
import time
from collections import defaultdict

class QuotaMonitor:
    def __init__(self):
        self.requests = defaultdict(list)
    
    def track_request(self):
        now = time.time()
        # Clean old requests (older than 100 seconds)
        cutoff = now - 100
        self.requests = {k: [t for t in v if t > cutoff] 
                        for k, v in self.requests.items()}
        self.requests['all'].append(now)
    
    def get_usage(self):
        return len(self.requests['all'])
```

## Handling 1 TB Files

### Current Implementation

✅ **Resumable Downloads**
- Chunk size: 256 MB (configurable)
- Automatic retry on failure
- Progress tracking per chunk

✅ **Resumable Uploads**
- Uses `MediaFileUpload` with `resumable=True`
- Session URI preservation
- Automatic chunk management

✅ **Server-Side Copy**
- No download/upload required
- Fastest method for any size
- May timeout for very large files (>100 GB)

### Recommendations for Very Large Files

1. **Increase Chunk Size**: For gigabit connections
   ```env
   CHUNK_SIZE_MB=512  # or 1024
   ```

2. **Dedicated Worker Pool**: For large transfers
   ```python
   # Separate queue for large files
   if file_size > 10 * 1024 * 1024 * 1024:  # 10 GB
       # Use dedicated worker
   ```

3. **Persistent Sessions**: Save upload session URIs
   ```python
   # Store session URI for resume
   session_uri = upload_request.resumable_uri
   # Later: resume from session_uri
   ```

4. **Progress Persistence**: Save to database
   ```python
   # Save progress to SQLite/PostgreSQL
   # Resume on application restart
   ```

### Known Limitations

- **Drive API Timeout**: Files > 100 GB may timeout on server-side copy
- **Network Stability**: Large downloads require stable connection
- **Disk Space**: Temporary storage needed for download/upload method
- **Memory Usage**: Keep chunk size reasonable (256-1024 MB)

## Production Improvements

### 1. Database Integration

Replace in-memory storage with PostgreSQL:

```python
# app/models.py
from sqlalchemy import Column, String, Integer, DateTime, JSON
from sqlalchemy.ext.declarative import declarative_base

Base = declarative_base()

class CloneSession(Base):
    __tablename__ = 'clone_sessions'
    
    id = Column(String, primary_key=True)
    user_id = Column(String, nullable=False)
    status = Column(String, nullable=False)
    progress = Column(JSON)
    created_at = Column(DateTime)
    completed_at = Column(DateTime)
```

### 2. Redis for Session Management

```python
# app/session.py
import redis
import json

redis_client = redis.Redis(host='localhost', port=6379, db=0)

def save_session(session_id, data):
    redis_client.setex(
        f"session:{session_id}",
        86400 * 7,  # 7 days
        json.dumps(data)
    )
```

### 3. Celery for Background Tasks

```python
# app/tasks.py
from celery import Celery

celery_app = Celery('drive_cloner', broker='redis://localhost:6379/0')

@celery_app.task
def clone_drive_item(source_id, destination_id, user_id):
    # Long-running clone operation
    pass
```

### 4. nginx Configuration

```nginx
# /etc/nginx/sites-available/drive-cloner
server {
    listen 80;
    server_name drive-cloner.example.com;
    
    # Redirect to HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name drive-cloner.example.com;
    
    ssl_certificate /etc/letsencrypt/live/example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;
    
    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    
    # Increase timeouts for large uploads
    client_max_body_size 2G;
    proxy_read_timeout 300;
    proxy_connect_timeout 300;
    proxy_send_timeout 300;
    
    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    location /static {
        alias /var/www/drive-cloner/static;
        expires 30d;
    }
}
```

### 5. systemd Service

```ini
# /etc/systemd/system/drive-cloner.service
[Unit]
Description=Google Drive Cloner
After=network.target

[Service]
Type=notify
User=www-data
Group=www-data
WorkingDirectory=/opt/drive-cloner
Environment="PATH=/opt/drive-cloner/venv/bin"
ExecStart=/opt/drive-cloner/venv/bin/gunicorn app.main:app -w 4 -k uvicorn.workers.UuvicornWorker --bind 0.0.0.0:8000
Restart=always

[Install]
WantedBy=multi-user.target
```

### 6. Monitoring with Prometheus

```python
# app/metrics.py
from prometheus_client import Counter, Histogram, Gauge

clone_requests = Counter('clone_requests_total', 'Total clone requests')
clone_duration = Histogram('clone_duration_seconds', 'Clone duration')
active_clones = Gauge('active_clones', 'Number of active clone operations')
bytes_transferred = Counter('bytes_transferred_total', 'Total bytes transferred')
```

### 7. Rate Limiting

```python
# app/middleware.py
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded

limiter = Limiter(key_func=get_remote_address)

@app.post("/api/clone")
@limiter.limit("10/hour")  # 10 clones per hour per IP
async def clone_drive_item(...):
    pass
```

## Security Hardening

### 1. Environment-Based Secrets

```python
# Use AWS Secrets Manager or HashiCorp Vault
import boto3

def get_secret(secret_name):
    client = boto3.client('secretsmanager')
    response = client.get_secret_value(SecretId=secret_name)
    return json.loads(response['SecretString'])
```

### 2. HTTPS Only

```python
# app/main.py
from fastapi.middleware.httpsredirect import HTTPSRedirectMiddleware

if os.getenv('ENV') == 'production':
    app.add_middleware(HTTPSRedirectMiddleware)
```

### 3. CORS Restrictions

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://yourdomain.com"],
    allow_credentials=True,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)
```

## Cost Optimization

### Cloud Storage Costs

If using temporary storage for downloads:

- **AWS S3**: ~$0.023/GB/month
- **Google Cloud Storage**: ~$0.020/GB/month
- **Local SSD**: One-time cost

### Compute Costs

- **AWS EC2 t3.medium**: ~$0.0416/hour
- **Google Cloud e2-medium**: ~$0.0335/hour
- **DigitalOcean Droplet**: $12-24/month

### Optimization Strategies

1. **Use Server-Side Copy**: No storage costs
2. **Auto-cleanup**: Remove temp files immediately
3. **Spot Instances**: 60-90% cost savings (AWS/GCP)
4. **Reserved Instances**: Long-term savings

## Scaling Considerations

### Horizontal Scaling

```yaml
# docker-compose-scaled.yml
version: '3.8'

services:
  drive-cloner:
    build: .
    deploy:
      replicas: 3
    environment:
      - REDIS_URL=redis://redis:6379
    depends_on:
      - redis
      - postgres
  
  redis:
    image: redis:alpine
  
  postgres:
    image: postgres:14
  
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
```

### Load Balancing

Use nginx, HAProxy, or cloud load balancer to distribute traffic across instances.

## Conclusion

This application is production-ready for moderate workloads. For enterprise deployments:

1. Implement database persistence
2. Add Redis for caching/sessions
3. Use Celery for background jobs
4. Deploy behind nginx with SSL
5. Implement monitoring and alerting
6. Set up automated backups
7. Configure rate limiting
8. Use managed secrets storage

For questions or improvements, open an issue on GitHub.

