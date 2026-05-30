# UPDATE THIS PATH to your memory directory
$memDir = "C:\Users\YOU\.claude\projects\YOUR-PROJECT\memory"

# Run manually: powershell -File contradiction-check.ps1
# Groups memory files by topic so you can spot conflicting facts

$files = Get-ChildItem $memDir -Filter "*.md" | Where-Object { $_.Name -ne "MEMORY.md" -and $_.Name -ne "session_log.md" }

# Customize these topic keywords for your own projects
$topics = @{
    "Topic 1" = @("keyword1","keyword2")
    "Topic 2" = @("keyword3","keyword4")
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " MEMORY CONTRADICTION CHECK REPORT" -ForegroundColor Cyan
Write-Host " $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

foreach ($topic in $topics.Keys) {
    $keywords = $topics[$topic]
    $matched = @()
    foreach ($f in $files) {
        $content = (Get-Content $f.FullName -Raw).ToLower()
        foreach ($kw in $keywords) {
            if ($content -like "*$kw*") { $matched += $f; break }
        }
    }
    if ($matched.Count -gt 1) {
        Write-Host "TOPIC: $topic ($($matched.Count) files — review for conflicts)" -ForegroundColor Yellow
        foreach ($f in $matched) {
            $lines = Get-Content $f.FullName -TotalCount 8
            $desc = ($lines | Where-Object { $_ -match 'description:' }) -replace '.*description:\s*"?|"$', ''
            $date = ($lines | Where-Object { $_ -match 'date_written:' }) -replace '.*date_written:\s*"?|"$', ''
            Write-Host "  - $($f.Name) [$date]" -ForegroundColor White
            if ($desc) { Write-Host "    $($desc.Trim())" -ForegroundColor Gray }
        }
        Write-Host ""
    }
}

Write-Host "Done. Manually open flagged files and check for contradictions." -ForegroundColor Green
