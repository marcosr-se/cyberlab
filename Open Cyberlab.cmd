@echo off
rem Double click: starts the lab and shows it in the browser. Docker Desktop must be open.
cd /d "%~dp0"
where node >nul 2>nul || (echo Install Node.js first: https://nodejs.org & pause & exit /b 1)
where docker >nul 2>nul || (echo Install Docker Desktop first: https://www.docker.com & pause & exit /b 1)
docker info >nul 2>nul || (echo Open Docker Desktop, wait until it is ready and try again. & pause & exit /b 1)
if not exist node_modules call npm ci --ignore-scripts || (pause & exit /b 1)
start "" cmd /c "timeout /t 3 >nul & start http://localhost:5180"
echo Cyberlab is running. Keep this window open, and press Control+C to stop it.
node server.js
pause
