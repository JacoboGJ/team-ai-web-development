@echo off
setlocal
cd /d "%~dp0"
where claude >nul 2>nul
if errorlevel 1 (
  echo Claude Code is not on PATH. See START_HERE.md.
  pause
  exit /b 1
)
where bun >nul 2>nul
if errorlevel 1 (
  echo Bun is not on PATH. The official Telegram plugin needs it. See docs\TELEGRAM.md.
  pause
  exit /b 1
)
echo Continues the last conversation in this folder. See docs\CONTINUITY.md.
echo Close the previous session first. Only one session per bot.
echo When it has started, send any message to your bot: the PM replies there.
call claude --continue --agent project-manager --channels plugin:telegram@claude-plugins-official
if errorlevel 1 (
  echo It could not continue. If there is no saved conversation, use START-TELEGRAM.cmd instead.
  pause
  exit /b 1
)
