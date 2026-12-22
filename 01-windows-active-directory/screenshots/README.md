# Screenshots

[Lab overview](../README.md) · [Test results](../test-results.md)

| File | Used in | Shows |
|---|---|---|
| [01-aduc-ou-structure.png](01-aduc-ou-structure.png) | Lab 01 README | ADUC with the MapleFoods OU tree and the Production users |
| [02-client-mapped-drives.png](02-client-mapped-drives.png) | Lab 01 README | MF-PC01 as psingh: P: and H: in File Explorer, with `whoami` and `net use` |
| [03-onboarding-redacted.png](03-onboarding-redacted.png) | Lab 01 README and T8 | PowerShell provisioning and status verification with the temporary password redacted |
| [04-gpmc-gpo-links.png](04-gpmc-gpo-links.png) | build-guide.md | GPMC with the three GPOs linked under their OUs |
| [05-lab-tests-pass.png](05-lab-tests-pass.png) | test-results.md | `Invoke-MFLabTests.ps1`, 12/12 PASS |
| [06-lockout-unlock-pc01.png](06-lockout-unlock-pc01.png) | test-results.md | Client showing the account-locked message |
| [06-lockout-unlock-dc01.png](06-lockout-unlock-dc01.png) | test-results.md | `Unlock-MFUser.ps1` unlocking the account on MF-DC01 |
| [07-dc-roles-running.png](07-dc-roles-running.png) | build-guide.md | Server Manager with AD DS, DHCP, DNS and File Services all green |
| [08-dc-network-config.png](08-dc-network-config.png) | build-guide.md | `ipconfig /all` on MF-DC01 showing 192.168.10.10 |
| [09-hyperv-both-vms.png](09-hyperv-both-vms.png) | build-guide.md | Hyper-V Manager with MF-DC01 and MF-PC01 both Running |
