# OU design and naming

## Suggested OU layout

Keep computers and users in separate OUs, so computer policies and user policies can be linked independently.

```
<domain.fqdn>
└── <OU-Root>
    ├── Computers
    │   ├── Staff Computers
    │   │   ├── Teacher Computers
    │   │   └── Office Computers
    │   ├── Shared Computers          (library, testing stations, if any)
    │   ├── Pilot Computers           (link new GPOs here first)
    │   └── Servers
    ├── Users
    │   ├── Staff
    │   ├── Students                  (if students exist in AD for Google or Wi-Fi sync)
    │   └── Service Accounts
    ├── Groups
    └── Admin
        ├── Tier 0 Admins             (domain admins, DC admins)
        └── Workstation Admins
```

Leave the default `Computers` and `Users` containers empty. New machines can be redirected with `redircmp` and new users with `redirusr`.

## GPO naming

Use a prefix that says what the GPO targets and what it does, so the list in GPMC sorts sensibly:

| Prefix | Meaning | Example |
| --- | --- | --- |
| `C-` | Computer settings only | `C-Sec-Workstation-Baseline` |
| `U-` | User settings only | `U-Staff-Drive-Maps` |
| `CU-` | Both (avoid where possible) | `CU-Teacher-Experience` |

Second part: `Sec` (security), `App` (software), `Cfg` (configuration), `Prn` (printing), `Upd` (updates).

In each GPO, **disable the half you don't use** (GPO Status → *User configuration settings disabled* or *Computer configuration settings disabled*). It speeds up processing and makes intent obvious.

## Suggested GPO set

| GPO | Link to | Page |
| --- | --- | --- |
| Default Domain Policy (edit in place) | Domain root | [GPO-Default-Domain-Policy.md](../gpos/GPO-Default-Domain-Policy.md) |
| `C-Sec-Workstation-Baseline` | Staff Computers, Shared Computers | [GPO-C-Sec-Workstation-Baseline.md](../gpos/GPO-C-Sec-Workstation-Baseline.md) |
| `C-Sec-Admin-Tiering` | Staff Computers, Shared Computers | [GPO-C-Sec-Admin-Tiering.md](../gpos/GPO-C-Sec-Admin-Tiering.md) |
| `C-Sec-LAPS` | Staff Computers, Shared Computers, Servers | [GPO-C-Sec-LAPS.md](../gpos/GPO-C-Sec-LAPS.md) |
| `C-Sec-BitLocker` | Staff Computers | [GPO-C-Sec-BitLocker.md](../gpos/GPO-C-Sec-BitLocker.md) |
| `C-Sec-Defender-Firewall` | Staff Computers, Shared Computers | [GPO-C-Sec-Defender-Firewall.md](../gpos/GPO-C-Sec-Defender-Firewall.md) |
| `C-Sec-Audit-Logging` | Staff Computers, Shared Computers, Servers | [GPO-C-Sec-Audit-Logging.md](../gpos/GPO-C-Sec-Audit-Logging.md) |
| `C-Prn-PointAndPrint` | Staff Computers, Shared Computers | [GPO-C-Prn-PointAndPrint.md](../gpos/GPO-C-Prn-PointAndPrint.md) |
| `U-Prn-Staff-Printers` | Staff (users) | [GPO-U-Prn-Staff-Printers.md](../gpos/GPO-U-Prn-Staff-Printers.md) |
| `C-Upd-Windows-Update` | Staff Computers, Shared Computers | [GPO-C-Upd-Windows-Update.md](../gpos/GPO-C-Upd-Windows-Update.md) |
| `C-Cfg-Teacher-Experience` | Teacher Computers | [GPO-C-Cfg-Teacher-Experience.md](../gpos/GPO-C-Cfg-Teacher-Experience.md) |
| `C-Cfg-Startup-Processing` | Computers OU | [GPO-C-Cfg-Startup-Processing.md](../gpos/GPO-C-Cfg-Startup-Processing.md) |
| `C-App-Browser-Policy` | Staff Computers, Shared Computers | [GPO-C-App-Browser-Policy.md](../gpos/GPO-C-App-Browser-Policy.md) |
| `U-Cfg-Staff-Drives-Shortcuts` | Staff (users) | [GPO-U-Cfg-Staff-Drives-Shortcuts.md](../gpos/GPO-U-Cfg-Staff-Drives-Shortcuts.md) |
| `C-App-<AppName>` (one per app) | Staff Computers or a group | [GPO-C-App-AppName-Template.md](../gpos/GPO-C-App-AppName-Template.md) |
| `C-Cfg-Hybrid-Join` | Computers OU | [GPO-C-Cfg-Hybrid-Join.md](../gpos/GPO-C-Cfg-Hybrid-Join.md) |

## Security filtering

- Prefer **linking to the right OU** over security filtering.
- When you do filter by group, **don't just remove Authenticated Users**. Since MS16-072, computers read user GPOs in their own context. Either keep `Authenticated Users` with **Read** only (no Apply), or add `Domain Computers` with Read.
- Use **item-level targeting** inside Group Policy Preferences (printers, drive maps, shortcuts) instead of making one GPO per group.

## Central Store

Create a Central Store so everyone edits with the same ADMX templates:

```
\\<domain.fqdn>\SYSVOL\<domain.fqdn>\Policies\PolicyDefinitions
```

Copy in the latest Windows 11 ADMX files, plus Chrome, Edge, Office and LAPS templates if they aren't already included. Update it when new Windows versions ship.
