<#
.SYNOPSIS
    FIRST STEP FOR ANY "I CAN'T LOG IN / I CAN'T ACCESS X" TICKET: one-screen account health check.
.EXAMPLE
    .\Get-MFUserStatus.ps1 psingh
.EXAMPLE
    'schen','psingh' | .\Get-MFUserStatus.ps1 | Format-Table User, Enabled, LockedOut, PasswordExpires
#>
#Requires -Modules ActiveDirectory
[CmdletBinding()]
param([Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][Alias('SamAccountName')][string]$Identity)

process {
    $props = 'DisplayName', 'Title', 'Department', 'Enabled', 'LockedOut', 'BadLogonCount', 'LastBadPasswordAttempt',
             'PasswordLastSet', 'PasswordExpired', 'PasswordNeverExpires', 'LastLogonDate', 'MemberOf',
             'HomeDrive', 'HomeDirectory', 'msDS-UserPasswordExpiryTimeComputed', 'Manager'
    $u = Get-ADUser -Identity $Identity -Properties $props

    $expires = try {
        if ($u.PasswordNeverExpires) { 'Never' }
        elseif (-not $u.PasswordLastSet) { 'Must change at next logon' }
        else { [datetime]::FromFileTime($u.'msDS-UserPasswordExpiryTimeComputed') }
    } catch { 'Unknown' }

    [pscustomobject]@{
        User            = $u.SamAccountName
        Name            = $u.DisplayName
        Title           = $u.Title
        OU              = ($u.DistinguishedName -split ',', 3)[1] -replace '^OU='
        Enabled         = $u.Enabled
        LockedOut       = $u.LockedOut
        BadLogonCount   = $u.BadLogonCount
        LastBadPassword = $u.LastBadPasswordAttempt
        PasswordLastSet = $u.PasswordLastSet
        PasswordExpired = $u.PasswordExpired
        PasswordExpires = $expires
        LastLogon       = $u.LastLogonDate
        HomeDrive       = if ($u.HomeDrive) { "$($u.HomeDrive) -> $($u.HomeDirectory)" } else { '(none)' }
        Groups          = ($u.MemberOf | ForEach-Object { ($_ -split ',')[0] -replace '^CN=' } | Sort-Object) -join ', '
    }
}
