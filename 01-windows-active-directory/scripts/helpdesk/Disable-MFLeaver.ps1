<#
.SYNOPSIS
    OFFBOARDING: disables a leaver, scrambles the password, logs + removes group memberships, moves to OU=Disabled.
.DESCRIPTION
    Disable, don't delete: the account (and its SID/permissions history) can be restored if HR made a mistake
    or a manager needs access to the user's files. Delete after the retention period (e.g. 30-90 days).
    Group memberships are written to a CSV log first so access can be restored exactly.
    Prompts for confirmation (ConfirmImpact High); use -Confirm:$false to skip, -WhatIf to preview.
.EXAMPLE
    .\Disable-MFLeaver.ps1 -Identity ltremblay -Ticket HD-1004
#>
#Requires -Modules ActiveDirectory
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][Alias('SamAccountName')][string]$Identity,
    [Parameter(Mandatory)][string]$Ticket,
    [string]$LogPath = 'C:\MapleLab\Logs'
)

begin {
    $disabledOU = "OU=Disabled,OU=MapleFoods,$((Get-ADDomain).DistinguishedName)"
    New-Item -Path $LogPath -ItemType Directory -Force | Out-Null
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
}

process {
    $u = Get-ADUser -Identity $Identity -Properties MemberOf, HomeDirectory, Manager
    $groups = $u.MemberOf | ForEach-Object { ($_ -split ',')[0] -replace '^CN=' }

    if (-not $PSCmdlet.ShouldProcess($u.SamAccountName, 'Disable, scramble password, remove groups, move to OU=Disabled')) { return }

    # 1. Log what the user had
    [pscustomobject]@{
        Date          = Get-Date -Format 's'
        Ticket        = $Ticket
        User          = $u.SamAccountName
        Groups        = $groups -join ';'
        HomeDirectory = $u.HomeDirectory
        Manager       = $u.Manager
        By            = $env:USERNAME
    } | Export-Csv -Path (Join-Path $LogPath 'offboarding-log.csv') -Append -NoTypeInformation

    # 2. Disable + scramble password (32 random bytes, never shown)
    Disable-ADAccount -Identity $u
    $bytes = New-Object byte[] 32; $rng.GetBytes($bytes)
    $scramble = [Convert]::ToBase64String($bytes) + 'aA1!'
    Set-ADAccountPassword -Identity $u -Reset -NewPassword (ConvertTo-SecureString $scramble -AsPlainText -Force)

    # 3. Remove groups (Domain Users is the primary group and stays)
    foreach ($dn in $u.MemberOf) { Remove-ADGroupMember -Identity $dn -Members $u -Confirm:$false }

    # 4. Label and move
    Set-ADUser -Identity $u -Description "Disabled $(Get-Date -Format yyyy-MM-dd) | $Ticket | by $env:USERNAME"
    Move-ADObject -Identity $u.DistinguishedName -TargetPath $disabledOU

    $after = Get-ADUser -Identity $u.SID -Properties MemberOf, Description
    [pscustomobject]@{
        User          = $after.SamAccountName
        Enabled       = $after.Enabled
        OU            = 'Disabled'
        GroupsRemoved = $groups -join ', '
        GroupsNow     = @($after.MemberOf).Count
        Description   = $after.Description
        Log           = Join-Path $LogPath 'offboarding-log.csv'
    }
    Write-Host "Next: ask the manager where $($u.SamAccountName)'s H: drive ($($u.HomeDirectory)) should be archived." -ForegroundColor Cyan
}
