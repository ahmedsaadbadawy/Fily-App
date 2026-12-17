$lib = 'C:\flutter\packages\flutter\lib'
Write-Output '=== pushReplacement actual signature (method decl) ==='
Get-ChildItem "$lib\src\widgets" -Filter navigator.dart | Select-String -Pattern 'pushReplacement<T' | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Get-ChildItem "$lib\src\widgets" -Filter navigator.dart | Select-String -Pattern '^\s*(T\?|Future<T\?>|void|bool)\s+pushReplacement' | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== does MaterialPage still exist? ==='
Get-ChildItem "$lib" -Filter *.dart -Recurse | Select-String -Pattern '^class MaterialPage' | ForEach-Object { "$($_.Path.Replace('C:\flutter\packages\flutter\lib\','')):$($_.LineNumber)" }
Write-Output '=== MaterialPage import in material.dart ==='
Select-String -Path "$lib\material.dart" -Pattern 'pages|page' | Select-Object -First 5 | ForEach-Object { "$($_.Line.Trim())" }
Write-Output '=== TextDirection exported from material.dart? ==='
Get-ChildItem "$lib\src\material" -Filter *.dart -Recurse | Select-String -Pattern "export 'dart:ui'.*TextDirection|TextDirection" | Where-Object {$_.Line -match 'export'} | ForEach-Object { "$($_.Filename):$($_.Line.Trim())" }
Select-String -Path "$lib\material.dart" -Pattern 'TextDirection' | ForEach-Object { "material.dart: $($_.Line.Trim())" }
Write-Output '=== Icons.edit_document exists? ==='
Get-ChildItem "$lib\src\material" -Filter icons.dart | Select-String -Pattern 'edit_document' | Select-Object -First 6 | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== NavigationDestination label field ==='
Get-ChildItem "$lib\src\material" -Filter navigation_bar.dart | Select-String -Pattern 'required this\.label|this\.label|final.*label' | Select-Object -First 8 | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== CurvedInterval anywhere in repo? (maybe renamed) ==='
Get-ChildItem "$lib\src\animation" -Filter *.dart | Select-String -Pattern 'CurvedInterval' | Select-Object -First 5 | ForEach-Object { "$($_.Path):$($_.LineNumber)" }
Write-Output '=== flutter/material.dart exports scheduler? (Ticker) ==='
Select-String -Path "$lib\material.dart" -Pattern "export 'package:flutter/scheduler.dart'" | ForEach-Object { "$($_.Line.Trim())" }
