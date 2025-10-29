@echo off
echo ========================================
echo  FIXING OAUTH SCOPE ERROR
echo ========================================
echo.
echo This will clear your cached tokens and prepare for fresh sign-in.
echo.
pause
echo.
echo Clearing tokens...
rd /s /q tokens 2>nul
mkdir tokens 2>nul
echo ✓ Tokens cleared!
echo.
echo ========================================
echo  NEXT STEPS:
echo ========================================
echo.
echo 1. Go to: https://myaccount.google.com/permissions
echo 2. Find "Drive Cloner" and click "Remove Access"
echo 3. Wait 1 minute
echo 4. Open: http://localhost:8080
echo 5. Click "Sign in with Google" again
echo.
echo ========================================
echo.
echo Opening Google permissions page in 5 seconds...
timeout /t 5 >nul
start https://myaccount.google.com/permissions
echo.
echo Done! Follow the steps above.
echo.
pause

