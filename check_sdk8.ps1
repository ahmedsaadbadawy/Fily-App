$lib = 'C:\flutter\packages\flutter\lib'
Write-Output '=== CurvedInterval: search ALL of src (robust) ==='
$hits = Get-ChildItem "$lib\src" -Include *.dart -Recurse | Select-String -Pattern 'class CurvedInterval'
if ($hits) { $hits | ForEach-Object { "$($_.Path):$($_.LineNumber): $($_.Line.Trim())" } } else { Write-Output 'NOT FOUND (definitely gone from SDK)' }
Write-Output '=== What material.dart exports (top-level export lines) ==='
Select-String -Path "$lib\material.dart" -Pattern "^export" | ForEach-Object { $_.Line.Trim() }
Write-Output '=== Does a fresh analyzer need flutter/scheduler for Ticker? Check widgets.dart too ==='
Select-String -Path "$lib\widgets.md" -Pattern 'x' -ErrorAction SilentlyContinue
Select-String -Path "$lib\widgets.dart" -Pattern "^export" | Where-Object { $_.Line -match 'scheduler|foundation' } | ForEach-Object { "widgets: $($_.Line.Trim())" }
