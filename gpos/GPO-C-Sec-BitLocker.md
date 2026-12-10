# C-Sec-BitLocker

| | |
| --- | --- |
| **Type** | Computer |
| **Link to** | Staff Computers (laptops especially) |
| **GPO status** | User configuration settings disabled |
| **Licensing** | Pro or higher, TPM 2.0 |
| **Replaces (source review)** | Nothing (new) |

Teacher laptops hold gradebooks, IEPs and other student records. Encrypting them is one of the cheapest ways to reduce FERPA risk if a laptop is lost or stolen.

## Settings

`Computer Configuration → Policies → Administrative Templates → Windows Components → BitLocker Drive Encryption`

| Setting | Location | Value |
| --- | --- | --- |
| Choose drive encryption method and cipher strength (Windows 10 [Version 1511] and later) | BitLocker Drive Encryption | Enabled. OS drives: **XTS-AES 128-bit** (or 256). Fixed drives: XTS-AES 128-bit. Removable: AES-CBC 128-bit. |
| Require additional authentication at startup | Operating System Drives | Enabled. Allow BitLocker without a compatible TPM: **unchecked**. Configure TPM startup: **Allow TPM**. TPM + PIN: Do not allow (unless your school wants PINs). |
| Choose how BitLocker-protected operating system drives can be recovered | Operating System Drives | Enabled. Save to AD DS: **checked**, store recovery passwords and key packages. **Do not enable BitLocker until recovery information is stored to AD DS: checked.** |
| Choose how BitLocker-protected fixed drives can be recovered | Fixed Data Drives | Same as above |

## Turning it on

GPO configures BitLocker but does **not** turn it on. Use your RMM, a startup script or a one-time scheduled task:

```powershell
$mount = "C:"
if ((Get-BitLockerVolume -MountPoint $mount).ProtectionStatus -eq 'Off') {
    # Add a recovery password first and back it up to AD, then encrypt with the TPM
    Add-BitLockerKeyProtector -MountPoint $mount -RecoveryPasswordProtector
    $kp = (Get-BitLockerVolume -MountPoint $mount).KeyProtector | Where-Object KeyProtectorType -eq 'RecoveryPassword'
    Backup-BitLockerKeyProtector -MountPoint $mount -KeyProtectorId $kp[0].KeyProtectorId
    Enable-BitLocker -MountPoint $mount -EncryptionMethod XtsAes128 -UsedSpaceOnly -TpmProtector
}
```

## Viewing recovery keys

Install the **BitLocker Recovery Password Viewer** feature (part of RSAT). A **BitLocker Recovery** tab then appears on computer objects in AD Users and Computers. You can also search by key ID: right-click the domain → *Find BitLocker Recovery Password*.

## Before rollout

- Confirm TPM 2.0 is present and enabled in firmware (`Get-Tpm`).
- Suspend BitLocker before BIOS/firmware updates (`Suspend-BitLocker -MountPoint C: -RebootCount 1`), or the machine will ask for its recovery key.
- Test recovering one pilot machine end to end before encrypting the fleet.

## Verify

- `manage-bde -status C:` shows *Protection On* and *XTS-AES 128*.
- The computer object in AD Users and Computers has a **BitLocker Recovery** tab with a matching key ID (`manage-bde -protectors -get C:`).

---

Back to [README](../README.md) · [Deploy and verify](../docs/deploy-and-verify.md)
