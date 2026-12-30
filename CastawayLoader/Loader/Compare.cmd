@echo off
"%~dp0Loader.exe" compare "%~1"
if not errorlevel 1 pause
