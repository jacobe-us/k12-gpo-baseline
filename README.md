# K-12 GPO Baseline

I put this together while reviewing Group Policy at a K–8 school. Staff were using domain-joined Windows PCs and most students were on Chromebooks. I wanted to be able to look up a policy, see where it was linked and tell whether it was doing what we expected.

If a policy works in one OU and fails in another, the first thing I check is which GPOs actually applied. Run [gpresult](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/gpresult) on the affected PC and a working one. Compare the computer and user results separately.

## Plan a pilot

1. Replace the placeholders for your domain. Map the [OU design](docs/ou-design-and-naming.md) to a pilot computer, a pilot user and an unaffected comparison device.
2. Use the [rollout matrix](docs/rollout.md) to identify dependencies. It includes Office LTSC and Google Drive for desktop examples.
3. [Back up the policies](docs/deploy-and-verify.md) before you change the links. Microsoft documents the backup path and permissions under [Backup-GPO](https://learn.microsoft.com/en-us/powershell/module/grouppolicy/backup-gpo).

For account placement, see [hybrid provisioning](https://github.com/jacobe-us/hybrid-school-user-provisioning-template). For direct-IP queues, see [printer deployment](https://github.com/jacobe-us/gpo-printer-deploy-template).

## Placeholders

| Placeholder | Replace with |
| --- | --- |
| `<DOMAIN>` | NetBIOS domain name, e.g. `SCHOOL` |
| `<domain.fqdn>` | AD DNS domain, e.g. `school.local` |
| `<emaildomain>` | Google Workspace or M365 domain, e.g. `school.example` |
| `<OU-Root>` | Top OU for the school's objects |
| `<PrintServer>` | FQDN of the print server |
| `<FileServer>` | FQDN of the file server |
| `<MgmtSubnet>` | Subnet or IPs of IT / RMM management hosts |
| `<WSUSServer>` | WSUS URL, if WSUS is used |
| `<Workstation Admins>` | AD group allowed local admin on staff PCs |

## GPOs

One page per GPO, in [`gpos/`](gpos). Each page lists what to link it to, every setting and value, how to verify it, and what changed from the source review.

| GPO | Link to | What it does |
| --- | --- | --- |
| [Default-Domain-Policy](gpos/GPO-Default-Domain-Policy.md) | Domain root | Password, lockout and Kerberos policy; student FGPPs |
| [C-Sec-Workstation-Baseline](gpos/GPO-C-Sec-Workstation-Baseline.md) | Staff + shared computers | LSA protection, WDigest, LLMNR/NetBIOS, SMB signing, sign-in rules, screen lock, logon banner |
| [C-Sec-Admin-Tiering](gpos/GPO-C-Sec-Admin-Tiering.md) | Staff + shared computers | Keeps domain admins off workstations |
| [C-Sec-LAPS](gpos/GPO-C-Sec-LAPS.md) | Workstations + servers | Windows LAPS and local Administrators membership |
| [C-Sec-BitLocker](gpos/GPO-C-Sec-BitLocker.md) | Staff computers | Drive encryption with recovery keys in AD |
| [C-Sec-Defender-Firewall](gpos/GPO-C-Sec-Defender-Firewall.md) | Staff + shared computers | Firewall on, scoped management rules, Defender, ASR rules |
| [C-Sec-Audit-Logging](gpos/GPO-C-Sec-Audit-Logging.md) | Workstations + servers | Advanced audit policy, process and PowerShell logging, log sizes |
| [C-Prn-PointAndPrint](gpos/GPO-C-Prn-PointAndPrint.md) | Staff + shared computers | Safe Point and Print (PrintNightmare-safe) |
| [U-Prn-Staff-Printers](gpos/GPO-U-Prn-Staff-Printers.md) | Staff users | Printer deployment with item-level targeting |
| [C-Upd-Windows-Update](gpos/GPO-C-Upd-Windows-Update.md) | Staff + shared computers | Windows Update for Business or WSUS, rings and deadlines |
| [C-Cfg-Teacher-Experience](gpos/GPO-C-Cfg-Teacher-Experience.md) | Teacher computers | Power, Fast Startup, default apps, Windows 11 cleanup, telemetry |
| [C-Cfg-Startup-Processing](gpos/GPO-C-Cfg-Startup-Processing.md) | All workstations | Wait for network at startup so policies apply on first boot |
| [C-App-Browser-Policy](gpos/GPO-C-App-Browser-Policy.md) | Staff + shared computers | Chrome and Edge management |
| [U-Cfg-Staff-Drives-Shortcuts](gpos/GPO-U-Cfg-Staff-Drives-Shortcuts.md) | Staff users | Mapped drives and desktop shortcuts |
| [C-App-AppName-Template](gpos/GPO-C-App-AppName-Template.md) | Per app | Template for one-GPO-per-app software deployment |
| [C-Cfg-Hybrid-Join](gpos/GPO-C-Cfg-Hybrid-Join.md) | All workstations | Register domain computers in Entra ID |

## Supporting docs

- [OU design and naming](docs/ou-design-and-naming.md)
- [Deploy and verify](docs/deploy-and-verify.md)
- [Export GPO reports for comparison](scripts/Export-GPOReports.ps1)

## Licensing notes

Check the Windows build and edition on your pilot machines. For example, Microsoft lists the updates that affect [AppLocker enforcement](https://learn.microsoft.com/en-us/windows/security/application-security/application-control/app-control-for-business/applocker/requirements-to-use-applocker). For [Windows LAPS](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-overview), decide where the password will be backed up and who needs to retrieve it before you roll out the policy.

This baseline doesn't cover Intune enrollment or Conditional Access.

## What I left out

- **Student lockdown and lab policies.** Most students in this model are on Chromebooks. Add them if you run shared student Windows PCs.
- **Internet Explorer Maintenance and IE11 policies.** I left legacy browser configuration out of this baseline.
- **Copies of the Default Domain Policy or Default Domain Controllers Policy.** Edit those in place in each domain; never import them from another domain.

## Recommended tools

- [Microsoft Security Compliance Toolkit](https://www.microsoft.com/en-us/download/details.aspx?id=55319): Microsoft's security baselines and Policy Analyzer for comparing GPOs.
- [PingCastle](https://www.pingcastle.com/) or [Purple Knight](https://www.purple-knight.com/): AD security health scans.
- [CISA CSET](https://www.cisa.gov/downloading-and-installing-cset): free self-assessment against NIST CSF and CIS Controls.

## Why compare the policy IDs?

Say the report lists policies A and B, but the backup contains A twice. Both counts are two. Comparing the IDs catches the missing policy. That’s why the export checks both lists.

Run `Invoke-Pester ./tests` with Pester 5. The [inventory tests](tests/Inventory.Tests.ps1) use made-up IDs. A match still leaves two things to check in the lab. Can you restore the backup, and did the pilot PC apply the right settings?
