# C-Prn-PointAndPrint

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Staff Computers, Shared Computers |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Any |
| **Replaces (source review)** | Point and Print Disable, Regedit - PrinterIUnRestrictInstall |

Lets users connect to printers on **your** print server without admin rights, while keeping Microsoft's PrintNightmare protections in place.

## Settings

The source domain **turned off** Point and Print restrictions and set `RestrictDriverInstallationToAdministrators = 0`, so any user could install printer drivers from anywhere. That is the PrintNightmare exposure (CVE-2021-34527). This configuration keeps driverless installs from **your** print server working, without opening that hole.

`Computer Configuration → Policies → Administrative Templates → Printers`

| Setting | Value |
| --- | --- |
| Package Point and print – Approved servers | Enabled → `<PrintServer>` (FQDN and short name) |
| Package Point and print – Only use Package Point and print | Enabled |
| Point and Print Restrictions | Enabled. Users can only point and print to these servers: `<PrintServer>`. When installing drivers for a new connection: **Show warning and elevation prompt**. When updating drivers for an existing connection: **Show warning and elevation prompt**. |
| Limits print driver installation to Administrators | Enabled (newer ADMX; same as `RestrictDriverInstallationToAdministrators = 1`) |
| Allow Print Spooler to accept client connections | Disabled (workstations aren't print servers) |

**How users still get printers without admin rights:** install **package-aware (Type 4 or v3 "package") drivers** on the print server. Clients then pull them down without an elevation prompt. If a model only has a non-package driver, pre-install it on workstations with your RMM, PDQ or a startup script (`pnputil /add-driver … /install`), and the connection will work.

## Verify

- As a standard user, connect to a printer on `<PrintServer>`: it installs with no prompt (package-aware driver).
- Try connecting to a printer shared from another PC: it should prompt for admin credentials or be blocked.
- `reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Printers\PointAndPrint" /v RestrictDriverInstallationToAdministrators` returns `0x1`.

## Changed from the source review

- The source turned Point and Print restrictions **off** and set `RestrictDriverInstallationToAdministrators = 0`. Both reversed.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
