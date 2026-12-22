<#
.SYNOPSIS
    ONBOARDING: creates a Maple Foods user in the right OU, adds the department group, creates the H: home folder.
.DESCRIPTION
    One command replaces ~8 manual ADUC steps (create user, set password, force change, set attributes,
    add group, set home folder, create folder, set NTFS permission).
    Username = first initial + last name (lower case); a number is added if it already exists.
.EXAMPLE
    .\New-MFUser.ps1 -FirstName Nadia -LastName Haddad -Department Production -Title 'Food Safety Coordinator' -Manager tgagnon
.EXAMPLE
    # Bulk: one shared initial password, users must change it at first logon
    $pw = Read-Host 'Initial password' -AsSecureString
    Import-Csv ..\..\design\users.csv | .\New-MFUser.ps1 -InitialPassword $pw
.EXAMPLE
    .\New-MFUser.ps1 -FirstName Test -LastName User -Department Office -WhatIf
#>
#Requires -Modules ActiveDirectory
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, ValueFromPipelineByPropertyName)][string]$FirstName,
    [Parameter(Mandatory, ValueFromPipelineByPropertyName)][string]$LastName,
    [Parameter(Mandatory, ValueFromPipelineByPropertyName)][ValidateSet('Office', 'Production', 'IT')][string]$Department,
    [Parameter(ValueFromPipelineByPropertyName)][string]$Title,
    [Parameter(ValueFromPipelineByPropertyName)][string]$Manager,
    [securestring]$InitialPassword,
    [string]$HomeRoot = '\\MF-DC01\Home$'
)

begin {
    $domain = Get-ADDomain
    $root   = "OU=MapleFoods,$($domain.DistinguishedName)"

    function New-TempPassword([int]$Length = 14) {
        $sets = 'ABCDEFGHJKLMNPQRSTUVWXYZ', 'abcdefghijkmnopqrstuvwxyz', '23456789', '!@#$%*?-'
        $all  = -join $sets
        $rng  = [System.Security.Cryptography.RandomNumberGenerator]::Create()
        $buf  = New-Object byte[] 4
        $chars = foreach ($i in 0..($Length - 1)) {
            $set = if ($i -lt $sets.Count) { $sets[$i] } else { $all }   # guarantees one of each type
            $rng.GetBytes($buf)
            $set[[BitConverter]::ToUInt32($buf, 0) % $set.Length]
        }
        -join ($chars | Sort-Object { Get-Random })
    }
}

process {
    # ---- username ----
    $base = (($FirstName.Substring(0, 1) + $LastName).ToLower() -replace '[^a-z0-9]', '')
    if ($base.Length -gt 18) { $base = $base.Substring(0, 18) }
    $sam = $base; $n = 2
    while (Get-ADUser -Filter "SamAccountName -eq '$sam'") { $sam = "$base$n"; $n++ }

    $ou       = "OU=$Department,$root"
    $name     = "$FirstName $LastName"
    if (Get-ADUser -Filter "Name -eq '$($name -replace "'", "''")'" -SearchBase $ou) { $name = "$name ($sam)" }
    $homePath = "$HomeRoot\$sam"

    $plain = $null
    if ($InitialPassword) { $pw = $InitialPassword }
    else { $plain = New-TempPassword; $pw = ConvertTo-SecureString $plain -AsPlainText -Force }

    if (-not $PSCmdlet.ShouldProcess("$name ($sam)", "Create user in $ou")) { return }

    $params = @{
        Name                  = $name
        DisplayName           = "$FirstName $LastName"
        GivenName             = $FirstName
        Surname               = $LastName
        SamAccountName        = $sam
        UserPrincipalName     = "$sam@$($domain.DNSRoot)"
        Path                  = $ou
        Department            = $Department
        Company               = 'Maple Foods'
        AccountPassword       = $pw
        ChangePasswordAtLogon = $true
        Enabled               = $true
        HomeDrive             = 'H:'
        HomeDirectory         = $homePath
        PassThru              = $true
    }
    if ($Title)   { $params.Title   = $Title }
    if ($Manager) { $params.Manager = $Manager }

    $user = New-ADUser @params
    Add-ADGroupMember -Identity "GG_$Department" -Members $user

    # Home folder: user gets Modify on their own folder only (SID avoids name-resolution delays)
    New-Item -Path $homePath -ItemType Directory -Force | Out-Null
    icacls $homePath /grant "*$($user.SID.Value):(OI)(CI)M" | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Warning "Could not set NTFS permission on $homePath" }

    [pscustomobject]@{
        Name         = $name
        Username     = $sam
        UPN          = "$sam@$($domain.DNSRoot)"
        OU           = $Department
        Group        = "GG_$Department"
        HomeDrive    = "H: -> $homePath"
        TempPassword = if ($plain) { $plain } else { '(as supplied)' }
        MustChange   = $true
    }
}
