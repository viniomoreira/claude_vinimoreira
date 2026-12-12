@echo off
setlocal
cd /d "%~dp0"
if exist "package.json" goto found
if exist "proj\package.json" (cd /d "%~dp0proj" & goto found)
if exist "tempestade-solar-parte1-project.zip" (
  echo Unzipping the project...
  powershell -NoProfile -Command "Expand-Archive -Force -LiteralPath tempestade-solar-parte1-project.zip -DestinationPath ."
  if exist "proj\package.json" (cd /d "%~dp0proj" & goto found)
)
echo Could not find the project files. Put this .bat next to tempestade-solar-parte1-project.zip and run it again.
pause
exit /b 1
:found
where node >nul 2>nul
if errorlevel 1 (echo Node.js is not installed. Get the LTS version from https://nodejs.org then run this again. & pause & exit /b 1)
if not exist "node_modules\@remotion\cli\remotion-cli.js" (
  echo Installing packages, first time only...
  call npm install
)
if not exist "node_modules\@remotion\cli\remotion-cli.js" (echo npm install failed. Send a screenshot to Claude. & pause & exit /b 1)
if not exist "out" mkdir out
title TEMPESTADE SOLAR - PARTE 1 - full video with sound effects
echo Rendering full video with sound effects into %CD%\out ...
echo (a full render takes several minutes; progress shows below)
powershell -NoProfile -ExecutionPolicy Bypass -Command "& node 'node_modules\@remotion\cli\remotion-cli.js' render MainSFX 'out\tempestade-solar-parte1.mp4' --gl=angle --concurrency=4  2>&1 | Tee-Object -FilePath 'render-log.txt'; exit $LASTEXITCODE"
set RC=%errorlevel%
if not "%RC%"=="0" (echo. & echo The render failed. Send render-log.txt from %CD% to Claude. & pause & exit /b 1)
if not exist "out\tempestade-solar-parte1.mp4" (echo. & echo No video was written. Send render-log.txt from %CD% to Claude. & pause & exit /b 1)
echo.
echo Done: %CD%\out\tempestade-solar-parte1.mp4
start "" "%CD%\out"
pause
