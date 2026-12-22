<#
.SYNOPSIS
    GROUP MEMBERSHIP: adds or removes a user from a group and shows the result.
.DESCRIPTION
    Access is granted to role groups (GG_*), never to individual users. The user must SIGN OUT AND BACK IN
    afterwards: group SIDs are added to the Kerberos ticket / access token only at logon.
.EXAMPLE
    .\Set-MFGroupMembership.ps1 -Identity psingh -Group GG_Production
.EXAMPLE
    .\Set-MFGroupMembership.ps1 -Identity psingh -Group GG_Office -Action Remove
#>
#Requires -Modules ActiveDirectory
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Identity,
    [Parameter(Mandatory)][string]$Group,
    [ValidateSet('Add', 'Remove')][string]$Action = 'Add'
)

$u = Get-ADUser  -Identity $Identity
$g = Get-ADGroup -Identity $Group
$isMember = [bool](Get-ADGroupMember -Identity $g | Where-Object SID -eq $u.SID)

switch ($Action) {
    'Add' {
        if ($isMember) { Write-Host "$($u.SamAccountName) is already in $($g.Name)" -ForegroundColor Yellow }
        elseif ($PSCmdlet.ShouldProcess($u.SamAccountName, "Add to $($g.Name)")) { Add-ADGroupMember -Identity $g -Members $u }
    }
    'Remove' {
        if (-not $isMember) { Write-Host "$($u.SamAccountName) is not in $($g.Name)" -ForegroundColor Yellow }
        elseif ($PSCmdlet.ShouldProcess($u.SamAccountName, "Remove from $($g.Name)")) { Remove-ADGroupMember -Identity $g -Members $u -Confirm:$false }
    }
}

[pscustomobject]@{
    User   = $u.SamAccountName
    Action = $Action
    Group  = $g.Name
    Groups = ((Get-ADUser $u -Properties MemberOf).MemberOf | ForEach-Object { ($_ -split ',')[0] -replace '^CN=' } | Sort-Object) -join ', '
}
Write-Host 'Ask the user to sign out and back in (group changes apply at next logon).' -ForegroundColor Cyan
