# C-Sec-Defender-Firewall

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Staff Computers, Shared Computers |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Pro (ASR rules work on Pro through GPO; central reporting needs Defender for Endpoint) |
| **Replaces (source review)** | Cryptolocker Block, FirewallOff-PDQ, File and Print Sharing, WMI Firewall, firewall parts of WSUS-2019 |

Keeps the Windows firewall on everywhere, opens management ports only to IT hosts, and tightens Microsoft Defender with Attack Surface Reduction rules.

## Firewall profiles

`Computer Configuration → Policies → Windows Settings → Security Settings → Windows Defender Firewall with Advanced Security`

Right-click → **Properties**, for each of the Domain, Private and Public profiles:

| Setting | Value |
| --- | --- |
| Firewall state | On |
| Inbound connections | Block (default) |
| Outbound connections | Allow (default) |
| Logging → Log dropped packets | Yes |
| Logging → Size limit | 16384 KB |

## Management access, scoped

The source domain used the legacy *Windows Firewall: Allow inbound file and printer sharing exception*, *Allow ICMP exceptions* and *Allow inbound remote administration exception* settings, open to all addresses. Replace them with inbound rules **scoped to `<MgmtSubnet>`** (your RMM, PDQ, WSUS or IT hosts).

Under **Inbound Rules**, create from the predefined groups and, on each rule, set **Scope → Remote IP address → These IP addresses: `<MgmtSubnet>`**:

| Predefined rule group | Needed for |
| --- | --- |
| File and Printer Sharing (SMB-In) | PDQ Deploy, admin shares (`C$`) |
| File and Printer Sharing (Echo Request – ICMPv4-In) | Ping from IT tools |
| Windows Management Instrumentation (WMI) | RMM inventory, PDQ Inventory, remote PowerShell over WMI |
| Remote Event Log Management | Remote Event Viewer |
| Windows Remote Management (HTTP-In) | PowerShell remoting, if used |

Only add the groups your tools actually use.

## Microsoft Defender Antivirus

Skip this section if the school uses another antivirus. Defender goes passive and ASR rules don't apply.

`Admin Templates → Windows Components → Microsoft Defender Antivirus`

| Setting | Value |
| --- | --- |
| Turn off Microsoft Defender Antivirus | Disabled |
| Configure detection for potentially unwanted applications | Enabled → Block |
| MAPS → Join Microsoft MAPS | Enabled → Advanced MAPS |
| MAPS → Send file samples when further analysis is required | Send safe samples |
| MpEngine → Select cloud protection level | High blocking level |
| Real-time Protection → Turn on behavior monitoring | Enabled |
| Scan → Scan removable drives | Enabled |
| Microsoft Defender Exploit Guard → Network Protection → Prevent users and apps from accessing dangerous websites | Enabled → Block (Audit first) |
| Microsoft Defender Exploit Guard → Controlled Folder Access | Optional; audit mode first |

Tamper Protection can't be set by GPO. Turn it on locally or through the Defender portal.

## Attack Surface Reduction (ASR) rules

`… → Microsoft Defender Exploit Guard → Attack Surface Reduction → Configure Attack Surface Reduction rules` → Enabled → **Show**. Add each rule GUID with a value: `0` off, `1` block, `2` audit, `6` warn.

**Start every rule at `2` (audit)** for two weeks. Check events 1121/1122 in *Microsoft-Windows-Windows Defender/Operational*, then move to `1`.

| Rule | GUID |
| --- | --- |
| Block abuse of exploited vulnerable signed drivers | `56a863a9-875e-4185-98a7-b882c64b5ce5` |
| Block credential stealing from the Windows local security authority subsystem (lsass.exe) | `9e6c4e1f-7d60-472f-ba1a-a39ef669e4b2` |
| Block executable content from email client and webmail | `be9ba2d9-53ea-4cdc-84e5-9b1eeee46550` |
| Block all Office applications from creating child processes | `d4f940ab-401b-4efc-aadc-ad5f3c50688a` |
| Block Office applications from creating executable content | `3b576869-a4ec-4529-8536-b80a7769e899` |
| Block Office applications from injecting code into other processes | `75668c1f-73b5-4cf0-bb93-3ecf5cb7cc84` |
| Block JavaScript or VBScript from launching downloaded executable content | `d3e037e1-3eb8-44c8-a917-57927947596d` |
| Block execution of potentially obfuscated scripts | `5beb7efe-fd9a-4556-801d-275e5ffc04cc` |
| Block Win32 API calls from Office macros | `92e97fa1-2edf-4476-bdd6-9dd0b4dddc7b` |
| Block persistence through WMI event subscription | `e6db77e5-3df2-4cf1-b95a-636979351e5b` |
| Block untrusted and unsigned processes that run from USB | `b2b3f03d-6a65-4f7b-a9c7-1c7ef74a9ba4` |
| Use advanced protection against ransomware | `c1db55ab-c21a-4637-bb3f-a12568109d35` |

Leave *Block process creations originating from PSExec and WMI commands* **off**. It breaks most RMM and PDQ tools.

## Verify

- `Get-NetFirewallProfile | Select Name, Enabled, DefaultInboundAction` shows all three profiles on and Block.
- From a non-IT PC, `Test-NetConnection PILOT-PC -Port 445` should fail; from `<MgmtSubnet>` it should succeed.
- `Get-MpPreference | Select -Expand AttackSurfaceReductionRules_Ids` lists the rule GUIDs; `…_Actions` shows `2` (audit) during the pilot.

## Changed from the source review

- **"Cryptolocker Block" (Software Restriction Policies)** dropped. SRP is deprecated, and the source GPO was filtered to a single computer account, so it applied almost nowhere. ASR rules replace it.
- **FirewallOff-PDQ, File and Print Sharing and the WSUS-2019 firewall exceptions** replaced by scoped inbound rules.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
