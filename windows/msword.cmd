@echo off
rem Lanzador Windows para msword (delega en el .ps1 de esta carpeta)
setlocal
powershell -ExecutionPolicy Bypass -File "%~dp0msword.ps1" %*
exit /b %ERRORLEVEL%
