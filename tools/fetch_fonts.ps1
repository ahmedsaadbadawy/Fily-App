# Downloads the 5 Fily font families as static TTFs from the Google Fonts
# css2 API (serves TTF to very old user agents). Full fonts (all subsets).
# Run: powershell -ExecutionPolicy Bypass -File tools/fetch_fonts.ps1

$ErrorActionPreference = 'Stop'
$ua = 'Nokia5110'
$outDir = Join-Path $PSScriptRoot '..\assets\fonts'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$jobs = @(
  @{ Family = 'Cairo';          FamilyParam = 'Cairo';            Weight = 400; File = 'Cairo-Regular.ttf' },
  @{ Family = 'Cairo';          FamilyParam = 'Cairo';            Weight = 500; File = 'Cairo-Medium.ttf' },
  @{ Family = 'Cairo';          FamilyParam = 'Cairo';            Weight = 600; File = 'Cairo-SemiBold.ttf' },
  @{ Family = 'Cairo';          FamilyParam = 'Cairo';            Weight = 700; File = 'Cairo-Bold.ttf' },
  @{ Family = 'RedHatText';     FamilyParam = 'Red+Hat+Text';     Weight = 500; File = 'RedHatText-Medium.ttf' },
  @{ Family = 'RedHatText';     FamilyParam = 'Red+Hat+Text';     Weight = 600; File = 'RedHatText-SemiBold.ttf' },
  @{ Family = 'RedHatText';     FamilyParam = 'Red+Hat+Text';     Weight = 700; File = 'RedHatText-Bold.ttf' },
  @{ Family = 'RadioCanadaBig'; FamilyParam = 'Radio+Canada+Big'; Weight = 400; File = 'RadioCanadaBig-Regular.ttf' },
  @{ Family = 'RadioCanadaBig'; FamilyParam = 'Radio+Canada+Big'; Weight = 500; File = 'RadioCanadaBig-Medium.ttf' },
  @{ Family = 'RadioCanadaBig'; FamilyParam = 'Radio+Canada+Big'; Weight = 600; File = 'RadioCanadaBig-SemiBold.ttf' },
  @{ Family = 'RadioCanadaBig'; FamilyParam = 'Radio+Canada+Big'; Weight = 700; File = 'RadioCanadaBig-Bold.ttf' },
  @{ Family = 'JetBrainsMono';  FamilyParam = 'JetBrains+Mono';   Weight = 400; File = 'JetBrainsMono-Regular.ttf' },
  @{ Family = 'JetBrainsMono';  FamilyParam = 'JetBrains+Mono';   Weight = 500; File = 'JetBrainsMono-Medium.ttf' },
  @{ Family = 'JetBrainsMono';  FamilyParam = 'JetBrains+Mono';   Weight = 600; File = 'JetBrainsMono-SemiBold.ttf' },
  @{ Family = 'Caveat';         FamilyParam = 'Caveat';           Weight = 600; File = 'Caveat-Bold.ttf' },
  @{ Family = 'Caveat';         FamilyParam = 'Caveat';           Weight = 700; File = 'Caveat-ExtraBold.ttf' }
)

foreach ($job in $jobs) {
  $cssUrl = "https://fonts.googleapis.com/css2?family=$($job.FamilyParam):wght@$($job.Weight)"
  $css = (Invoke-WebRequest -Uri $cssUrl -Headers @{ 'User-Agent' = $ua } -UseBasicParsing).Content
  if ($css -notmatch 'url\((https://fonts\.gstatic\.com/[^)]+)\)') {
    throw "No TTF url found for $($job.Family) $($job.Weight): $css"
  }
  $fontUrl = $Matches[1]
  $dest = Join-Path $outDir $job.File
  Invoke-WebRequest -Uri $fontUrl -Headers @{ 'User-Agent' = $ua } -OutFile $dest -UseBasicParsing
  $bytes = [System.IO.File]::ReadAllBytes($dest)
  $magic = '{0:X2} {1:X2} {2:X2} {3:X2}' -f $bytes[0], $bytes[1], $bytes[2], $bytes[3]
  $sizeKb = [math]::Round($bytes.Length / 1kb, 1)
  if ($magic -ne '00 01 00 00') { throw "Bad TTF magic '$magic' for $($job.File)" }
  Write-Host ("OK  {0}  {1} KB  magic={2}" -f $job.File, $sizeKb, $magic)
}
Write-Host 'All fonts downloaded.'
