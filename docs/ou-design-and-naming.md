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

| GPO | Link to | Baseline page |
| --- | --- | --- |
| Default Domain Policy (edit in place) | Domain root | [01](../baseline/01-domain-account-policy.md) |
| `C-Sec-Workstation-Baseline` | Staff Computers, Shared Computers | [02](../baseline/02-workstation-security.md) |
| `C-Sec-Admin-Tiering` | Staff Computers, Shared Computers | [02](../baseline/02-workstation-security.md) |
| `C-Sec-LAPS` | Staff Computers, Shared Computers, Servers | [03](../baseline/03-local-admin-laps.md) |
| `C-Sec-BitLocker` | Staff Computers | [04](../baseline/04-bitlocker.md) |
| `C-Sec-Defender-Firewall` | Staff Computers, Shared Computers | [05](../baseline/05-defender-firewall.md) |
| `C-Sec-Audit-Logging` | Staff Computers, Shared Computers, Servers | [06](../baseline/06-audit-logging.md) |
| `C-Prn-PointAndPrint` | Staff Computers, Shared Computers | [07](../baseline/07-printing.md) |
| `U-Prn-Staff-Printers` | Staff (users) | [07](../baseline/07-printing.md) |
| `C-Upd-Windows-Update` | Staff Computers, Shared Computers | [08](../baseline/08-windows-update.md) |
| `C-Cfg-Teacher-Experience` | Teacher Computers | [09](../baseline/09-teacher-experience.md) |
| `C-Cfg-Startup-Processing` | Computers OU | [09](../baseline/09-teacher-experience.md) |
| `C-App-Browser-Policy` | Staff Computers, Shared Computers | [10](../baseline/10-browser-and-apps.md) |
| `U-Cfg-Staff-Drives-Shortcuts` | Staff (users) | [10](../baseline/10-browser-and-apps.md) |
| `C-Cfg-Hybrid-Join` | Computers OU | [11](../baseline/11-hybrid-join.md) |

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
