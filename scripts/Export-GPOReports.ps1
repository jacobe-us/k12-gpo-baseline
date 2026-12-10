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
      - Backup\          Backup-GPO output (can be imported elsewhere)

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

Import-Module GroupPolicy -ErrorAction Stop

$domain = (Get-ADDomain -ErrorAction SilentlyContinue).DNSRoot
if (-not $domain) { $domain = $env:USERDNSDOMAIN }
if (-not $SiteName) { $SiteName = $domain }

$stamp  = Get-Date -Format "yyyy-MM-dd"
$outDir = Join-Path $OutputRoot "$SiteName-$stamp"
$backup = Join-Path $outDir "Backup"
New-Item -ItemType Directory -Path $backup -Force | Out-Null

Write-Host "Exporting GPO reports for $domain to $outDir"

Get-GPOReport -All -ReportType Xml  -Path (Join-Path $outDir "AllGPOs.xml")
Get-GPOReport -All -ReportType Html -Path (Join-Path $outDir "AllGPOs.html")

# Summary list with links
[xml]$all = Get-Content (Join-Path $outDir "AllGPOs.xml") -Raw
$rows = foreach ($gpo in $all.report.GPO) {
    [pscustomobject]@{
        Name     = $gpo.Name
        Id       = $gpo.Identifier.Identifier.'#text'
        Created  = $gpo.CreatedTime
        Modified = $gpo.ModifiedTime
        Computer = $gpo.Computer.Enabled
        User     = $gpo.User.Enabled
        Links    = (@($gpo.LinksTo) | ForEach-Object { "$($_.SOMPath) [Enabled=$($_.Enabled)]" }) -join "; "
    }
}
$rows | Sort-Object Name | Export-Csv (Join-Path $outDir "GPO-List.csv") -NoTypeInformation

Backup-GPO -All -Path $backup | Out-Null

Write-Host ("Done. {0} GPOs exported." -f @($rows).Count)
