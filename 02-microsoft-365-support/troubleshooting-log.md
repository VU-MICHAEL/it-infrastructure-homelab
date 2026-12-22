# Troubleshooting log · Microsoft 365

[Overview](README.md) · [Procedure](administration-guide.md) · [Verification record](test-results.md)

These cases pair observations from the lab with fictional employee requests, approvals and support replies.

All three cases concern Casey Lee, an Office employee. For this exercise, **medium** means one person is blocked from a required task. **Low** means routine access with no immediate deadline. Reassess if other users report the same issue or a shift deadline is at risk.

## HD-3001

### “I can't sign in”

**Incident · Medium priority · Identity support · T3–T4**

Casey reports that Microsoft 365 rejected a sign-in before the start of a shift.

**First reply**

> Hi Casey, what error do you see, and at about what time did it happen? Did you get as far as a phone prompt? Please leave passwords and verification codes out of your reply.

**Investigation and resolution**

I filtered Entra interactive sign-ins to Casey Lee over the last 24 hours and compared the My Profile events on 22 December 2026. At 03:16:10 UTC, Entra rejected the credentials with error 50126. The failure details identify an invalid username or password without distinguishing which field was wrong.

Entra recorded an interrupted event at 03:16:32 UTC and a successful sign-in at 03:16:34 UTC. The interruption reason is unknown. The failed event lists single-factor authentication. No MFA prompt appeared during the test. I separately verified [Authenticator registration](screenshots/03-method.png) in Security info.

**Resolved** — [The event list and failure details](test-results.md) confirm access was restored within 24 seconds.

**Simulated customer reply**

> Hi Casey, Microsoft rejected the sign-in details on the first attempt. I confirmed your next successful sign-in a few seconds later. If this happens again, please send the error message and approximate time. Keep your password and verification codes private.

## HD-3002

### “My email works, but I can't open the Office inbox”

**Incident · Medium priority · Exchange Online · T5–T6**

Casey needed to answer shift requests from the department address. The Office manager authorized both reading and sending.

**First reply**

> Hi Casey, does your own inbox still open? Does the error appear when you open the Office inbox or when you try to reply?

**Investigation**

Casey's [Sent Items](screenshots/05b-request.png) contained the test message addressed to MF Lab Office. Opening the shared inbox returned HTTP 500. The [Outlook error details](screenshots/05-mail-before.png) included `AccessDeniedException`, which narrowed the investigation to mailbox access.

**Resolution and verification**

After Casey was added to the shared mailbox, I verified both tasks separately.

- **Read** — I opened [Lab shift request](screenshots/06b-inbox.png) in the department inbox.
- **Send As** — I checked [the approval message in Casey's inbox](screenshots/06-mail-after.png). Outlook showed MF Lab Office as the sender.

**Simulated customer reply**

> Hi Casey, the Office inbox now opens and the test message arrived from MF Lab Office. When answering shift requests, check the From field so employees see the department address.

## HD-3003

### “I need to read the shift schedule”

**Service request · Low priority · SharePoint · T7**

Casey needed next week's schedule. The owner approved viewing a single file.

**First reply**

> Hi Casey, please send the link you received and let me know when your shift starts. I'll check which file the link opens and confirm access with the scheduler.

**Investigation and action**

SharePoint displayed [You need access](screenshots/07-file-before.png). I selected [People you choose and Can view](screenshots/08-file-after.png) for Casey and tested the new link. The [schedule opened](screenshots/08b-schedule.png) and showed Casey on the Monday opening shift.

**Read access restored · Edit restriction unconfirmed**

The sharing dialog captured the intended setting. During offboarding I found and removed a remaining edit link. Its audience was unclear. For future requests, I would review all links and group grants while the employee account is still active to check whether another path allows editing.

**Simulated customer reply**

> Hi Casey, the new link opens the schedule for January 4–8. You're on the opening shift Monday at 7 a.m. Please send any shift changes to the Office inbox.
