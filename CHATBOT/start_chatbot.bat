@echo off
title HealthGPT Medical Chatbot Server
cls

echo.
echo ================================================================
echo                  🏥 HEALTHGPT MEDICAL CHATBOT
echo ================================================================
echo.
echo � Starting your unified medical chatbot server...
echo 💡 This will start the Flask server for your Flutter app
echo.

REM Change to CHATBOT directory
cd /d "%~dp0"

REM Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Python not found! Please install Python first.
    echo 📥 Download from: https://python.org/downloads/
    pause
    exit /b 1
)

echo ✅ Python detected
echo.

REM Install dependencies if needed
echo 📦 Checking dependencies...
python -m pip install flask flask-cors --quiet
if %errorlevel% neq 0 (
    echo ❌ Failed to install dependencies
    pause
    exit /b 1
)

echo ✅ Dependencies ready
echo.

REM Start the unified chatbot server
echo 🚀 Launching HealthGPT Medical Chatbot...
echo.
echo ================================================================
echo   📱 Your Flutter app can now connect to:
echo   🌐 http://localhost:5000
echo   📲 Android Emulator: http://10.0.2.2:5000
echo ================================================================
echo.
echo 💡 Press Ctrl+C to stop the server
echo.

python healthgpt_chatbot_unified.py

echo.
echo 👋 HealthGPT Medical Chatbot stopped
pause