@echo off
setlocal
cd /d "%~dp0"
where claude >nul 2>nul
if errorlevel 1 (
  echo Claude Code is not on PATH. See START_HERE.md.
  pause
  exit /b 1
)
call claude "Read AGENTS.md and docs/CONTINUITY.md. If docs/STATUS.md shows the project has not started, run the first-session protocol in START_HERE.md. Otherwise recover the state from STATUS, DECISIONS, BACKLOG, the checkpoints and Git, tell me briefly where we are and continue the next authorised step. Keep partial changes and pending decisions; do not repeat completed work." --agent project-manager
if errorlevel 1 pause
