@echo off
title Medical Chatbot Server
echo ==========================================
echo 🏥 STARTING MEDICAL CHATBOT SERVER
echo ==========================================
echo.
cd /d "c:\Users\KARSH\Desktop\SIH\CHATBOT"
echo Starting Python server...
echo.
python ultra_simple_chatbot.py
echo.
echo Server stopped. Press any key to restart...
pause >nul
goto :start