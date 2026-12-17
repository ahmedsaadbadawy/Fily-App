Write-Output '=== TextDirection defined in easy_localization 3.0.7 ==='
Get-ChildItem 'D:\.pub-cache\hosted\pub.dev\easy_localization-3.0.7\lib' -Include *.dart -Recurse -ErrorAction SilentlyContinue |
  Select-String -Pattern '(enum|class|typedef)\s+TextDirection' |
  ForEach-Object { "$($_.Filename):$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== TextDirection type decl in flutter_screenutil 5.9.3 ==='
Get-ChildItem 'D:\.pub-cache\hosted\pub.dev' -Directory -Filter 'flutter_screenutil-*' -ErrorAction SilentlyContinue |
  ForEach-Object {
    Get-ChildItem $_.FullName -Include *.dart -Recurse -ErrorAction SilentlyContinue |
      Select-String -Pattern '(enum|class|typedef)\s+TextDirection' |
      ForEach-Object { "$($_.Filename):$($_.LineNumber): $($_.Line.Trim())" }
  }
Write-Output '=== intl TextDirection decl ==='
Get-ChildItem 'D:\.pub-cache\hosted\pub.dev' -Directory -Filter 'intl-*' -ErrorAction SilentlyContinue |
  ForEach-Object {
    Get-ChildItem $_.FullName -Include *.dart -Recurse -ErrorAction SilentlyContinue |
      Select-String -Pattern '(enum|class|typedef)\s+TextDirection' |
      ForEach-Object { "$($_.Filename):$($_.LineNumber): $($_.Line.Trim())" }
  }
Write-Output '=== painting: does it re-export dart:ui TextDirection (so material gets it)? ==='
Get-ChildItem 'C:\flutter\packages\flutter\lib\src\painting' -Include *.dart -Recurse |
  Select-String -Pattern "export 'dart:ui'" |
  Select-Object -First 10 |
  ForEach-Object { "$($_.Filename):$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== List.of signature (generic T?) ==='
Get-ChildItem 'C:\flutter\bin\cache\dart-sdk\lib' -Include list.dart -Recurse -ErrorAction SilentlyContinue |
  Select-String -Pattern 'factory List' |
  Select-Object -First 8 |
  ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
