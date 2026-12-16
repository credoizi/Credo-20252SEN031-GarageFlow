@REM GarageFlow - Vehicle Repair Management System
@REM Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0GarageFlow_Dashboard.ps1"
if errorlevel 1 pause
