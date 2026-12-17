$lib = 'C:\flutter\packages\flutter\lib'
Write-Output '=== CurvedInterval anywhere in Flutter lib ==='
Get-ChildItem "$lib\src" -Filter *.dart -Recurse | Select-String -Pattern 'CurvedInterval' | Select-Object -First 6 | ForEach-Object { "$($_.Path.Replace('C:\flutter\packages\flutter\lib\','')):$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== MaterialPageRoute exists? ==='
Get-ChildItem "$lib\src" -Filter *.dart -Recurse | Select-String -Pattern 'class MaterialPageRoute' | Select-Object -First 3 | ForEach-Object { "$($_.Path.Replace('C:\flutter\packages\flutter\lib\','')):$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== pushReplacement parameter type ==='
Get-ChildItem "$lib\src\widgets" -Filter navigator.dart | Select-String -Pattern 'Future<T\?> pushReplacement' -Context 0,3 | Select-Object -First 1 | ForEach-Object { $_.Line.Trim(); $_.Context.PostContext }
Write-Output '=== flutter/scheduler.dart exports ticker? ==='
Select-String -Path 'C:\flutter\packages\flutter\lib\scheduler.dart' -Pattern 'ticker' | ForEach-Object { "$($_.Line.Trim())" }
Write-Output '=== Is Interval a drop-in? (has constructor begin/end/curve) ==='
Get-ChildItem "$lib\src\animation" -Filter curves.dart | Select-String -Pattern 'class Interval' -Context 0,18 | Select-Object -First 1 | ForEach-Object { $_.Line; $_.Context.PostContext }
