# U-Prn-Staff-Printers

| | |
| --- | --- |
| **Type** | User |
| **Link to** | Staff (user OU) |
| **GPO status** | Computer configuration settings disabled |
| **Licensing** | Any |
| **Replaces (source review)** | Default Printers, General Printer Deployment, Resource Room Printer, Deploy Resource Room Printer, Printer Browse Policy |

One GPO deploys every staff printer, using item-level targeting so each person only gets the printers for their room or group.

## Deploying printers

Use **one** user GPO with Group Policy Preferences and item-level targeting, instead of one GPO per printer or group:

`User Configuration → Preferences → Control Panel Settings → Printers → New → Shared Printer`

| Field | Value |
| --- | --- |
| Action | Update |
| Share path | `\\<PrintServer>\<PrinterShare>` |
| Set this printer as the default printer | Only for the main staff printer |
| Common → Item-level targeting | Security group (e.g. `Prn-Staff-Room101`) or OU |
| Common → Run in logged-on user's security context | Checked |

If you use PaperCut or another follow-me queue, deploy the single follow-me queue to all staff and skip per-room printers.

## Other source policies

| Source GPO | Decision |
| --- | --- |
| *Regedit – PrinterIUnRestrictInstall* | **Do not carry over.** It undoes Microsoft's PrintNightmare fix. |
| *Printer Browse Policy* (browse the network to find printers) | Optional. Usually not needed with deployed printers. |
| *Default Printers* / *General Printer Deployment* / *Resource Room Printer* | Combine into `U-Prn-Staff-Printers` with item-level targeting. |
| *PaperCut client* | Deploy only if the site uses PaperCut; see [C-App-AppName-Template](GPO-C-App-AppName-Template.md). |

## Verify

- Sign in as a pilot user in each printer group and check *Settings → Bluetooth & devices → Printers & scanners* shows the right printers and default.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
