$dir = 'D:\flutter_projects\fily\lib\core\models'
Get-ChildItem $dir -Filter '*.dart' |
  Where-Object { $_.Name -notlike '*.freezed.dart' -and $_.Name -notlike '*.g.dart' } |
  ForEach-Object {
    $b = [System.IO.File]::ReadAllBytes($_.FullName)
    $bad = 0
    for ($i = 0; $i -lt $b.Length; $i++) {
      if ($b[$i] -ge 0x80) { $bad++ }
    }
    if ($bad -gt 0) {
      Write-Host "$($_.Name) nonascii=$bad"
    } else {
      Write-Host "$($_.Name) clean"
    }
  }
