$lib = 'C:\flutter\packages\flutter\lib'
Write-Output '=== A) CurvedInterval substring anywhere in flutter src ==='
$c = (Get-ChildItem "$lib\src" -Include *.dart -Recurse | Select-String -Pattern 'CurvedInterval' | Measure-Object).Count
Write-Output "CurvedInterval hits: $c"
Get-ChildItem "$lib\src\animation" -Filter *.dart | Select-String -Pattern 'CurvedInterval' | Select-Object -First 4 | ForEach-Object { "$($_.Filename):$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== B) all TextDirection DEFINITIONS (enum/class/typedef/extension/mixin) in flutter src + ui ==='
Get-ChildItem "$lib\src" -Include *.dart -Recurse | Select-String -Pattern '(enum|class|typedef|extension|abstract class)\s+TextDirection' | ForEach-Object { "$($_.Path.Replace('C:\flutter\packages\flutter\lib\','')):$($_.LineNumber): $($_.Line.Trim())" }
Get-ChildItem 'C:\flutter\bin\cache\pkg\sky_engine\lib\ui' -Filter *.dart | Select-String -Pattern '(enum|class|typedef)\s+TextDirection' | ForEach-Object { "UI $($_.Filename):$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== C) List.unmodifiable signature in current SDK ==='
Get-ChildItem 'C:\flutter\bin\cache\dart-sdk\lib' -Include list.dart -Recurse -ErrorAction SilentlyContinue | Select-String -Pattern 'unmodifiable' | Select-Object -First 6 | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== D) path version in pubspec.lock ==='
Select-String -Path 'D:\flutter_projects\fily\pubspec.lock' -Pattern '^  path:' -Context 0,4 | Select-Object -First 1 | ForEach-Object { $_.Line; $_.Context.PostContext }
Write-Output '=== E) Icons used in hub const list (const-ness) ==='
Get-ChildItem "$lib\src\material" -Filter icons.dart | Select-String -Pattern 'static (const )?(IconData|IconData get) (fingerprint_outlined|calculate_outlined|swap_horiz_outlined|archive_outlined|edit_document)\b' | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== F) NavigationDestination.label type ==='
Get-ChildItem "$lib\src\material" -Filter navigation_bar.dart | Select-String -Pattern 'required this\.label' -Context 3,1 | Select-Object -First 1 | ForEach-Object { $_.PreContext; $_.Line; $_.PostContext }
Write-Output '=== G) does material.dart export scheduler (for Ticker)? ==='
Select-String -Path "$lib\material.dart" -Pattern 'scheduler' | ForEach-Object { "material: $($_.Line.Trim())" }
Select-String -Path "$lib\widgets.dart" -Pattern 'scheduler' | ForEach-Object { "widgets: $($_.Line.Trim())" }
