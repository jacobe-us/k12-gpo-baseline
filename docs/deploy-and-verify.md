# Deploy and verify

Use the same process for every GPO in this baseline.

## 1. Back up first

```powershell
Backup-GPO -All -Path "C:\GPOBackups\$(Get-Date -Format yyyy-MM-dd)"
Get-GPOReport -All -ReportType Html -Path "C:\GPOBackups\AllGPOs-$(Get-Date -Format yyyy-MM-dd).html"
```

## 2. Build it unlinked

1. In GPMC, create the GPO under **Group Policy Objects** (not on an OU, so it isn't linked yet).
2. Configure it from its GPO page, replacing every placeholder.
3. Disable the unused half (Computer or User configuration).
4. Add a description: what it does, who owns it and the date.

## 3. Pilot

1. Link it to the **Pilot Computers** OU (or a pilot user OU).
2. On a pilot machine:

   ```powershell
   gpupdate /force
   gpresult /scope computer /r      # GPO listed under Applied Group Policy Objects?
   gpresult /h C:\Temp\GPResult.html
   ```

3. Check the actual effect: the setting in the app, the registry value, the event log, or `rsop.msc`.
4. Have a teacher use the machine for a normal day: sign in, print, project, run their usual apps.

## 4. Roll out

1. Link to one production OU at a time.
2. Watch the helpdesk queue for a day or two before the next OU.
3. Record what you did: GPO, OU, date, pilot result.

## 5. Roll back

- Fastest: **disable the link** (right-click the link → uncheck *Link Enabled*). The GPO stays intact.
- Some settings "tattoo" the registry and stay after the GPO is removed (mostly Group Policy Preferences set to *Update* or *Replace*). Before removing those, set the preference item to *Remove this item when it is no longer applied* or push the opposite value.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| GPO not in `gpresult` | Link enabled? Correct OU? Security filtering (see MS16-072 note)? WMI filter? |
| GPO applied but setting not in effect | Another GPO winning? Run `gpresult /h` and look at **Winning GPO**. Edition limits (Pro vs Education)? |
| Software install or drive maps only work on second boot | Apply *Always wait for the network at computer startup and logon* ([C-Cfg-Startup-Processing](../gpos/GPO-C-Cfg-Startup-Processing.md)). |
| Slow logons | Event Viewer → Applications and Services → Microsoft → Windows → GroupPolicy → Operational. |
