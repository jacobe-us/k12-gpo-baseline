# Policy rollout and validation

Use this sequence to isolate failures. It describes pilot order, not GPO link precedence. Record existing links, enforcement, inheritance, filtering and a baseline policy report before changing scope.

| Pilot stage | Dependency | Acceptance check |
|---|---|---|
| OU and scope | Named test user, computer and comparison device | Expected policies appear only in the intended scope |
| Recovery and administration | Confirmed recovery access and designated operators | Authorized operator can retrieve the required recovery material privately |
| Workstation settings | Baseline sign-in, network and application tests | Restart and sign in normally, then repeat the baseline tasks |
| Applications | [Startup processing](../gpos/GPO-C-Cfg-Startup-Processing.md) and package access | Product detected on first run and skipped on the next |
| User environment | Correct user OU or deliberate loopback design | Drives and [printers](../gpos/GPO-U-Prn-Staff-Printers.md) match the test user's role |

## Two application examples

Start with the [application template](../gpos/GPO-C-App-AppName-Template.md). These examples specify acceptance criteria for your own installers. Keep packages, keys and local configuration private.

| Decision | Office LTSC | Google Drive for desktop |
|---|---|---|
| Scope | Licensed staff workstations | Approved staff computers |
| Before installation | Inventory existing editions, architecture and add-ins | Check machine installation and existing user sessions |
| Detection | Match intended product and architecture, then assess version separately | Verify machine installation and approved version separately from user sign-in |
| Pilot | Open a document and check activation independently | Sign in with a test account and open a non-sensitive sample file |
| Stop condition | Unexpected product removal or add-in failure | Repeated installation or unsynced changes |
| Recovery | Restore the prior approved configuration and retest add-ins | Preserve unsynced files before reverting the deployment |

Record the detection decision, installer result, restart requirement and post-install check in the deployment log. Do not log keys or user content.

## If a policy appears to break sign-in

1. Pause expansion. Compare the pilot and control reports for applied and denied GPOs, inheritance and loopback. Match the user and computer contexts.
2. If the desktop is unavailable, use an approved recovery path. Revert only the new pilot assignment and verify the original sign-in path.
3. Compare Group Policy operational events with application and shell errors at the same timestamp. A change after an OU move is a lead, not proof of cause.
4. Reintroduce one change at a time on the isolated pilot. Record the smallest reproducible change and the reversal result.

[Deployment guide](deploy-and-verify.md) · [Overview](../README.md)
