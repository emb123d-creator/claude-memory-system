# UPDATE THIS PATH to your memory directory
$memDir = "C:\Users\YOU\.claude\projects\YOUR-PROJECT\memory"

if (-not (Test-Path $memDir)) { exit 0 }

$today = Get-Date
$warnDays = 90

function Get-DateWritten($file) {
    $lines = Get-Content $file -TotalCount 10
    foreach ($line in $lines) {
        if ($line -match 'date_written:\s*"?(\d{4}-\d{2}-\d{2})"?') {
            return [datetime]::ParseExact($Matches[1], "yyyy-MM-dd", $null)
        }
    }
    return $null
}

function Get-MemType($file) {
    $lines = Get-Content $file -TotalCount 10
    foreach ($line in $lines) {
        if ($line -match '^\s+type:\s*(\w+)') { return $Matches[1] }
    }
    return "unknown"
}

$files = Get-ChildItem $memDir -Filter "*.md" | Where-Object { $_.Name -ne "MEMORY.md" -and $_.Name -ne "session_log.md" }

"=== CLAUDE MEMORY SYSTEM — $(Get-Date -Format 'yyyy-MM-dd HH:mm') ==="
""

"--- PRIORITY: User Profile and Feedback ---"
foreach ($f in $files) {
    $type = Get-MemType $f.FullName
    if (@("user","feedback") -contains $type) {
        $dw = Get-DateWritten $f.FullName
        $age = if ($dw) { $days = ($today - $dw).Days; if ($days -gt $warnDays) { " [WARNING: $days days old]" } else { " [$($dw.ToString('yyyy-MM-dd'))]" } } else { "" }
        "=== $($f.Name)$age ==="
        Get-Content $f.FullName
        ""
    }
}

"--- Projects and References ---"
foreach ($f in $files) {
    $type = Get-MemType $f.FullName
    if (@("project","reference") -contains $type) {
        $dw = Get-DateWritten $f.FullName
        $age = if ($dw) { $days = ($today - $dw).Days; if ($days -gt $warnDays) { " [WARNING: $days days old]" } else { " [$($dw.ToString('yyyy-MM-dd'))]" } } else { "" }
        "=== $($f.Name)$age ==="
        Get-Content $f.FullName
        ""
    }
}
