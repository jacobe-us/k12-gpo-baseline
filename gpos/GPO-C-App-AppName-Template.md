# C-App-AppName-Template

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Staff Computers (or a group-filtered subset) |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Any |
| **Replaces (source review)** | Deploy AdobeReader, Deploy GoogleChrome, Deploy GoogleDrive4Desktop, OfficeSetup, PaperCutApp-Teachers, Splashtop, MXIE, ZAC, content filter agents |

Copy this page for each app you deploy with Group Policy, for example `C-App-AdobeReader`. One GPO per app means you can remove one without touching the others.

## Software deployment

GPO Software Installation only handles MSI packages and has no reporting. If you have an RMM or PDQ, deploy software there instead. If you do use GPO:

- Put MSIs on a share that **Domain Computers** can read: `\\<FileServer>\Software$`.
- Assign to **computers**, not users.
- Separate GPO per app (e.g. `C-App-AdobeReader`) so one can be removed without touching the others.

Common items from the source review:

| App | Keep? |
| --- | --- |
| Adobe Acrobat Reader | Yes, if PDFs open outside the browser |
| Google Drive for desktop | Yes, for Google Workspace schools (script or RMM; it isn't an MSI) |
| Microsoft 365 Apps / OneDrive settings | Only for M365 schools |
| PaperCut client | Only if the site uses PaperCut |
| Remote support agent (e.g. Splashtop) | Only if the MSP uses it |
| Phone system client (e.g. MXIE / ZAC) | Only for staff who need it; filter to that group |
| Content filter agent | Per your filter vendor |

## Verify

- After one restart, the app appears in *Settings → Apps → Installed apps* on the pilot. Event Viewer → Application, source *Application Management Group Policy*, logs success or failure.

## Changed from the source review

- The source's phone client GPO was filtered to a "shortcut exclusion" group, which looked wrong. Filter app GPOs to the group that actually needs the app.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
