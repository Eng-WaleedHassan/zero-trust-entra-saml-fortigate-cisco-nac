<#
.SYNOPSIS
    Exports Windows NPS 802.1X authentication grants (Event 6272) and denials (Event 6273) for Monitor Mode review.
#>
[CmdletBinding()]
param([int]$HoursBack = 24, [string]$OutputCsv = "./reports/nps-8021x-audit.csv")

$since = (Get-Date).AddHours(-$HoursBack)
$events = Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = @(6272, 6273); StartTime = $since } -ErrorAction SilentlyContinue |
    Select-Object TimeCreated, Id, @{N='Result';E={if($_.Id -eq 6272){'GRANTED'}else{'DENIED'}}}, Message

$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$events | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "Exported $(@($events).Count) NPS RADIUS events -> $OutputCsv"
