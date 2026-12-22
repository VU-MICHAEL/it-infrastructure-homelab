<#
.SYNOPSIS
    PASSWORD RESET: sets a random temporary password, forces change at next logon, unlocks if locked.
.DESCRIPTION
    Help desk rule: VERIFY THE CALLER'S IDENTITY FIRST (call back on the number in the directory or confirm with
    their manager). Give the temporary password by phone or in person, never by email.
    Delegated: members of GG_IT can run this against Office/Production/IT users without being Domain Admins.
.EXAMPLE
    .\Reset-MFUserPassword.ps1 -Identity psingh
#>
#Requires -Modules ActiveDirectory
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][Alias('SamAccountName')][string]$Identity,
    [pscredential]$Credential
)

begin {
    function New-TempPassword([int]$Length = 14) {
        $sets = 'ABCDEFGHJKLMNPQRSTUVWXYZ', 'abcdefghijkmnopqrstuvwxyz', '23456789', '!@#$%*?-'
        $all  = -join $sets
        $rng  = [System.Security.Cryptography.RandomNumberGenerator]::Create()
        $buf  = New-Object byte[] 4
        $chars = foreach ($i in 0..($Length - 1)) {
            $set = if ($i -lt $sets.Count) { $sets[$i] } else { $all }
            $rng.GetBytes($buf)
            $set[[BitConverter]::ToUInt32($buf, 0) % $set.Length]
        }
        -join ($chars | Sort-Object { Get-Random })
    }
    $cred = @{}
    if ($Credential) { $cred.Credential = $Credential }
}

process {
    $u = Get-ADUser -Identity $Identity -Properties LockedOut @cred
    $temp = New-TempPassword
    if (-not $PSCmdlet.ShouldProcess($u.SamAccountName, 'Reset password')) { return }

    Set-ADAccountPassword -Identity $u -Reset -NewPassword (ConvertTo-SecureString $temp -AsPlainText -Force) @cred
    Set-ADUser -Identity $u -ChangePasswordAtLogon $true @cred
    $wasLocked = $u.LockedOut
    if ($wasLocked) { Unlock-ADAccount -Identity $u @cred }

    [pscustomobject]@{
        User           = $u.SamAccountName
        TempPassword   = $temp
        MustChange     = $true
        WasLockedOut   = $wasLocked
        LockedOutNow   = (Get-ADUser -Identity $u -Properties LockedOut @cred).LockedOut
        ResetBy        = $env:USERNAME
        Time           = Get-Date -Format 'yyyy-MM-dd HH:mm'
    }
}
