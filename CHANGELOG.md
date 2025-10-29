# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-10-29

### Added

#### Core Features
- 🔐 OAuth2 authentication with Google
- 📁 Clone individual files and entire folders
- ⚡ Server-side copy for faster transfers
- 📊 Real-time progress tracking
- 🔄 Resumable uploads and downloads
- 🎯 Support for files up to 1 TB
- 🔒 Encrypted token storage
- 🚀 Concurrent file transfers (configurable)
- ♻️ Automatic retry with exponential backoff

#### Technical
- FastAPI backend with async support
- Minimal HTML/JS frontend
- Google Drive API v3 integration
- Chunked transfers (256 MB default)
- Progress tracking with session management
- Comprehensive error handling
- Structured logging with file rotation

#### Development
- Complete test suite with pytest
- Docker and docker-compose support
- Type hints throughout codebase
- Environment-based configuration
- Development setup scripts

#### Documentation
- Comprehensive README with setup instructions
- Quick start guide
- Production deployment notes
- API documentation (Swagger/ReDoc)
- Contributing guidelines
- Example environment file

### Features in Detail

#### Authentication
- Google OAuth2 flow
- Service account support (alternative)
- Secure token persistence
- Auto token refresh
- Session management

#### Cloning
- Parse multiple Drive URL formats
- Recursive folder cloning
- Preserve folder structure
- Export Google Workspace files
- File metadata preservation
- Progress callbacks

#### API Endpoints
- `GET /` - Home page
- `GET /auth/login` - Start OAuth
- `GET /auth/callback` - OAuth callback
- `GET /auth/logout` - Logout
- `GET /auth/status` - Auth status
- `POST /api/clone` - Start clone
- `GET /api/progress/{id}` - Get progress
- `DELETE /api/session/{id}` - Cleanup session
- `GET /health` - Health check

#### Configuration
- Environment variable based
- Configurable chunk size
- Adjustable concurrency
- Custom temp directory
- Log level control
- Host/port configuration

### Testing
- URL parsing tests
- Utility function tests
- Progress tracker tests
- Token storage tests
- Cloner logic tests (mocked)
- API endpoint tests
- ~80% code coverage

### Known Limitations
- Google Workspace files exported to Office formats
- File permissions not copied
- Original timestamps may not preserve
- In-memory session storage (use Redis for production)

### Security
- Encrypted token storage
- Environment variables for secrets
- HTTP-only cookies
- Input validation
- No sensitive data in logs
- CORS middleware

## [Unreleased]

### Planned Features
- [ ] WebSocket-based live progress
- [ ] Multiple destination accounts
- [ ] MD5 checksum verification
- [ ] Resume incomplete sessions
- [ ] Clone to specific folder UI
- [ ] Redis session storage
- [ ] PostgreSQL metadata storage
- [ ] Celery background tasks
- [ ] Rate limiting per user
- [ ] Batch operations UI

### Future Improvements
- [ ] Shared Drive support
- [ ] Permission copying (where possible)
- [ ] Timestamp preservation
- [ ] File deduplication
- [ ] Bandwidth throttling
- [ ] Clone scheduling
- [ ] Email notifications
- [ ] Export to other cloud services

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

MIT License - see [LICENSE](LICENSE) file.

