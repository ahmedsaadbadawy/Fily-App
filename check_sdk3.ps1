$lib = 'C:\flutter\packages\flutter\lib'
Write-Output '=== TextDirection export chain ==='
Get-ChildItem "$lib\src\painting" -Filter *.dart -Recurse |
  Select-String -Pattern "export 'dart:ui'[^;]*TextDirection|TextDirection[^;]*;" |
  Where-Object { $_.Line -match "export" } |
  ForEach-Object { "$($_.Path.Replace('C:\flutter\packages\flutter\lib\','')):$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== ticker export in widgets/material ==='
Select-String -Path "$lib\widgets.dart","$lib\material.dart" -Pattern "scheduler|ticker" | ForEach-Object { "$($_.Filename): $($_.Line.Trim())" }
Write-Output '=== push/pushReplacement in Navigator ==='
Select-String -Path "$lib\src\widgets\navigator.dart" -Pattern "^\s*(Route<T>|void|T\?|bool).*(push|pushReplacement|pop)\s*\(" | Select-Object -First 15 | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== Interval ctor ==='
Select-String -Path "$lib\src\animation\curves.dart" -Pattern "class Interval" -Context 0,25 | Select-Object -First 1 | ForEach-Object { $_.Line; $_.Context.PostContext }
Write-Output '=== MaterialPage class ==='
Select-String -Path "$lib\src\widgets\pages.dart","$lib\src\material\page.dart" -Pattern "^class MaterialPage|class Page" | Select-Object -First 4 | ForEach-Object { "$($_.Filename):$($_.LineNumber): $($_.Line.Trim())" }
