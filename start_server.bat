@echo off
echo ========================================
echo  Google Drive Cloner Server
echo ========================================
echo.
echo Starting server on http://localhost:8080
echo.
echo Press Ctrl+C to stop the server
echo ========================================
echo.

cd /d "%~dp0"
python run.py

pause

