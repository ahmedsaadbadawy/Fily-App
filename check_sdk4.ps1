$lib = 'C:\flutter\packages\flutter\lib'
Write-Output '=== CurvedInterval in SDK ==='
Get-ChildItem "$lib\src\animation" -Filter *.dart | Select-String -Pattern 'class CurvedInterval' | ForEach-Object { "$($_.Path):$($_.LineNumber)" }
Write-Output '=== Ticker in SDK ==='
Get-ChildItem "$lib\src\scheduler" -Filter *.dart | Select-String -Pattern 'class Ticker\b' | ForEach-Object { "$($_.Path):$($_.LineNumber)" }
Write-Output '=== TextDirection.ltr in SDK ==='
Get-ChildItem 'C:\flutter\bin\cache\pkg\sky_engine\lib\ui' -Filter *.dart | Select-String -Pattern 'enum TextDirection' | ForEach-Object { "$($_.Path):$($_.LineNumber)" }
Get-ChildItem 'C:\flutter\bin\cache\pkg\sky_engine\lib\ui' -Filter *.dart | Select-String -Pattern 'ltr,|rtl,' | Select-Object -First 8 | ForEach-Object { "$($_.Filename):$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== pushReplacement sig ==='
Get-ChildItem "$lib\src\widgets" -Filter navigator.dart | Select-String -Pattern 'pushReplacement' | Select-Object -First 8 | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== NavigationDestination label type ==='
Get-ChildItem "$lib\src\material" -Filter navigation_bar.dart | Select-String -Pattern 'label|this\.' | Select-Object -First 20 | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== flutter_screenutil version ==='
Select-String -Path 'D:\flutter_projects\fily\pubspec.lock' -Pattern 'flutter_screenutil' -Context 0,5 | Select-Object -First 2 | ForEach-Object { $_.Context.PostContext }
