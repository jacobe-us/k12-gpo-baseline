# C-Sec-Admin-Tiering

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Staff Computers, Shared Computers. **Never** Domain Controllers or Servers. |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Any |
| **Replaces (source review)** | Nothing (new) |

Keeps domain admin credentials off ordinary workstations, where malware could steal them, and stops local admin accounts being used to hop between PCs over the network.

## User Rights Assignment

`Security Settings → Local Policies → User Rights Assignment`

| Setting | Add |
| --- | --- |
| Deny log on locally | `<DOMAIN>\Domain Admins`, `<DOMAIN>\Enterprise Admins`, `<DOMAIN>\Schema Admins` |
| Deny log on through Remote Desktop Services | Same as above, plus `NT AUTHORITY\Local account and member of Administrators group` |
| Deny access to this computer from the network | Same groups, plus `NT AUTHORITY\Local account and member of Administrators group` |

Do workstation support with a separate account in `<Workstation Admins>` (see [C-Sec-LAPS](GPO-C-Sec-LAPS.md)). Make sure IT has that account **before** linking this GPO.

## Verify

- From a pilot workstation, try signing in with a Domain Admins account: it should be refused with *The sign-in method you're trying to use isn't allowed*.
- Confirm your `<Workstation Admins>` account can still sign in and run elevated tools **before** linking wider.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
