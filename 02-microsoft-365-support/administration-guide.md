# Administration guide · Microsoft 365

[Overview](README.md) · [Troubleshooting log](troubleshooting-log.md) · [Test results](test-results.md)

This procedure covers a cloud-only Office employee at Maple Foods. The lab administrator manages access in a dedicated test tenant. Casey Lee uses a separate browser profile to verify the employee experience. The local Active Directory account database remains independent.

## 1. Provision the employee

**Request** — Give Casey access to email and documents without administrative privileges.

1. In Microsoft 365 admin center, open **Users → Active users → Add a user**. Create `casey.lab` on the test tenant's domain, set the usage location and retain the standard user role.
2. Assign an available license with Exchange Online and SharePoint Online. Reopen **Licenses and apps** to confirm both services are enabled.
3. In Entra, create the assigned security group `MF-Lab-Office` and add Casey. Confirm the member list. Department membership is independent of the permissions below.
4. Complete first sign-in as Casey, change the temporary password and confirm the correct profile opens. Keep credentials out of the ticket.

**Checks T1–T2** — Standard role, licensed services, successful sign-in and Office membership.

## 2. Verify authentication

Register Microsoft Authenticator from Casey's **Security info** page. Confirm the method appears after setup. In the simulated sign-in incident, compare one rejected password attempt with a successful retry under **Entra ID → Monitoring & health → Sign-in logs**.

Match the account, application and time before interpreting the failure reason. Review **Authentication Details** to determine whether the sign-in reached a second factor. Verify identity before any recovery action.

**Checks T3–T4** — Registered method and matching interactive events. [HD-3001](troubleshooting-log.md#hd-3001) covers the response to Casey.

## 3. Delegate the Office inbox

Create **MF Lab Office** under **Teams & groups → Shared mailboxes**. Keep direct sign-in blocked. Send a test request from Casey's inbox, then check access through **Open another mailbox** before granting permissions.

The simulated manager authorizes two tasks. Review each permission separately in Exchange admin center under **Recipients → Mailboxes → Delegation**.

| Approved task | Permission | Verification |
|---|---|---|
| Process incoming requests | Full Access | Casey can open the original message |
| Answer as the department | Send As | The reply arrives from MF Lab Office |

Add Casey as a member and check for missing approved permissions. Reopen Outlook in a fresh session after the change takes effect.

**Checks T5–T6** — Compare the initial denial with the completed message exchange. [HD-3002](troubleshooting-log.md#hd-3002) covers partial access.

## 4. Share the shift schedule

Store a fictional `Shift-Schedule.txt` in a private SharePoint site. Check an existing-access link as Casey. Review direct permissions, inherited access and sharing links before making changes.

With simulated owner approval, share the file using **Specific people → Can view**. Verify Casey can read it and the owner sees no separate edit grant. Leave the rest of the site private.

**Check T7** — Confirm both document availability and the permission boundary. See [HD-3003](troubleshooting-log.md#hd-3003).

## 5. Offboard the employee

At the simulated HR departure time, confirm the target account and record its current grants. Block Casey's sign-in and select **Sign out of all sessions**. Remove Office group membership, both mailbox permissions and the file grant. Review each access list again.

Test a fresh sign-in and retain the block message. Allow for propagation before investigating any remaining access. Retain the account and license pending a data retention decision.

**Check T8** — Verify the access lists and the new sign-in attempt independently.

## Microsoft references

[License assignment](https://learn.microsoft.com/en-us/office365/admin/manage/assign-licenses-to-users) · [Security info](https://support.microsoft.com/en-us/accounts-billing/work-school/set-up-security-info-from-a-sign-in-page) · [Shared mailboxes](https://learn.microsoft.com/en-us/microsoft-365/admin/email/create-a-shared-mailbox) · [SharePoint sharing](https://support.microsoft.com/en-us/sharepoint/sharepoint-sharing-and-permissions/share-sharepoint-files-or-folders) · [Offboarding](https://learn.microsoft.com/en-us/microsoft-365/admin/add-users/remove-former-employee-step-1)
