# C-Upd-Windows-Update

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Staff Computers, Shared Computers (make a Pilot and a Broad copy) |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Any |
| **Replaces (source review)** | WSUS, WSUS Connections, WSUS-2019 |

Pick **one** approach. Mixing WSUS policies with Windows Update for Business deferrals is the most common cause of machines that never update.

- **Option A: Windows Update for Business (WUfB).** No server needed; updates come from Microsoft and you control timing. Best fit for most small schools.
- **Option B: WSUS.** You approve each update on an on-site server.
- **Option C: RMM or PDQ patching.** Leave this GPO minimal (just prevent surprise restarts) and let the tool handle approvals.

Paths below are under `Computer Configuration → Policies → Administrative Templates → Windows Components → Windows Update`. Windows 11 ADMX groups them into *Manage end user experience*, *Manage updates offered from Windows Update* and *Manage updates offered from Windows Server Update Service*.

## Option A: Windows Update for Business

| Setting | Value |
| --- | --- |
| Configure Automatic Updates | Enabled → 4 (Auto download and schedule the install), every day, 12:00 (or "Automatic" maintenance) |
| Select when Quality Updates are received | Enabled → defer **3** days (pilot ring: 0) |
| Select when Preview Builds and Feature Updates are received | Enabled → General Availability Channel, defer **60** days |
| Specify deadlines for automatic updates and restarts | Quality: **3** days. Feature: **7** days. Grace period: **2** days. Don't auto-restart until end of grace period: checked. |
| Turn off auto-restart for updates during active hours | Enabled → 7:00 to 17:00 |
| Select the target Feature Update version | Optional: pin to a Windows version (e.g. `Windows 11`, `24H2`) until you've tested the next one |

### Rings

Make two copies of the GPO: `C-Upd-Pilot` (0-day deferral, linked to the Pilot Computers OU and IT machines) and `C-Upd-Broad` (3-day deferral, everyone else).

## Option B: WSUS

| Setting | Value |
| --- | --- |
| Specify intranet Microsoft update service location | Enabled → update service and statistics server: `<WSUSServer>` (e.g. `http://wsus.<domain.fqdn>:8530`) |
| Configure Automatic Updates | Enabled → 4, every day |
| Automatic Updates detection frequency | Enabled → 22 hours |
| Do not connect to any Windows Update Internet locations | Enabled |
| Enable client-side targeting | Enabled → target group name, e.g. `Staff-Broad` |
| Specify deadlines for automatic updates and restarts | As in Option A |

Leave every WUfB **deferral** setting **Not Configured** when using WSUS.

## Both options

| Setting | Value |
| --- | --- |
| Allow Automatic Updates immediate installation | Enabled (Defender definition updates install without waiting) |
| Remove access to "Pause updates" feature | Enabled |

## Verify

- *Settings → Windows Update → Advanced options → Configured update policies* lists the deferrals and deadlines.
- WSUS: the pilot shows up in the WSUS console under the right target group within a day.

## Changed from the source review

- The source had three overlapping WSUS GPOs (WSUS, WSUS Connections, WSUS-2019), one of which also opened firewall exceptions. Consolidated into one GPO; the firewall rules moved to [C-Sec-Defender-Firewall](GPO-C-Sec-Defender-Firewall.md) and are scoped.
- *No auto-restart with logged on users for scheduled automatic updates installations* replaced by deadlines plus active hours. The old setting can leave machines unpatched for weeks.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
