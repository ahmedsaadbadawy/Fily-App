$lib = 'C:\flutter\packages\flutter\lib'
Write-Output '=== CurvedAnimation exists? ==='
Get-ChildItem "$lib\src\animation" -Filter *.dart -Recurse | Select-String -Pattern 'class CurvedAnimation' | ForEach-Object { "$($_.Path.Replace('C:\flutter\packages\flutter\lib\','')):$($_.LineNumber)" }
Write-Output '=== material exports scheduler (Ticker)? ==='
Select-String -Path "$lib\material.dart" -Pattern 'scheduler' | ForEach-Object { "material: $($_.Line.Trim())" }
Write-Output '=== widgets exports scheduler? ==='
Select-String -Path "$lib\widgets.dart" -Pattern 'scheduler' | ForEach-Object { "widgets: $($_.Line.Trim())" }
Write-Output '=== Interval exported chain (animation.dart exports curves.dart) ==='
Select-String -Path "$lib\animation.dart" -Pattern 'curves' | ForEach-Object { "anim: $($_.Line.Trim())" }
Write-Output '=== is TextDirection re-exported by material? (grep material.dart) ==='
Select-String -Path "$lib\material.dart" -Pattern 'TextDirection' | Select-Object -First 5 | ForEach-Object { "material: $($_.Line.Trim())" }
Write-Output '=== flutter/material.dart -> does it export painting with TextDirection? ==='
Select-String -Path "$lib\painting.dart" -Pattern "dart:ui' show|TextDirection" | Select-Object -First 8 | ForEach-Object { "painting: $($_.Line.Trim())" }
