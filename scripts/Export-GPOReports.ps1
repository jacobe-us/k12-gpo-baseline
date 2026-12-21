<#
.SYNOPSIS
    Exports every GPO in the current domain to XML and HTML reports, plus a backup,
    so sites can be compared side by side.

.DESCRIPTION
    Run on a domain-joined machine with RSAT Group Policy Management tools.
    Creates a dated folder containing:
      - AllGPOs.xml      one XML report with every GPO (best for comparisons)
      - AllGPOs.html     one readable HTML report
      - GPO-List.csv     name, ID, status, created/modified dates and links
      - Export.log and Backup-Manifest.csv for troubleshooting and reconciliation
      - Backup\          Backup-GPO output (can be imported elsewhere)
    A folder that still holds EXPORT-INCOMPLETE.txt stopped partway. Don't use it.

    The reports contain domain names, OU paths, group names and server names.
    Sanitize them before sharing outside your organization.

.PARAMETER OutputRoot
    Folder to write the export to. Defaults to C:\GPOExports.

.PARAMETER SiteName
    Short label for the site, used in the folder name. Defaults to the domain name.

.EXAMPLE
    .\Export-GPOReports.ps1 -SiteName "SchoolA"
#>
[CmdletBinding()]
param(
    [string]$OutputRoot = "C:\GPOExports",
    [string]$SiteName
)

$ErrorActionPreference = 'Stop'

function Test-ExportInventory {
    param([string[]]$ReportIds, [string[]]$BackupIds)
    if (!$ReportIds.Count -or $ReportIds.Count -ne $BackupIds.Count) { return $false }
    $expected = @($ReportIds | ForEach-Object { ([guid]$_).ToString() } | Sort-Object -Unique)
    $actual = @($BackupIds | ForEach-Object { ([guid]$_).ToString() } | Sort-Object -Unique)
    if ($expected.Count -ne $ReportIds.Count -or $actual.Count -ne $BackupIds.Count) { return $false }
    return ($expected -join ',') -eq ($actual -join ',')
}

Import-Module GroupPolicy -ErrorAction Stop
$domain = $env:USERDNSDOMAIN
if (Get-Command Get-ADDomain -ErrorAction SilentlyContinue) {
    $domain = (Get-ADDomain -ErrorAction Stop).DNSRoot
}
if (!$domain) { throw 'Unable to determine domain. Check the domain session or install the AD module.' }
if (!$SiteName) { $SiteName = $domain }
if ($SiteName.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0) { throw 'Invalid site label.' }
$stamp = Get-Date -Format 'yyyy-MM-dd-HHmmss-fff'
$outDir = Join-Path $OutputRoot "$SiteName-$stamp"
New-Item -ItemType Directory -Path $outDir -ErrorAction Stop | Out-Null
$backup = Join-Path $outDir "Backup"
# Removed only after every check passes, so a stopped export stays labeled.
$incomplete = Join-Path $outDir 'EXPORT-INCOMPLETE.txt'
Set-Content -LiteralPath $incomplete -Value 'This export did not finish. See Export.log. Do not use it for comparison or restore.' -ErrorAction Stop
Start-Transcript -Path (Join-Path $outDir 'Export.log') -ErrorAction Stop | Out-Null
try {
    New-Item -ItemType Directory -Path $backup | Out-Null

    Write-Host "Exporting GPO reports for $domain to $outDir"

    Get-GPOReport -Domain $domain -All -ReportType Xml  -Path (Join-Path $outDir "AllGPOs.xml")
    Get-GPOReport -Domain $domain -All -ReportType Html -Path (Join-Path $outDir "AllGPOs.html")

    # Summary list with links
    [xml]$all = Get-Content (Join-Path $outDir "AllGPOs.xml") -Raw
    $rows = foreach ($gpo in $all.SelectNodes("/*/*[local-name()='GPO']")) {
        [pscustomobject]@{
            Name     = $gpo.Name
            Id       = $gpo.SelectSingleNode("./*[local-name()='Identifier']/*[local-name()='Identifier']").InnerText
            Created  = $gpo.CreatedTime
            Modified = $gpo.ModifiedTime
            Computer = $gpo.Computer.Enabled
            User     = $gpo.User.Enabled
            Links    = (@($gpo.LinksTo) | ForEach-Object { "$($_.SOMPath) [Enabled=$($_.Enabled)]" }) -join "; "
        }
    }
    $rows | Sort-Object Name | Export-Csv (Join-Path $outDir "GPO-List.csv") -NoTypeInformation

    $backups = @(Backup-GPO -Domain $domain -All -Path $backup)
    $backups | Select-Object GpoId,Id,DisplayName,CreationTime | Export-Csv (Join-Path $outDir 'Backup-Manifest.csv') -NoTypeInformation
    if (!(Test-ExportInventory -ReportIds @($rows | ForEach-Object { $_.Id }) -BackupIds @($backups.GpoId))) {
        throw 'Backup inventory differs from the XML report. Review the partial export and retry.'
    }

    Remove-Item -LiteralPath $incomplete -ErrorAction Stop
    Write-Host ("Done. {0} GPOs exported." -f @($rows).Count)
} finally {
    Stop-Transcript | Out-Null
}
