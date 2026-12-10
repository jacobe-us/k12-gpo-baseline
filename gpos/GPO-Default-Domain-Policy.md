# Default-Domain-Policy

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Domain root (edit the existing GPO in place) |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Any |
| **Replaces (source review)** | Default Domain Policy (weak values), Password Policy - Default, Password Policy's |

Domain account passwords are controlled **only** by the GPO linked at the domain root or by Fine-Grained Password Policies. A password policy linked to an OU only affects *local* accounts on the computers in that OU. Never import this GPO from another domain; change the values in place.

## Password policy

`Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies → Password Policy`

| Setting | Baseline | Notes |
| --- | --- | --- |
| Enforce password history | 24 | |
| Maximum password age | 365 days | Use 0 (never) only if MFA covers staff sign-in to email and the SIS. NIST no longer recommends forced periodic changes. |
| Minimum password age | 1 day | Stops people cycling through history. |
| Minimum password length | 14 | If 14 is too big a jump, start at 12. Set *Relax minimum password length limits* = Enabled to allow above 14. |
| Password must meet complexity requirements | Enabled | |
| Store passwords using reversible encryption | Disabled | |

## Account lockout policy

`… → Account Policies → Account Lockout Policy`

| Setting | Baseline |
| --- | --- |
| Account lockout threshold | 10 invalid attempts |
| Account lockout duration | 15 minutes |
| Reset account lockout counter after | 15 minutes |

A threshold of 5 is common too, but locks out teachers whose phones keep retrying an old password.

## Kerberos policy

Leave the defaults (10-hour tickets, 7-day renewal, 5-minute clock skew).

## Students: Fine-Grained Password Policy

If students exist in AD (for Google Workspace sync, Wi-Fi or printing), give them their own policy instead of weakening the domain one:

```powershell
New-ADFineGrainedPasswordPolicy -Name "FGPP-Students" -Precedence 20 `
  -MinPasswordLength 8 -ComplexityEnabled $false -PasswordHistoryCount 0 `
  -MaxPasswordAge "0" -MinPasswordAge "0" `
  -LockoutThreshold 0 -ReversibleEncryptionEnabled $false

Add-ADFineGrainedPasswordPolicySubject -Identity "FGPP-Students" -Subjects "Students-All"
```

- Apply FGPPs to **global security groups**, not OUs.
- Younger grades often need shorter, simpler passwords. Make a separate FGPP (for example K-2) rather than lowering the 3-8 policy.
- An FGPP for IT or admin accounts with a longer minimum (16+) is also good practice.

Check which policy actually applies to an account:

```powershell
Get-ADUserResultantPasswordPolicy -Identity jsmith
```

## Verify

On a domain controller: `Get-ADDefaultDomainPasswordPolicy` shows the domain values. For a user: `Get-ADUserResultantPasswordPolicy -Identity jsmith` shows which FGPP (if any) wins.

## Changed from the source review

- The source domain had a 4-character minimum, no complexity and no history. Replaced with the values above.
- A K-3 GPO allowing 3-character passwords that never expire was linked nowhere. If young students need it, use an FGPP instead.

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
