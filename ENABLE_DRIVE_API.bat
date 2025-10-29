@echo off
echo ========================================
echo  FIX: RetryError - Enable Drive API
echo ========================================
echo.
echo The error you're seeing means Google Drive API is not enabled.
echo.
echo This will open the Google Cloud Console page to enable it.
echo.
echo ========================================
echo  STEPS:
echo ========================================
echo.
echo 1. Click the blue "ENABLE" button
echo 2. Wait 10-30 seconds
echo 3. Come back and test again
echo.
echo ========================================
echo.
echo Opening Google Drive API page in 3 seconds...
echo.
timeout /t 3 >nul
start https://console.cloud.google.com/apis/library/drive.googleapis.com
echo.
echo ✓ Page opened in browser
echo.
echo After enabling, go to: http://localhost:8080
echo.
pause

