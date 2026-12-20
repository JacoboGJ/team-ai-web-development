@echo off
setlocal
cd /d "%~dp0"
where claude >nul 2>nul
if errorlevel 1 (
  echo Claude Code is not on PATH. See START_HERE.md.
  pause
  exit /b 1
)
echo Continues the last conversation in this folder. See docs\CONTINUITY.md.
call claude --continue --agent project-manager
if errorlevel 1 (
  echo It could not continue. If there is no saved conversation, use START.cmd instead.
  pause
  exit /b 1
)
