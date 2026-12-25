@echo off
title Win11-Setup Universal (Fallback Starter)
REM Alternative double-click starter; launches START.ps1 (primary) as Administrator.
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0START.ps1"
