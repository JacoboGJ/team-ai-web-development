# Optional Claude Code status line (see docs/CONTINUITY.md).
# Reads the session JSON from stdin, prints a short line, and writes the
# context figures to the git-ignored .runtime/context.json so the PM can
# read them at checkpoints. Reads nothing else; never fails the line.
$ErrorActionPreference = 'SilentlyContinue'
$raw = [Console]::In.ReadToEnd()
$data = $null
try { $data = $raw | ConvertFrom-Json } catch {}

$used = $null; $remaining = $null; $size = $null; $model = ''; $session = ''
if ($null -ne $data) {
  if ($null -ne $data.context_window) {
    $used = $data.context_window.used_percentage
    $remaining = $data.context_window.remaining_percentage
    $size = $data.context_window.context_window_size
  }
  if ($null -ne $data.model) { $model = [string]$data.model.display_name }
  $session = [string]$data.session_id
}

$now = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ')
$usedText = if ($null -ne $used) { '{0}%' -f [math]::Round([double]$used, 1) } else { 'n/a' }

try {
  $root = Split-Path -Parent $PSScriptRoot
  $dir = Join-Path $root '.runtime'
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
  $out = [ordered]@{
    source = 'claude-code statusLine context_window'
    observedAtUtc = $now
    usedPercentage = $used
    remainingPercentage = $remaining
    contextWindowSize = $size
    model = $model
    sessionId = $session
  }
  $json = $out | ConvertTo-Json -Compress
  [IO.File]::WriteAllText((Join-Path $dir 'context.json'), $json, (New-Object System.Text.UTF8Encoding($false)))
} catch {}

Write-Output ("ctx {0} | {1}" -f $usedText, $model)
