# C-Cfg-Hybrid-Join

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Computers OU (or a pilot OU first) |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Free Entra ID tier |
| **Replaces (source review)** | Nothing (new) |

Hybrid Microsoft Entra join registers domain-joined computers in Entra ID. Users get single sign-on to Microsoft 365, and Conditional Access can recognise the device later if you buy those licenses.

Skip this page if the school uses Google Workspace only and has no Microsoft 365 tenant.

## Prerequisites

1. **Microsoft Entra Connect** (or Cloud Sync) is syncing users **and the computer OUs** you want to join.
2. Hybrid join is configured in Entra Connect (*Configure device options → Configure Hybrid Microsoft Entra join*). This creates the **Service Connection Point (SCP)** in AD, which tells computers which tenant to join.
3. Computers can reach `https://enterpriseregistration.windows.net`, `https://login.microsoftonline.com` and `https://device.login.microsoftonline.com` (allow them through the content filter or proxy without TLS inspection).

## Setting

`Computer Configuration → Policies → Administrative Templates → Windows Components → Device Registration`

| Setting | Value |
| --- | --- |
| Register domain joined computers as devices | Enabled |

## Controlled rollout (targeted SCP)

To pilot without publishing the SCP domain-wide, skip the SCP in Entra Connect and push it by registry to pilot machines only:

`Computer Configuration → Preferences → Windows Settings → Registry`, key `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\CDJ\AAD`:

| Value name | Type | Data |
| --- | --- | --- |
| `TenantId` | REG_SZ | `<your tenant ID>` |
| `TenantName` | REG_SZ | `<yourtenant>.onmicrosoft.com` or a verified domain |

Remove these once the SCP is published for everyone.

## Not covered

Intune auto-enrollment (*Enable automatic MDM enrollment using default Microsoft Entra credentials*) needs Intune licenses. Add it later if the school moves to co-management.

## Verify

On a pilot machine, after a reboot and a user sign-in:

```cmd
dsregcmd /status
```

Look for `DomainJoined : YES` and `AzureAdJoined : YES`. In the Entra admin center, the device appears under **Devices → All devices** with join type *Microsoft Entra hybrid joined*.

If it's stuck at `AzureAdJoined : NO`, check *Event Viewer → Applications and Services Logs → Microsoft → Windows → User Device Registration → Admin*, and confirm the computer's OU is in Entra Connect's sync scope.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
