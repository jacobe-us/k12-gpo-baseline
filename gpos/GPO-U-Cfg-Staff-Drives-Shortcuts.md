# U-Cfg-Staff-Drives-Shortcuts

| | |
| --- | --- |
| **Type** | User |
| **Link to** | Staff (user OU) |
| **GPO status** | Computer configuration settings disabled |
| **Licensing** | Any |
| **Replaces (source review)** | Shared Drives, Deploy General Shortcuts, Sharepoint Shortcut, Shortcuts - Everyone, Support shortcut |

One user GPO for mapped drives and desktop shortcuts, with item-level targeting by group instead of one GPO per department.

## Drive maps

`User Configuration → Preferences → Windows Settings → Drive Maps → New → Mapped Drive`

| Field | Value |
| --- | --- |
| Action | Update |
| Location | `\\<FileServer>\<Share>` |
| Drive letter | e.g. `S:` for Staff, `P:` for Public |
| Common → Item-level targeting | Security group (e.g. `Share-Staff`) |
| Common → Run in logged-on user's security context | Checked |

## Shortcuts

`User Configuration → Preferences → Windows Settings → Shortcuts → New → Shortcut`

- Target type: **URL** for web apps (SIS, LMS, helpdesk).
- Location: Desktop.
- Use item-level targeting by group, and review the list once a year. The source had shortcuts to surveys from 2016.

A helpdesk shortcut is a good default: name it `IT Helpdesk` and point it at your ticket portal.

## Verify

- Sign in as a pilot user from each group: the right drive letters appear in File Explorer and the right shortcuts on the desktop.

## Changed from the source review

- Shortcut and drive-map GPOs consolidated, with item-level targeting.
- The source's drive-map GPO was security-filtered to a test-taker group, which looked wrong. Check filters when rebuilding.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
