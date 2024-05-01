<#
.SYNOPSIS
    Registers Cisco Catalyst access switches as RADIUS clients on Windows Server NPS.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)][string]$SharedSecret,
    [hashtable[]]$Switches = @(
        @{ Name = 'HQ-ACC-SW01'; Address = '10.10.10.51' },
        @{ Name = 'HQ-ACC-SW02'; Address = '10.10.10.52' },
        @{ Name = 'BR01-ACC-SW01'; Address = '10.11.10.51' }
    )
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

foreach ($sw in $Switches) {
    if ($PSCmdlet.ShouldProcess($sw.Name, "Register RADIUS client $($sw.Address) in NPS")) {
        New-NpsRadiusClient -Name $sw.Name -Address $sw.Address -SharedSecret $SharedSecret -VendorName "Cisco" -Enabled $true
        Write-Output "[OK] Registered Cisco RADIUS client: $($sw.Name) ($($sw.Address))"
    }
}
