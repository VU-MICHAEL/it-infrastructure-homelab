<#
.SYNOPSIS
    ACCOUNT UNLOCK: lists locked accounts (no parameter) or unlocks one user and shows WHERE the lockout came from.
.DESCRIPTION
    Lockout source = "Caller Computer" in event 4740 on the PDC emulator. If the same PC keeps locking the account,
    look there for a saved old password (mapped drive, Credential Manager, phone email, scheduled task).
.EXAMPLE
    .\Unlock-MFUser.ps1                 # who is locked out right now?
.EXAMPLE
    .\Unlock-MFUser.ps1 -Identity psingh
#>
#Requires -Modules ActiveDirectory
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(ValueFromPipeline, ValueFromPipelineByPropertyName)][Alias('SamAccountName')][string]$Identity,
    [int]$EventsToSearch = 200
)

begin { $pdc = (Get-ADDomain).PDCEmulator }

process {
    if (-not $Identity) {
        $locked = Search-ADAccount -LockedOut -UsersOnly
        if (-not $locked) { Write-Host 'No locked-out accounts.' -ForegroundColor Green; return }
        $locked | Get-ADUser -Properties LockoutTime, BadLogonCount |
            Select-Object SamAccountName, Name, BadLogonCount, @{ n = 'LockedAt'; e = { [datetime]::FromFileTime($_.LockoutTime) } }
        return
    }

    $u = Get-ADUser -Identity $Identity -Properties LockedOut, BadLogonCount, LastBadPasswordAttempt

    # Event 4740: Properties[0] = locked user, Properties[1] = caller computer (lockout source)
    $evt = Get-WinEvent -ComputerName $pdc -FilterHashtable @{ LogName = 'Security'; Id = 4740 } -MaxEvents $EventsToSearch -ErrorAction SilentlyContinue |
        Where-Object { $_.Properties[0].Value -eq $u.SamAccountName } | Select-Object -First 1

    [pscustomobject]@{
        User            = $u.SamAccountName
        LockedOut       = $u.LockedOut
        BadLogonCount   = $u.BadLogonCount
        LastBadPassword = $u.LastBadPasswordAttempt
        LockoutSource   = if ($evt) { $evt.Properties[1].Value } else { '(no 4740 event found)' }
        LockoutEvent    = if ($evt) { $evt.TimeCreated } else { $null }
    } | Format-List

    if ($u.LockedOut -and $PSCmdlet.ShouldProcess($u.SamAccountName, 'Unlock account')) {
        Unlock-ADAccount -Identity $u
        $after = (Get-ADUser -Identity $u -Properties LockedOut).LockedOut
        Write-Host "Unlocked $($u.SamAccountName). LockedOut now: $after" -ForegroundColor Green
    }
    elseif (-not $u.LockedOut) {
        Write-Host "$($u.SamAccountName) is not locked out - check password expiry / disabled state with Get-MFUserStatus.ps1" -ForegroundColor Yellow
    }
}
