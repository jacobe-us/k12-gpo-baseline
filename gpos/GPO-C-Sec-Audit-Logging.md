# C-Sec-Audit-Logging

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Staff Computers, Shared Computers, Servers |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Any |
| **Replaces (source review)** | Audit & Logging Policies |

Logs are what an incident responder or auditor will ask for first. This GPO turns on the useful events and makes the logs big enough to cover more than a few hours.

## Force advanced audit policy

`Security Settings → Local Policies → Security Options`

| Setting | Value |
| --- | --- |
| Audit: Force audit policy subcategory settings (Windows Vista or later) to override audit policy category settings | Enabled |

## Advanced audit policy

`Security Settings → Advanced Audit Policy Configuration → Audit Policies`

| Category | Subcategory | Value |
| --- | --- | --- |
| Account Logon | Credential Validation | Success and Failure |
| Account Management | Security Group Management | Success |
| Account Management | User Account Management | Success and Failure |
| Detailed Tracking | Plug and Play Events | Success |
| Detailed Tracking | Process Creation | Success |
| Logon/Logoff | Account Lockout | Failure |
| Logon/Logoff | Group Membership | Success |
| Logon/Logoff | Logon | Success and Failure |
| Logon/Logoff | Logoff | Success |
| Logon/Logoff | Special Logon | Success |
| Object Access | Removable Storage | Success and Failure |
| Object Access | Detailed File Share | Failure |
| Policy Change | Audit Policy Change | Success |
| Policy Change | Authentication Policy Change | Success |
| Policy Change | MPSSVC Rule-Level Policy Change | Success and Failure |
| Privilege Use | Sensitive Privilege Use | Success and Failure |
| System | Security State Change | Success |
| System | Security System Extension | Success |
| System | System Integrity | Success and Failure |

## Process and PowerShell logging

| Setting | Path | Value |
| --- | --- | --- |
| Include command line in process creation events | Admin Templates → System → Audit Process Creation | Enabled |
| Turn on PowerShell Script Block Logging | Admin Templates → Windows Components → Windows PowerShell | Enabled |
| Turn on Module Logging | Same | Enabled, module names `*` (optional; noisy) |

Command lines can contain passwords typed on the command line. Limit who can read the Security log.

## Event log sizes

`Admin Templates → Windows Components → Event Log Service → <log> → Specify the maximum log file size (KB)`

| Log | Size |
| --- | --- |
| Security | 196608 (192 MB) |
| System | 32768 |
| Application | 32768 |

The `Microsoft-Windows-PowerShell/Operational` log (where script block events land) has no ADMX setting. Raise it with your RMM or a startup script: `wevtutil sl Microsoft-Windows-PowerShell/Operational /ms:67108864` (64 MB).

## Where logs go

Local logs are lost if a machine is wiped or encrypted by ransomware. If you have an RMM, SIEM or Windows Event Forwarding server, forward at least the Security log from servers and domain controllers.

## Verify

- `auditpol /get /category:*` on the pilot matches the table.
- Run `whoami` in PowerShell, then look for event 4688 (with the command line) in the Security log and event 4104 in *Microsoft-Windows-PowerShell/Operational*.

## Changed from the source review

- Kept the source's useful subcategories (Credential Validation, PNP, Process Creation, Removable Storage, MPSSVC, Sensitive Privilege Use).
- Added logon/logoff, account management, PowerShell script block logging and log sizes.
- **Not carried over:** *Network security: Restrict NTLM: Outgoing NTLM traffic to remote servers*. Restricting NTLM needs its own audit-first project.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
