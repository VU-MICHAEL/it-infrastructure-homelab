# Microsoft 365 test results

[Overview](README.md) · [Administration guide](administration-guide.md) · [Troubleshooting log](troubleshooting-log.md)

**Eight checks completed · Seven passed · One partially verified**

## Screenshots by test

Expand an Evidence cell to preview screenshots. Select an image to open it at full size.

<table>
<thead><tr><th>Test</th><th>Result</th><th>What I observed</th><th>Evidence</th></tr></thead>
<tbody>
<tr>
<td>T1 · Onboarding</td><td>Passed</td><td>Casey had Business Standard, no administrator role and a working My Account profile.</td>
<td><details><summary>3 images</summary>
<p>Business Standard license assigned to Casey Lee<br /><a href="screenshots/01-account.png"><img src="screenshots/01-account.png" alt="Business Standard license assigned to Casey Lee" width="320" /></a></p>
<p>Standard account with no administrator privileges<br /><a href="screenshots/01b-role.png"><img src="screenshots/01b-role.png" alt="Standard account with no administrator privileges" width="320" /></a></p>
<p>Casey’s first successful visit to My Account<br /><a href="screenshots/01c-profile.png"><img src="screenshots/01c-profile.png" alt="Casey’s first successful visit to My Account" width="320" /></a></p>
</details></td></tr>
<tr>
<td>T2 · Group assignment</td><td>Passed</td><td>Entra listed Casey as a direct member of MF-Lab-Office.</td>
<td><details><summary>1 image</summary>
<p>Direct membership in MF-Lab-Office<br /><a href="screenshots/02-group.png"><img src="screenshots/02-group.png" alt="Direct membership in MF-Lab-Office" width="320" /></a></p>
</details></td></tr>
<tr>
<td>T3 · MFA registration</td><td>Passed</td><td>Security info listed Microsoft Authenticator for push MFA.</td>
<td><details><summary>1 image</summary>
<p>Microsoft Authenticator registered for push notifications<br /><a href="screenshots/03-method.png"><img src="screenshots/03-method.png" alt="Microsoft Authenticator registered for push notifications" width="320" /></a></p>
</details></td></tr>
<tr>
<td>T4 · Sign-in diagnosis</td><td>Passed</td><td>Entra recorded invalid credentials followed by a successful sign-in to My Profile.</td>
<td><details><summary>2 images</summary>
<p>Failed, interrupted and successful interactive sign-ins<br /><a href="screenshots/04-signins.png"><img src="screenshots/04-signins.png" alt="Failed, interrupted and successful interactive sign-ins" width="320" /></a></p>
<p>Entra error 50126 identifies invalid credentials<br /><a href="screenshots/04b-reason.png"><img src="screenshots/04b-reason.png" alt="Entra error 50126 identifies invalid credentials" width="320" /></a></p>
</details></td></tr>
<tr>
<td>T5 · Before mailbox delegation</td><td>Passed</td><td>Casey could send a request from the personal mailbox. Opening the shared inbox returned AccessDeniedException.</td>
<td><details><summary>2 images</summary>
<p>Shift request sent from Casey’s mailbox<br /><a href="screenshots/05b-request.png"><img src="screenshots/05b-request.png" alt="Shift request sent from Casey’s mailbox" width="320" /></a></p>
<p>Exchange denies access to the shared inbox<br /><a href="screenshots/05-mail-before.png"><img src="screenshots/05-mail-before.png" alt="Exchange denies access to the shared inbox" width="320" /></a></p>
</details></td></tr>
<tr>
<td>T6 · After mailbox delegation</td><td>Passed</td><td>The original request opened in the shared inbox. Casey received the approval message from MF Lab Office.</td>
<td><details><summary>2 images</summary>
<p>Original shift request open in MF Lab Office<br /><a href="screenshots/06b-inbox.png"><img src="screenshots/06b-inbox.png" alt="Original shift request open in MF Lab Office" width="320" /></a></p>
<p>Approval received from the shared address<br /><a href="screenshots/06-mail-after.png"><img src="screenshots/06-mail-after.png" alt="Approval received from the shared address" width="320" /></a></p>
</details></td></tr>
<tr>
<td>T7 · SharePoint permissions</td><td>Partial</td><td>The original link denied access. The schedule opened after sharing. The screenshots show Can view selected but leave effective edit rights unconfirmed.</td>
<td><details><summary>3 images</summary>
<p>SharePoint denies access to the schedule<br /><a href="screenshots/07-file-before.png"><img src="screenshots/07-file-before.png" alt="SharePoint denies access to the schedule" width="320" /></a></p>
<p>Casey selected with Can view in the sharing dialog<br /><a href="screenshots/08-file-after.png"><img src="screenshots/08-file-after.png" alt="Casey selected with Can view in the sharing dialog" width="320" /></a></p>
<p>Schedule opens after sharing<br /><a href="screenshots/08b-schedule.png"><img src="screenshots/08b-schedule.png" alt="Schedule opens after sharing" width="320" /></a></p>
</details></td></tr>
<tr>
<td>T8 · Offboarding</td><td>Passed</td><td>The lab group, mailbox grants and file sharing link were removed. Microsoft rejected a new sign-in.</td>
<td><details><summary>6 images</summary>
<p>Administrator blocks Casey’s sign-in<br /><a href="screenshots/09-blocked.png"><img src="screenshots/09-blocked.png" alt="Administrator blocks Casey’s sign-in" width="320" /></a></p>
<p>Entra confirms removal from the Office group<br /><a href="screenshots/09b-group.png"><img src="screenshots/09b-group.png" alt="Entra confirms removal from the Office group" width="320" /></a></p>
<p>Exchange shows zero Full Access and Send As delegates<br /><a href="screenshots/09c-mail.png"><img src="screenshots/09c-mail.png" alt="Exchange shows zero Full Access and Send As delegates" width="320" /></a></p>
<p>SharePoint lists one remaining link<br /><a href="screenshots/09d-file.png"><img src="screenshots/09d-file.png" alt="SharePoint lists one remaining link" width="320" /></a></p>
<p>The remaining sharing link has been removed<br /><a href="screenshots/09d-file-after.png"><img src="screenshots/09d-file-after.png" alt="The remaining sharing link has been removed" width="320" /></a></p>
<p>Microsoft denies Casey’s new sign-in attempt<br /><a href="screenshots/09e-signin.png"><img src="screenshots/09e-signin.png" alt="Microsoft denies Casey’s new sign-in attempt" width="320" /></a></p>
</details></td></tr>
</tbody></table>

## Sign-in investigation

Casey Lee · My Profile · 22 December 2026 · UTC

| Time | Result | Interpretation |
|---|---|---|
| 03:16:10 | Failure | Error 50126 indicates an invalid username or password. The event lists single-factor authentication. |
| 03:16:32 | Interrupted | The event list does not identify the reason. |
| 03:16:34 | Success | Access succeeded 24 seconds after the failure. No MFA prompt appeared during the test. |

The Security info page verifies registration. The sign-in sequence does not establish that an MFA challenge was required.

## SharePoint access review

The approved scope was one [shift schedule](Shift-Schedule.txt). The owner selected **People you choose → Casey Lee → Can view**. A separate edit link surfaced during offboarding. Its audience was unclear, so the evidence cannot establish whether Casey could edit the file during the test. I removed the remaining link and checked the file again.

## Offboarding evidence

| Control | Verification |
|---|---|
| Account | [Sign-in blocked](screenshots/09-blocked.png) in Microsoft 365 |
| Department group | [Removal confirmed](screenshots/09b-group.png) with zero direct members remaining |
| Exchange | [Zero delegates](screenshots/09c-mail.png) for both Send As and Full Access |
| SharePoint | [One remaining link](screenshots/09d-file.png) followed by [no visible direct shares or link count](screenshots/09d-file-after.png). Four groups remained listed. |
| Fresh sign-in | [Microsoft displayed an account lock message](screenshots/09e-signin.png). This check covers new sign-ins only. |
