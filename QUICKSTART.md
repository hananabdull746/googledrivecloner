# Quick Start Guide

Get Google Drive Cloner running in 5 minutes!

## Prerequisites

- Python 3.9 or higher
- Google account
- 5 minutes ⏱️

## Step 1: Get Google OAuth Credentials (3 minutes)

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project (or select existing)
3. Enable Google Drive API:
   - Menu → APIs & Services → Library
   - Search "Google Drive API" → Enable

4. Create OAuth Credentials:
   - Menu → APIs & Services → Credentials
   - Click "Create Credentials" → "OAuth client ID"
   - Choose "Web application"
   - Name: "Drive Cloner"
   - Authorized redirect URIs: `http://localhost:8000/auth/callback`
   - Click "Create"
   - **Copy the Client ID and Client Secret**

5. Configure consent screen (if not done):
   - OAuth consent screen → External
   - App name: "Drive Cloner"
   - User support email: your-email
   - Add scope: `https://www.googleapis.com/auth/drive`
   - Add test users: your-email
   - Save

## Step 2: Install & Configure (1 minute)

```bash
# Clone or download this repository
cd googledriveuploader

# Run setup script (Linux/Mac)
chmod +x setup.sh
./setup.sh

# OR manual setup (Windows)
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
mkdir logs temp tokens
copy .env.example .env
```

Edit `.env`:
```env
GOOGLE_CLIENT_ID=your-client-id-here.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=your-client-secret-here
SECRET_KEY=run-this-command-to-generate-a-key
```

Generate SECRET_KEY:
```bash
python -c "import secrets; print(secrets.token_urlsafe(32))"
```

## Step 3: Run! (1 minute)

```bash
# Activate virtual environment (if not already)
# Linux/Mac:
source venv/bin/activate
# Windows:
venv\Scripts\activate

# Run the application
python run.py
```

Open browser: **http://localhost:8000**

## Step 4: Clone Your First File

1. Click "Sign in with Google"
2. Grant permissions
3. Find a file in your Google Drive and copy its URL
4. Paste the URL and click "Clone to My Drive"
5. Watch the progress!

## Common URLs

✅ File: `https://drive.google.com/file/d/FILE_ID/view`
✅ Folder: `https://drive.google.com/drive/folders/FOLDER_ID`
✅ Direct ID: Just paste the `FILE_ID`

## Troubleshooting

**"Invalid client" error**
→ Check Client ID and Secret in `.env` match Google Console

**"Redirect URI mismatch"**
→ Ensure redirect URI in Google Console is exactly: `http://localhost:8000/auth/callback`

**Port already in use**
→ Change `APP_PORT=8001` in `.env`

**Import errors**
→ Ensure virtual environment is activated

## Docker Quick Start

Prefer Docker?

```bash
# Edit .env with your credentials
cp .env.example .env
# Edit .env

# Run with Docker Compose
docker-compose up -d

# View logs
docker-compose logs -f
```

## Next Steps

- Read [README.md](README.md) for detailed documentation
- Check [PRODUCTION_NOTES.md](PRODUCTION_NOTES.md) for deployment
- Run tests: `pytest`
- Explore API docs: http://localhost:8000/docs

## Need Help?

- Check logs: `tail -f logs/app.log`
- Enable debug: `LOG_LEVEL=DEBUG` in `.env`
- Open an issue on GitHub

Happy cloning! 🚀

