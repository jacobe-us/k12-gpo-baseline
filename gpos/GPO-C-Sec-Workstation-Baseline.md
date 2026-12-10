# C-Sec-Workstation-Baseline

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Staff Computers, Shared Computers |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Pro (Credential Guard: Enterprise / Education) |
| **Replaces (source review)** | AUP Notification, Disable Guest Account, Login Security Settings |

Core hardening for every staff workstation: protects cached credentials, turns off legacy protocols attackers abuse, and sets sign-in, screen lock and logon banner rules.

## Credential protection

| Setting | Path | Value |
| --- | --- | --- |
| Configure LSASS to run as a protected process | Admin Templates → System → Local Security Authority | **Enabled without UEFI Lock** while piloting; switch to *with UEFI Lock* once stable. Needs the Windows 11 22H2+ ADMX. |
| (Older ADMX alternative) | Preferences → Windows Settings → Registry: `HKLM\SYSTEM\CurrentControlSet\Control\Lsa`, `RunAsPPL` (DWORD) | `2` = without UEFI lock, `1` = with UEFI lock |
| Turn off WDigest credential caching | Preferences → Registry: `HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\WDigest`, `UseLogonCredential` (DWORD) | `0` |
| Credential Guard | Admin Templates → System → Device Guard → Turn On Virtualization Based Security | Enabled, Credential Guard *Enabled with UEFI lock*. **Enterprise or Education only.** |

LSA protection blocks drivers and plug-ins that aren't signed. Check your AV, RMM and remote-support agents on the pilot machines. Event ID 3033/3063 in *Microsoft-Windows-CodeIntegrity/Operational* shows what would be blocked.

## Legacy name resolution and protocols

| Setting | Path | Value |
| --- | --- | --- |
| Turn off multicast name resolution (LLMNR) | Admin Templates → Network → DNS Client | Enabled |
| Configure NetBIOS settings | Admin Templates → Network → DNS Client | Disable NetBIOS name resolution (newer ADMX). Otherwise turn off NetBIOS over TCP/IP with DHCP option 001. |
| Microsoft network client: Digitally sign communications (always) | Security Settings → Local Policies → Security Options | Enabled |
| Microsoft network server: Digitally sign communications (always) | Security Options | Enabled |
| Network security: LAN Manager authentication level | Security Options | Send NTLMv2 response only. Refuse LM & NTLM |
| Network security: Do not store LAN Manager hash value on next password change | Security Options | Enabled |
| SMBv1 | Confirm it's removed: `Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol` | Disabled / not installed |

Before enforcing SMB signing, make sure copiers that scan to a share support SMB2/3 with signing.

## Accounts and sign-in

`Security Settings → Local Policies → Security Options`, unless noted

| Setting | Value |
| --- | --- |
| Accounts: Guest account status | Disabled |
| Accounts: Limit local account use of blank passwords to console logon only | Enabled |
| Interactive logon: Do not require CTRL+ALT+DEL | Disabled (so Ctrl+Alt+Del is required) |
| Interactive logon: Machine inactivity limit | 900 seconds (15 min screen lock) |
| Interactive logon: Don't display last signed-in | Optional; Enabled on shared computers |
| Sign-in and lock last interactive user automatically after a restart (Admin Templates → Windows Components → Windows Logon Options) | Disabled |
| User Account Control: all settings | Leave at defaults (Enabled) |

## Logon banner (acceptable use)

| Setting | Value |
| --- | --- |
| Interactive logon: Message title for users attempting to log on | `<School name> Acceptable Use` |
| Interactive logon: Message text for users attempting to log on | Short AUP notice approved by the school, e.g. "This computer is for authorized school use. Activity may be monitored. Protect student information." |

Use these Security Options rather than writing `legalnoticecaption` / `legalnoticetext` with registry preferences.

## Remote Desktop

If staff PCs don't need inbound RDP: Admin Templates → Windows Components → Remote Desktop Services → Remote Desktop Session Host → Connections → *Allow users to connect remotely by using Remote Desktop Services* = **Disabled**. Use your remote-support tool instead.

## Verify

- LSA protection: Event Viewer → System, event 12 from *Wininit* says LSASS started as a protected process.
- WDigest: `reg query HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\WDigest /v UseLogonCredential` returns `0x0`.
- LLMNR: `reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient" /v EnableMulticast` returns `0x0`.
- Screen lock: leave a pilot machine idle for 15 minutes; it should lock.

## Changed from the source review

- **Logon banner** moved from registry preferences to Security Options.
- **LSA protection, WDigest, LLMNR/NetBIOS, SMB signing on workstations and screen lock** are new; the source had none of them.
- **Run dialog lock:** the source blocked Win+R for *all* staff. Dropped for teachers.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
