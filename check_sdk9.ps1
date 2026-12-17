Write-Output '=== Dart SDK: List.unmodifiable declaration ==='
Get-ChildItem 'C:\flutter\bin\cache\dart-sdk\lib' -Include list.dart -Recurse -ErrorAction SilentlyContinue | Select-String -Pattern 'unmodifiable' -Context 3,2 | Select-Object -First 4 | ForEach-Object { $_.PreContext | ForEach-Object {"  $_"}; $_.Line; $_.PostContext | ForEach-Object {"  $_"}; '---' }
Write-Output '=== Confirm single WorkspaceSnapshot ==='
Get-ChildItem 'D:\flutter_projects\fily\lib' -Include *.dart -Recurse | Select-String -Pattern 'class WorkspaceSnapshot' | ForEach-Object { "$($_.Path):$($_.LineNumber)" }
Write-Output '=== ValueNotifier.value getter ==='
Get-ChildItem 'D:\flutter\packages\flutter\lib\src\foundation\change_notifier.dart' -Filter *.dart | Select-String -Pattern 'T get value|value = ' | Select-Object -First 6 | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }
Write-Output '=== easy_localization: does String tr() need import? (public_ext exports) ==='
Select-String -Path 'D:\.pub-cache\hosted\pub.dev\easy_localization-3.0.7\lib\easy_localization.dart' -Pattern "export 'src/public_ext.dart'|export 'src/public.dart'" | ForEach-Object { "$($_.Line.Trim())" }
