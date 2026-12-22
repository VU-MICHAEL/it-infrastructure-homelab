<#
.SYNOPSIS
    Automated server-side checks for the Maple Foods domain. Prints PASS/FAIL and writes a Markdown table
    you can paste straight into test-results.md.
.EXAMPLE
    .\Invoke-MFLabTests.ps1
#>
#Requires -Modules ActiveDirectory, GroupPolicy, DhcpServer, DnsServer
[CmdletBinding()]
param([string]$OutFile = 'C:\MapleLab\Evidence\lab-tests.md')

$domain = Get-ADDomain
$dns    = $domain.DNSRoot
$root   = "OU=MapleFoods,$($domain.DistinguishedName)"
$results = New-Object System.Collections.Generic.List[object]

function Test-Lab {
    param([string]$Id, [string]$Name, [string]$Expected, [scriptblock]$Actual, [scriptblock]$Pass)
    try   { $a = & $Actual; $ok = [bool](& $Pass $a) }
    catch { $a = "ERROR: $($_.Exception.Message)"; $ok = $false }
    $results.Add([pscustomobject]@{
        Id = $Id; Test = $Name; Expected = $Expected; Actual = (@($a) -join ', '); Result = if ($ok) { 'PASS' } else { 'FAIL' }
    })
}

Test-Lab 'A1' 'Core DC services running' 'NTDS, DNS, Netlogon, Kdc, DHCPServer = Running' `
    { (Get-Service NTDS, DNS, Netlogon, Kdc, DHCPServer | Where-Object Status -eq 'Running').Name } `
    { param($a) @($a).Count -eq 5 }

Test-Lab 'A2' 'DC locator SRV record' "_ldap._tcp.dc._msdcs.$dns -> MF-DC01" `
    { (Resolve-DnsName "_ldap._tcp.dc._msdcs.$dns" -Type SRV | Where-Object Type -eq 'SRV').NameTarget } `
    { param($a) "$a" -match 'mf-dc01' }

Test-Lab 'A3' 'Reverse DNS (PTR)' '192.168.10.10 -> mf-dc01.maple.local' `
    { (Resolve-DnsName 192.168.10.10 -Type PTR).NameHost } `
    { param($a) "$a" -match 'mf-dc01' }

Test-Lab 'A4' 'DHCP authorised + VLAN10 scope active' 'Authorised; 192.168.10.0 Active' `
    { $s = Get-DhcpServerv4Scope -ScopeId 192.168.10.0; "Authorised=$([bool](Get-DhcpServerInDC)); Scope=$($s.State)" } `
    { param($a) $a -eq 'Authorised=True; Scope=Active' }

Test-Lab 'A5' 'Client has DHCP lease' 'MF-PC01 lease in .100-.200' `
    { Get-DhcpServerv4Lease -ScopeId 192.168.10.0 | Where-Object HostName -like 'MF-PC01*' | ForEach-Object { "$($_.HostName) $($_.IPAddress)" } } `
    { param($a) "$a" -match '192\.168\.10\.(1\d\d|200)' }

Test-Lab 'A6' 'OU structure' '7 OUs under MapleFoods' `
    { (Get-ADOrganizationalUnit -SearchBase $root -SearchScope OneLevel -Filter *).Name | Sort-Object } `
    { param($a) @($a).Count -eq 7 }

Test-Lab 'A7' 'Users per department' 'Office, Production, IT each >= 1' `
    { foreach ($d in 'Office', 'Production', 'IT') { "$d=$(@(Get-ADUser -SearchBase "OU=$d,$root" -Filter 'Enabled -eq $true').Count)" } } `
    { param($a) -not ($a -match '=0$') }

Test-Lab 'A8' 'AGDLP nesting' 'GG_<Dept> is member of DL_Share_<Dept>_RW' `
    { foreach ($d in 'Office', 'Production', 'IT') { "$d=$([bool](Get-ADGroupMember "DL_Share_${d}_RW" | Where-Object Name -eq "GG_$d"))" } } `
    { param($a) -not ($a -match 'False') }

Test-Lab 'A9' 'Shares exist with ABE' 'Office, Production, IT, Home$ = AccessBased' `
    { Get-SmbShare -Name Office, Production, IT, 'Home$' | ForEach-Object { "$($_.Name)=$($_.FolderEnumerationMode)" } } `
    { param($a) @($a | Where-Object { $_ -match 'AccessBased' }).Count -eq 4 }

Test-Lab 'A10' 'Password + lockout policy' 'MinLen 12, lockout after 5, 15 min' `
    { $p = Get-ADDefaultDomainPasswordPolicy; "MinLen=$($p.MinPasswordLength); Threshold=$($p.LockoutThreshold); Duration=$($p.LockoutDuration.TotalMinutes)" } `
    { param($a) $a -eq 'MinLen=12; Threshold=5; Duration=15' }

Test-Lab 'A11' 'GPOs linked to correct OUs' '3 MF-* GPOs linked' `
    {
        "Workstations:" + ((Get-GPInheritance "OU=Workstations,$root").GpoLinks.DisplayName -join '/')
        "Production:"   + ((Get-GPInheritance "OU=Production,$root").GpoLinks.DisplayName -join '/')
        "MapleFoods:"   + ((Get-GPInheritance $root).GpoLinks.DisplayName -join '/')
    } `
    { param($a) ("$a" -match 'MF-C-Workstation-Baseline') -and ("$a" -match 'MF-U-Production-Restrictions') -and ("$a" -match 'MF-U-DriveMaps') }

Test-Lab 'A12' 'Client in Workstations OU' 'MF-PC01 in OU=Workstations, enabled' `
    { $c = Get-ADComputer MF-PC01; "$($c.DistinguishedName) Enabled=$($c.Enabled)" } `
    { param($a) $a -match 'OU=Workstations' -and $a -match 'Enabled=True' }

# ---------- Output ----------
$results | Format-Table Id, Test, Result, Actual -AutoSize -Wrap
$pass = @($results | Where-Object Result -eq 'PASS').Count
$color = if ($pass -eq $results.Count) { 'Green' } else { 'Red' }
Write-Host ("{0}/{1} PASS  -  {2}  -  {3}" -f $pass, $results.Count, $env:COMPUTERNAME, (Get-Date -Format 'yyyy-MM-dd HH:mm')) -ForegroundColor $color

New-Item -Path (Split-Path $OutFile) -ItemType Directory -Force | Out-Null
$md = @("| # | Test | Expected | Actual | Result |", "|---|---|---|---|---|")
$md += $results | ForEach-Object { "| $($_.Id) | $($_.Test) | $($_.Expected) | $($_.Actual -replace '\|', '/') | $(if ($_.Result -eq 'PASS') { '✅ PASS' } else { '❌ FAIL' }) |" }
$md += '', "**$pass/$($results.Count) PASS** - run on $env:COMPUTERNAME, $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
$md | Set-Content -Path $OutFile -Encoding UTF8
Write-Host "Markdown table written to $OutFile" -ForegroundColor Cyan
