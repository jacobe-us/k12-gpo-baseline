# C-Cfg-Startup-Processing

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Computers OU (all workstations) |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Any |
| **Replaces (source review)** | Disable Fast Logon Optimization, Verbose Startup Messages |

Makes software installs, drive maps and folder redirection apply on the **first** reboot instead of the second.

## Settings

| Setting | Path | Value |
| --- | --- | --- |
| Always wait for the network at computer startup and logon | Admin Templates → System → Logon | Enabled |
| Specify startup policy processing wait time | Admin Templates → System → Group Policy | Enabled → 30 seconds |
| Configure software Installation policy processing | Admin Templates → System → Group Policy | Enabled → Allow processing across a slow network connection |
| Display highly detailed status messages | Admin Templates → System | Optional; useful while troubleshooting |

## Verify

- After linking, an assigned MSI installs on the first restart (watch for *Installing managed software* at boot).

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
