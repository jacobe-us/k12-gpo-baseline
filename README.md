# K-12 GPO Baseline

A sanitized, vendor-neutral Group Policy baseline for small K-12 schools running Active Directory, usually alongside Microsoft Entra ID (hybrid) and Google Workspace or Microsoft 365.

It is written for a common setup: **staff and teachers on domain-joined Windows 10/11**, with students mostly on Chromebooks. It was built by reviewing a real school's GPOs, then keeping what held up, rewriting what was unsafe and adding what was missing. Every site-specific detail has been replaced with a placeholder.

> **This is a starting point, not a drop-in.** Read each page, change the placeholders, link to a pilot OU first, and check the result with `gpresult` before rolling out wider.

## Placeholders

| Placeholder | Replace with |
| --- | --- |
| `<DOMAIN>` | NetBIOS domain name, e.g. `SCHOOL` |
| `<domain.fqdn>` | AD DNS domain, e.g. `school.local` |
| `<emaildomain>` | Google Workspace or M365 domain, e.g. `school.org` |
| `<OU-Root>` | Top OU for the school's objects |
| `<PrintServer>` | FQDN of the print server |
| `<FileServer>` | FQDN of the file server |
| `<MgmtSubnet>` | Subnet or IPs of IT / RMM management hosts |
| `<WSUSServer>` | WSUS URL, if WSUS is used |
| `<Workstation Admins>` | AD group allowed local admin on staff PCs |

## Baseline

| # | Page | What it covers |
| --- | --- | --- |
| 01 | [Domain account policy](baseline/01-domain-account-policy.md) | Password and lockout policy, fine-grained policies for students |
| 02 | [Workstation security](baseline/02-workstation-security.md) | Credential hardening, LSA protection, legacy protocols, admin tiering, screen lock, logon banner |
| 03 | [Local admin and LAPS](baseline/03-local-admin-laps.md) | Windows LAPS, local Administrators membership |
| 04 | [BitLocker](baseline/04-bitlocker.md) | Encryption settings and recovery keys in AD |
| 05 | [Defender and firewall](baseline/05-defender-firewall.md) | Firewall profiles, scoped management rules, Defender, ASR rules |
| 06 | [Audit and logging](baseline/06-audit-logging.md) | Advanced audit policy, process and PowerShell logging, log sizes |
| 07 | [Printing](baseline/07-printing.md) | Safe Point and Print, printer deployment |
| 08 | [Windows Update](baseline/08-windows-update.md) | WSUS or Windows Update for Business |
| 09 | [Teacher experience](baseline/09-teacher-experience.md) | Power, startup processing, Fast Startup, Windows 11 cleanup, telemetry |
| 10 | [Browser and apps](baseline/10-browser-and-apps.md) | Chrome and Edge policy, software deployment, shortcuts, drive maps |
| 11 | [Hybrid join](baseline/11-hybrid-join.md) | Registering domain computers in Entra ID |

## Supporting docs

- [OU design and naming](docs/ou-design-and-naming.md)
- [Deploy and verify](docs/deploy-and-verify.md)
- [Export GPO reports for comparison](scripts/Export-GPOReports.ps1)

## Licensing notes

Almost everything here works on **Windows Pro** and the free Entra ID tier. Exceptions are noted on each page. The main ones:

- **Windows Enterprise or Education:** Credential Guard, AppLocker, "Turn off Microsoft consumer experiences" and diagnostic data fully off.
- **Paid Entra / Intune:** Conditional Access on device compliance and MDM enrollment. These are out of scope here.

## Not included on purpose

- **Student lockdown and lab policies.** Most students in this model are on Chromebooks. Add them if you run shared student Windows PCs.
- **Internet Explorer Maintenance and IE11 policies.** Windows 10/11 ignores them.
- **Copies of the Default Domain Policy or Default Domain Controllers Policy.** Edit those in place in each domain; never import them from another domain.

## Recommended tools

- [Microsoft Security Compliance Toolkit](https://www.microsoft.com/en-us/download/details.aspx?id=55319): Microsoft's security baselines and Policy Analyzer for comparing GPOs.
- [PingCastle](https://www.pingcastle.com/) or [Purple Knight](https://www.purple-knight.com/): AD security health scans.
- [CISA CSET](https://www.cisa.gov/downloading-and-installing-cset): free self-assessment against NIST CSF and CIS Controls.
