# C-Sec-LAPS

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Staff Computers, Shared Computers, Servers (not Domain Controllers) |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Any (Windows LAPS is built into Windows 10/11 and Server 2019+ with the April 2023 update or later) |
| **Replaces (source review)** | LAPS (legacy MSI + AdmPwd settings), Local Administrators (Restricted Groups) |

Each computer creates its own random local admin password, saves it to its AD computer object and rotates it on a schedule. You never set the password yourself. This GPO also controls who is in the local Administrators group.

## One-time setup

```powershell
# Run once per forest, as Schema Admin
Update-LapsADSchema

# Let computers write their own password, per OU
Set-LapsADComputerSelfPermission -Identity "OU=Computers,OU=<OU-Root>,DC=..."

# Let IT read passwords (default is Domain Admins only)
Set-LapsADReadPasswordPermission -Identity "OU=Computers,OU=<OU-Root>,DC=..." -AllowedPrincipals "<DOMAIN>\<Workstation Admins>"
```

## Windows LAPS settings

`Computer Configuration → Policies → Administrative Templates → System → LAPS`

| Setting | Value |
| --- | --- |
| Configure password backup directory | Enabled → **Active Directory** |
| Password Settings | Complexity: large + small letters + numbers + specials. Length: **14** (or more). Age: **30** days. |
| Name of administrator account to manage | Leave **Not Configured** to manage the built-in Administrator. Set a name if you use a custom local admin. |
| Post-authentication actions | Reset password and log off managed account; grace period 8 hours |
| Do not allow password expiration time longer than required by policy | Enabled |
| Enable password encryption | Enabled (needs domain functional level 2016) |

Newer builds also support passphrases (*Password Settings → Passphrase*), which are easier to type at the machine.

## Retrieving a password

```powershell
Get-LapsADPassword -Identity PC-NAME -AsPlainText
```

Or use the **LAPS** tab on the computer object in Active Directory Users and Computers.

## Moving from legacy LAPS

The source domain deployed the legacy **LAPS MSI** and its `AdmPwd` policies. Microsoft has deprecated it.

1. Deploy the Windows LAPS policy above to a pilot OU and check passwords appear on the LAPS tab.
2. Remove the legacy MSI assignment and the legacy `AdmPwd` settings from the old GPO.
3. Uninstall the legacy LAPS client from machines (via your RMM or a startup script).

## Local Administrators membership

Teachers should **not** be local admins.

Use Group Policy Preferences rather than Restricted Groups, which *replaces* the whole group membership:

`Computer Configuration → Preferences → Control Panel Settings → Local Users and Groups → New → Local Group`

| Field | Value |
| --- | --- |
| Action | Update |
| Group name | `Administrators (built-in)` |
| Delete all member users / groups | Leave unchecked at first. Check once you've confirmed nothing else needs to be in the group. |
| Members | Add `<DOMAIN>\<Workstation Admins>` |

`Domain Admins` stays in the local group by default, but with admin tiering ([C-Sec-Admin-Tiering](GPO-C-Sec-Admin-Tiering.md)) they can't sign in to workstations anyway.

## Verify

- On the pilot machine: `Invoke-LapsPolicyProcessing`, then check *Event Viewer → Applications and Services Logs → Microsoft → Windows → LAPS → Operational* for event 10020 (password updated).
- From an authorized admin PC, run `Get-LapsADPassword -Identity PC-NAME -ErrorAction Stop | Select-Object ComputerName, PasswordUpdateTime, ExpirationTimestamp, DecryptionStatus, @{Name='PasswordReturned';Expression={$null -ne $_.Password}}`. Check the computer, timestamps and whether a password came back. If the password is encrypted, check decryption status too. Keep passwords out of tickets and transcripts.
- `net localgroup Administrators` on the pilot shows `<DOMAIN>\<Workstation Admins>`.

## Changed from the source review

- **Legacy LAPS MSI → Windows LAPS.**
- **Restricted Groups → GPP Local Users and Groups (Update).**

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
