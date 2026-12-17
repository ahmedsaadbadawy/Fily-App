Write-Output '--- pushReplacement signature ---'
Select-String -Path 'C:\flutter\packages\flutter\lib\src\widgets\navigator.dart' -Pattern 'Route<T> pushReplacement|void pushReplacement' | Select-Object -First 6 | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '--- TextDirection enum body ---'
Select-String -Path 'C:\flutter\bin\cache\pkg\sky_engine\lib\ui\text.dart' -Pattern 'enum TextDirection' -Context 0,12 | Select-Object -First 1 | ForEach-Object { $_.Line; $_.Context.PostContext }
Write-Output '--- flutter export of ui text? ---'
Select-String -Path 'C:\flutter\packages\flutter\lib\painting.dart' -Pattern 'text' | Select-Object -First 8 | ForEach-Object { "$($_.Line.Trim())" }
