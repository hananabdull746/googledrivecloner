#!/usr/bin/env python
"""
Convenience script to run the Google Drive Cloner application.

Usage:
    python run.py
"""

import os
import sys
from pathlib import Path

# Add the project root to the Python path
project_root = Path(__file__).parent
sys.path.insert(0, str(project_root))

# Import and run the app
if __name__ == "__main__":
    from app.main import app
    import uvicorn
    
    host = os.getenv("APP_HOST", "0.0.0.0")
    port = int(os.getenv("APP_PORT", "8080"))
    reload = os.getenv("ENV", "development") == "development"
    
    print(f"Starting Google Drive Cloner on http://{host}:{port}")
    print(f"API Docs: http://localhost:{port}/docs")
    print(f"Sign in: http://localhost:{port}/auth/login")
    print("\nPress CTRL+C to stop\n")
    
    uvicorn.run(
        "app.main:app",
        host=host,
        port=port,
        reload=reload,
        log_level=os.getenv("LOG_LEVEL", "info").lower()
    )