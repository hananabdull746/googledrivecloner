# 🗂️ Google Drive Cloner

A production-ready web application for cloning files and folders from Google Drive. Built with FastAPI, featuring resumable transfers, OAuth2 authentication, and support for files up to 1 TB.

## ✨ Features

- **🔐 Secure OAuth2 Authentication** - Sign in with your Google account
- **📁 Clone Files & Folders** - Copy individual files or entire folder structures
- **⚡ Resumable Transfers** - Support for large files up to 1 TB with chunked transfers
- **🚀 Server-Side Copy** - Faster copying using Google Drive API server-side operations
- **📊 Real-Time Progress** - Live progress tracking with detailed status updates
- **🔄 Concurrent Transfers** - Configurable parallel file processing
- **🛡️ Secure Token Storage** - Encrypted local token storage
- **🐳 Docker Support** - Easy deployment with Docker and docker-compose
- **✅ Comprehensive Tests** - Full test suite with pytest

## 📋 Requirements

- Python 3.9+
- Google Cloud Project with Drive API enabled
- OAuth2 credentials (Client ID & Secret)

## 🚀 Quick Start

### 1. Set Up Google Cloud Project

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing one
3. Enable the Google Drive API:
   - Navigate to **APIs & Services** → **Library**
   - Search for "Google Drive API"
   - Click **Enable**

4. Create OAuth2 Credentials:
   - Go to **APIs & Services** → **Credentials**
   - Click **Create Credentials** → **OAuth client ID**
   - Choose **Web application**
   - Add authorized redirect URI: `http://localhost:8000/auth/callback`
   - Copy your **Client ID** and **Client Secret**

5. Configure OAuth Consent Screen:
   - Go to **APIs & Services** → **OAuth consent screen**
   - Choose **External** (for testing) or **Internal** (for organization)
   - Fill in application name and contact information
   - Add scopes: `https://www.googleapis.com/auth/drive`
   - Add test users (if using External)

### 2. Clone Repository

```bash
git clone <repository-url>
cd googledriveuploader
```

### 3. Set Up Virtual Environment

```bash
# Create virtual environment
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate
# On macOS/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

### 4. Configure Environment Variables

Create a `.env` file from the example:

```bash
cp .env.example .env
```

Edit `.env` and add your credentials:

```env
# Google OAuth2 Credentials
GOOGLE_CLIENT_ID=your-client-id.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=your-client-secret

# OAuth redirect URI (must match Google Console)
OAUTH_REDIRECT_URI=http://localhost:8000/auth/callback

# Security - Generate a strong random key
SECRET_KEY=your-secret-key-here

# Application settings
APP_HOST=0.0.0.0
APP_PORT=8000
LOG_LEVEL=INFO

# Clone settings
MAX_CONCURRENT_TRANSFERS=5
CHUNK_SIZE_MB=256
```

**Generate a secure SECRET_KEY:**

```bash
python -c "import secrets; print(secrets.token_urlsafe(32))"
```

### 5. Run the Application

```bash
# Development mode with auto-reload
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Or use Python directly
python -m app.main
```

The application will be available at **http://localhost:8000**

### 6. Use the Application

1. Open http://localhost:8000 in your browser
2. Click **"Sign in with Google"**
3. Authorize the application
4. Paste a Google Drive URL (file or folder)
5. Click **"Clone to My Drive"**
6. Monitor progress in real-time
7. Access cloned files in your Google Drive

## 🐳 Docker Deployment

### Build and Run with Docker

```bash
# Build the Docker image
docker build -t drive-cloner .

# Run the container
docker run -p 8000:8000 \
  -e GOOGLE_CLIENT_ID=your-client-id \
  -e GOOGLE_CLIENT_SECRET=your-secret \
  -e SECRET_KEY=your-secret-key \
  -v $(pwd)/logs:/app/logs \
  -v $(pwd)/temp:/app/temp \
  -v $(pwd)/tokens:/app/tokens \
  drive-cloner
```

### Using Docker Compose (Recommended)

```bash
# Start the application
docker-compose up -d

# View logs
docker-compose logs -f

# Stop the application
docker-compose down
```

## 🧪 Running Tests

```bash
# Install test dependencies (already in requirements.txt)
pip install pytest pytest-asyncio pytest-cov httpx

# Run all tests
pytest

# Run with coverage report
pytest --cov=app --cov-report=html

# Run specific test file
pytest tests/test_url_parse.py

# Run with verbose output
pytest -v
```

## 📚 API Documentation

Once the application is running, visit:

- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

### Main Endpoints

#### Authentication

- `GET /auth/login` - Start OAuth2 login flow
- `GET /auth/callback` - OAuth2 callback handler
- `GET /auth/logout` - Logout user
- `GET /auth/status` - Check authentication status

#### Cloning

- `POST /api/clone` - Start clone operation
  ```json
  {
    "source_url": "https://drive.google.com/file/d/...",
    "destination_folder_id": "optional-folder-id",
    "use_server_copy": true
  }
  ```

- `GET /api/progress/{session_id}` - Get clone progress
- `DELETE /api/session/{session_id}` - Clean up session

#### Health

- `GET /health` - Health check endpoint

### Example cURL Commands

```bash
# Check health
curl http://localhost:8000/health

# Get auth status
curl http://localhost:8000/auth/status

# Start clone (requires authentication cookie)
curl -X POST http://localhost:8000/api/clone \
  -H "Content-Type: application/json" \
  -d '{
    "source_url": "https://drive.google.com/file/d/YOUR_FILE_ID/view",
    "use_server_copy": true
  }'

# Check progress
curl http://localhost:8000/api/progress/SESSION_ID
```

## 🔧 Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `GOOGLE_CLIENT_ID` | Google OAuth2 Client ID | Required |
| `GOOGLE_CLIENT_SECRET` | Google OAuth2 Client Secret | Required |
| `OAUTH_REDIRECT_URI` | OAuth2 callback URL | `http://localhost:8000/auth/callback` |
| `SECRET_KEY` | Encryption key for token storage | Required |
| `APP_HOST` | Server host | `0.0.0.0` |
| `APP_PORT` | Server port | `8000` |
| `LOG_LEVEL` | Logging level (DEBUG, INFO, WARNING, ERROR) | `INFO` |
| `MAX_CONCURRENT_TRANSFERS` | Maximum parallel file transfers | `5` |
| `CHUNK_SIZE_MB` | Chunk size for uploads/downloads (MB) | `256` |
| `TEMP_DIR` | Temporary directory for downloads | `./temp` |
| `LOGS_DIR` | Directory for log files | `./logs` |

### Service Account (Alternative Auth)

For server-to-server authentication without user interaction:

1. Create a service account in Google Cloud Console
2. Download the JSON key file
3. Set environment variable:
   ```env
   SERVICE_ACCOUNT_FILE=/path/to/service-account.json
   ```

## 📊 Google Drive API Quotas

### Default Quotas (as of 2024)

- **Queries per day**: 1,000,000,000
- **Queries per 100 seconds per user**: 1,000
- **Queries per 100 seconds**: 10,000

### Recommendations for Production

1. **Implement Rate Limiting**: The app includes retry logic with exponential backoff
2. **Monitor Quota Usage**: Check Google Cloud Console for quota metrics
3. **Request Quota Increase**: For high-volume usage, request quota increases
4. **Use Service Accounts**: For backend operations without user interaction
5. **Batch Operations**: Group similar requests when possible
6. **Cache Metadata**: Reduce redundant API calls

### Handling Large Files (1 TB+)

- ✅ **Resumable Uploads**: Implemented using `MediaFileUpload` with resumable=True
- ✅ **Resumable Downloads**: Implemented using `MediaIoBaseDownload` with chunking
- ✅ **Chunk Size**: Configurable (default 256 MB) via `CHUNK_SIZE_MB`
- ✅ **Retry Logic**: Automatic retry with exponential backoff on failures
- ⚠️ **Server-Side Copy**: Fastest method, but may timeout for extremely large files
- 💡 **Fallback**: Automatically falls back to download/upload if server copy fails

## 🛡️ Security Considerations

### Current Implementation

- ✅ OAuth2 with PKCE flow
- ✅ Encrypted token storage using Fernet
- ✅ Environment variables for secrets
- ✅ HTTP-only cookies for sessions
- ✅ Input validation and sanitization
- ✅ No logging of sensitive data

### Production Recommendations

1. **Use HTTPS**: Deploy behind a reverse proxy (nginx, Caddy) with SSL/TLS
2. **Secure Token Storage**: Consider using OS keyring or vault services
3. **Session Management**: Use Redis or database for session storage
4. **Rate Limiting**: Implement per-user rate limits
5. **CORS Configuration**: Restrict allowed origins in production
6. **Security Headers**: Add security headers (CSP, HSTS, etc.)
7. **Regular Updates**: Keep dependencies updated
8. **Audit Logs**: Log all clone operations for audit trail

## 🔍 Troubleshooting

### Common Issues

**"Credentials not found" Error**
- Ensure you've signed in via OAuth
- Check that tokens are being saved in `./tokens/` directory
- Verify SECRET_KEY is set correctly

**"Invalid Google Drive URL" Error**
- Verify URL format is correct
- Ensure file/folder is accessible
- Check file/folder isn't trashed

**"Failed to clone" Error**
- Check Google Drive API is enabled
- Verify OAuth scopes include Drive access
- Check quota limits haven't been exceeded
- Review logs in `./logs/app.log`

**Server Won't Start**
- Verify port 8000 isn't already in use
- Check all required environment variables are set
- Ensure Python 3.9+ is installed
- Verify all dependencies are installed

### Enable Debug Logging

```env
LOG_LEVEL=DEBUG
```

### Check Logs

```bash
# View recent logs
tail -f logs/app.log

# Search for errors
grep ERROR logs/app.log
```

## 📝 Limitations & Known Issues

### Current Limitations

1. **Google Workspace Files**: Exported to Office formats (DOCX, XLSX, PPTX)
   - Google Docs → .docx
   - Google Sheets → .xlsx
   - Google Slides → .pptx

2. **Permissions**: File permissions are not copied (API limitation)

3. **Timestamps**: Original creation time may not be preserved

4. **Shared Drives**: Support for shared drives requires additional permissions

5. **Session Storage**: In-memory sessions (use Redis for production)

### Workarounds

- For exact Google Workspace file copies, use server-side copy
- For timestamp preservation, this is a Drive API limitation
- For production deployments, implement Redis-based session storage

## 🚀 Production Deployment Recommendations

### Infrastructure

1. **Web Server**: Use Gunicorn with multiple workers
   ```bash
   gunicorn app.main:app -w 4 -k uvicorn.workers.UvicornWorker
   ```

2. **Reverse Proxy**: nginx or Caddy for SSL termination

3. **Process Manager**: systemd, supervisor, or PM2

4. **Database**: PostgreSQL for session and metadata storage

5. **Cache**: Redis for session management and caching

6. **Storage**: S3 or cloud storage for temporary files

### Monitoring

- **Application Metrics**: Prometheus + Grafana
- **Logs**: ELK Stack or Cloud Logging
- **Error Tracking**: Sentry
- **Uptime**: UptimeRobot or similar

### Scaling

- **Horizontal Scaling**: Run multiple instances behind load balancer
- **Queue System**: Celery or RQ for background tasks
- **Rate Limiting**: Redis-based rate limiting
- **CDN**: For static files

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## 📄 License

This project is provided as-is for educational and personal use.

## 🙏 Acknowledgments

- FastAPI for the excellent web framework
- Google for the Drive API
- Contributors and testers

## 📞 Support

For issues and questions:
- Check the troubleshooting section
- Review logs in `./logs/app.log`
- Open an issue on GitHub

---

**Made with ❤️ for the Google Drive community**

