# C-App-Browser-Policy

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Staff Computers, Shared Computers |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Any |
| **Replaces (source review)** | Intand Homepage, Intranet Sites, Proxy Config, Block Browser Toolbars (all IE-era) |

Manages Chrome and Edge the way the old Internet Explorer policies used to: school sign-in only, approved extensions only, Safe Browsing on.

## Google Chrome

Copy the [Chrome Enterprise ADMX templates](https://chromeenterprise.google/browser/download/) into the Central Store. Settings are under `Computer Configuration → Policies → Administrative Templates → Google → Google Chrome`.

| Policy | Value | Why |
| --- | --- | --- |
| Browser sign-in settings (`BrowserSignin`) | Force users to sign in to use the browser | Ties browsing to the school account |
| Restrict which Google accounts are allowed to be set as browser primary accounts (`RestrictSigninToPattern`) | `.*@<emaildomain>` | Blocks personal accounts |
| Safe Browsing protection level | Standard or Enhanced | |
| Configure extension installation blocklist | `*` | Block everything by default… |
| Configure extension installation allow list | IDs of approved extensions | …then allow what the school uses |
| Configure the list of force-installed apps and extensions | Content filter extension, password manager, etc. | |
| Allow users to opt in to Safe Browsing extended reporting | Disabled | |
| Enable saving passwords to the password manager | Per school policy | |
| Action on startup / URLs to open on startup | Open a list of URLs → staff portal | Replaces the old IE home page policy |

[Chrome Browser Cloud Management](https://support.google.com/chrome/a/answer/9116814) is free with Google Workspace and can set the same policies from the Admin console. Use either GPO or CBCM for each setting, not both.

## Deploying Chrome

Assign the **Chrome Enterprise 64-bit MSI** through `Computer Configuration → Policies → Software Settings → Software Installation`, or deploy it with your RMM. Chrome updates itself afterwards.

## Microsoft Edge

Edge is on every Windows PC even if staff use Chrome. Copy the Edge ADMX templates into the Central Store, then under `Administrative Templates → Microsoft Edge`:

| Policy | Value |
| --- | --- |
| Hide the First-run experience and splash screen | Enabled |
| Configure Microsoft Defender SmartScreen | Enabled |
| Configure Microsoft Defender SmartScreen to block potentially unwanted apps | Enabled |
| Allow importing of browser settings | Disabled |
| Startup boost | Disabled |

## Verify

- Open `chrome://policy` and `edge://policy` on the pilot: every setting shows with *Status: OK* and *Source: Platform*.

## Changed from the source review

- **IE home page, intranet zone and proxy policies** removed; Chrome and Edge policies replace them.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
