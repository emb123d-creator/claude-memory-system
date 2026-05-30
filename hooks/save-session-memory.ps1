# UPDATE THIS PATH to your memory directory
$memDir = "C:\Users\YOU\.claude\projects\YOUR-PROJECT\memory"

$inputJson = $input | Out-String
$data = $inputJson | ConvertFrom-Json -ErrorAction SilentlyContinue

$logFile = Join-Path $memDir "session_log.md"
$now = Get-Date
$date = $now.ToString("yyyy-MM-dd HH:mm")
$sessionId = if ($data.session_id) { $data.session_id.Substring(0, 8) } else { "unknown" }

if (-not (Test-Path $logFile)) {
    Set-Content $logFile "# Session Log`n`nAuto-appended entries from Claude Memory System sessions.`n"
}

# Only write if 2+ hours since last entry to avoid log spam
$lastEntry = $null
$lines = Get-Content $logFile -ErrorAction SilentlyContinue
foreach ($line in $lines) {
    if ($line -match '^## (\d{4}-\d{2}-\d{2} \d{2}:\d{2})') {
        try { $lastEntry = [datetime]::ParseExact($Matches[1], "yyyy-MM-dd HH:mm", $null) } catch {}
    }
}

$shouldWrite = $true
if ($lastEntry) {
    if (($now - $lastEntry).TotalMinutes -lt 120) { $shouldWrite = $false }
}

if ($shouldWrite) {
    Add-Content $logFile "`n## $date (session: $sessionId)"
    Add-Content $logFile "Session active. Check memory files for new entries written this session."
}
