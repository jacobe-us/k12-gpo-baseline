# C-Cfg-Teacher-Experience

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Teacher Computers |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Pro (some cleanup settings need Enterprise / Education; noted inline) |
| **Replaces (source review)** | Teacher Power Policy, Disable FastStartup, DefaultAppSettings-Teachers, Disable Telemetry, Disable Cortania, Disable Game Bar, Force Lock Screen Image |

Day-to-day settings for teacher machines: power and sleep, Fast Startup off, default apps, Windows 11 clutter and diagnostic data.

## Fast Startup off

Fast Startup is a partial hibernate, so "shut down" doesn't really restart Windows and some policies and updates wait. Turn it off:

`Computer Configuration → Preferences → Windows Settings → Registry`

| Key | Value name | Type | Data |
| --- | --- | --- | --- |
| `HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power` | `HiberbootEnabled` | REG_DWORD | `0` |

## Power

`Computer Configuration → Preferences → Control Panel Settings → Power Options → New → Power Plan (At least Windows 7)`. Action Update, Balanced, set as active:

| Setting | Plugged in | On battery |
| --- | --- | --- |
| Turn off display after | 15 min | 10 min |
| Sleep after | 60 min | 20 min |
| Lid close action | Sleep | Sleep |
| Require a password on wakeup | Yes | Yes |

Also set `Admin Templates → System → Power Management → Sleep Settings → Require a password when a computer wakes (plugged in)` and `(on battery)` to **Enabled**.

Classroom desktops used for projection or display all day can get a separate plan with sleep off, but keep the screen lock from [C-Sec-Workstation-Baseline](GPO-C-Sec-Workstation-Baseline.md).

## Start menu and default apps

| Setting | Path | Value |
| --- | --- | --- |
| Set a default associations configuration file | Admin Templates → Windows Components → File Explorer | `\\<domain.fqdn>\NETLOGON\DefaultApps\AppAssoc.xml` (export one from a reference PC with `Dism /Online /Export-DefaultAppAssociations:AppAssoc.xml`) |
| Start layout | Admin Templates → Start Menu and Taskbar | Windows 10 only (`Start Layout` XML). Windows 11 ignores it; pin apps with the newer *Configure Start Pins* JSON policy where your ADMX has it, or with Intune. |

## Windows 11 cleanup

| Setting | Path | Value | Edition |
| --- | --- | --- | --- |
| Turn off Microsoft consumer experiences | Admin Templates → Windows Components → Cloud Content | Enabled | **Enterprise / Education only** (ignored on Pro) |
| Do not show Windows tips | Same | Enabled | Enterprise / Education |
| Turn off Spotlight collection on Desktop (User) | User Config → Admin Templates → Windows Components → Cloud Content | Enabled | Enterprise / Education |
| Allow widgets | Admin Templates → Windows Components → Widgets | Disabled | Pro+ |
| Allow Cortana | Admin Templates → Windows Components → Search | Disabled | Pro+ |
| Enables or disables Windows Game Recording and Broadcasting | Admin Templates → Windows Components → Windows Game Recording and Broadcasting | Disabled | Pro+ |
| Do not show feedback notifications | Admin Templates → Windows Components → Data Collection and Preview Builds | Enabled | Pro+ |

Copilot: Microsoft keeps changing how it is controlled (policy, then a Store app). Check current Microsoft guidance; in recent builds, removing or blocking the Copilot app is more reliable than the older *Turn off Windows Copilot* policy.

## Diagnostic data (telemetry)

`Admin Templates → Windows Components → Data Collection and Preview Builds → Allow Diagnostic Data`

| Edition | Lowest value |
| --- | --- |
| Pro | Send required diagnostic data |
| Enterprise / Education | Diagnostic data off |

## Lock screen image (optional)

`Admin Templates → Control Panel → Personalization → Force a specific default lock screen and logon image` → `C:\Windows\Web\Screen\<school>.jpg` (copy the file there with a Files preference first). Keeps a consistent, school-branded sign-in screen.

## Verify

- `powercfg /getactivescheme` shows the deployed plan; `powercfg /q` shows the timeouts.
- `reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v HiberbootEnabled` returns `0x0`.
- Close the lid, reopen: a password is required.

## Changed from the source review

- **"Require a password when a computer wakes" was Disabled** on teacher and lab power plans in the source. Changed to Enabled; a sleeping teacher laptop with no password exposes student data.
- **Disable Gadgets** dropped (gadgets no longer exist). **Cortana and Game Bar** moved here from student-only GPOs.
- **Start layout** noted as Windows 10 only.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
