$sdk = 'C:\flutter\packages\flutter\lib'
Write-Output '--- EdgeInsets.only sig ---'
Select-String -Path "$sdk\src\painting\basic_types.dart" -Pattern 'EdgeInsets\.only\(' -Context 0,8 | Select-Object -First 1 | ForEach-Object { $_.Line; $_.Context.PostContext }
Write-Output '--- Ticker class ---'
Select-String -Path "$sdk\src\scheduler\binding.dart" -Pattern 'class Ticker' | Select-Object -First 2
Write-Output '--- CurvedInterval ---'
Select-String -Path "$sdk\src\animation\curves.dart" -Pattern 'class CurvedInterval' | Select-Object -First 2
Write-Output '--- TextDirection values ---'
Select-String -Path "$sdk\src\painting\text_direction.dart" -Pattern 'const TextDirection (ltr|rtl)' | Select-Object -First 4
Write-Output '--- pushReplacement signature ---'
Select-String -Path "$sdk\src\widgets\navigator.dart" -Pattern 'void pushReplacement' | Select-Object -First 2 | ForEach-Object { "$($_.LineNumber): $($_.Line)" }
Write-Output '--- folder_zip icon ---'
Select-String -Path "$sdk\src\material\icons.dart" -Pattern 'folder_zip' | Select-Object -First 3 | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '--- flutter_screenutil version ---'
Get-Content 'D:\flutter_projects\fily\pubspec.lock' | Select-String -Pattern 'screenutil' -Context 1,3 | Select-Object -First 2
