@echo off
title MAS Reliability Observatory - Online Tunnel
echo Starting MAS Reliability Observatory for public online access...
powershell -ExecutionPolicy Bypass -File "%~dp0scripts\start_public_online.ps1"
pause
