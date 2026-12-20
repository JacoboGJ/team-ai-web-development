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
echo Requires the Telegram plugin to be configured. Never run two sessions with the same bot.
echo When it has started, send any message (for example "hi") to your bot: the PM replies there.
rem The prompt goes before --channels: --channels takes several values and would treat a trailing prompt as a channel entry.
call claude "Read AGENTS.md and docs/CONTINUITY.md. If docs/STATUS.md shows the project has not started, wait for the owner's first Telegram message and then run the first-session protocol in START_HERE.md there. Otherwise recover the state from STATUS, DECISIONS, BACKLOG, the checkpoints and Git, tell the owner on Telegram where we are once the owner's paired chat is known, and continue the next authorised step. Keep partial changes and pending decisions; do not repeat completed work." --agent project-manager --channels plugin:telegram@claude-plugins-official
if errorlevel 1 pause
