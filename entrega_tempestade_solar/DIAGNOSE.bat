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
title TEMPESTADE SOLAR - PARTE 1 - diagnose
echo Checking your setup, please wait (1-2 minutes)...
(
echo === node
node -v
echo === npm
call npm -v
echo === windows
ver
echo === gpu
wmic path win32_VideoController get name
echo === remotion versions
node "node_modules\@remotion\cli\remotion-cli.js" versions
echo === one test frame
node "node_modules\@remotion\cli\remotion-cli.js" still MainSFX out\test-frame.png --frame=400 --gl=angle --log=verbose
echo exit code %errorlevel%
echo === 2 second test clip
node "node_modules\@remotion\cli\remotion-cli.js" render MainSFX out\test-clip.mp4 --frames=400-460 --gl=angle --concurrency=2 --log=verbose
echo exit code %errorlevel%
) > diagnose-log.txt 2>&1
echo Finished. Send this file to Claude: %CD%\diagnose-log.txt
start "" "%CD%"
pause
