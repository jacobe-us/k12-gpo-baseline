BeforeAll {
    # Import only named function bodies. Never run deployment entry points.
    $source = Join-Path $PSScriptRoot '../scripts/Export-GPOReports.ps1'
    $tokens = $null
    $errors = $null
    $ast = [Management.Automation.Language.Parser]::ParseFile($source, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { throw $errors[0].Message }
    foreach ($name in @('Test-ExportInventory')) {
        $fn = $ast.Find({ param($node)
            $node -is [Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq $name
        }, $true)
        if (!$fn) { throw "Missing function $name" }
        . ([scriptblock]::Create($fn.Extent.Text))
    }
}

Describe 'Report and backup reconciliation' {
    BeforeAll {
        $a = '00000000-0000-0000-0000-000000000001'
        $b = '00000000-0000-0000-0000-000000000002'
    }
    It 'allows reordered and brace-wrapped identifiers' {
        Test-ExportInventory @($a,$b) @($b,"{$a}") | Should -BeTrue
    }
    It 'rejects missing, duplicate and substituted policies' {
        Test-ExportInventory @($a,$b) @($a) | Should -BeFalse
        Test-ExportInventory @($a,$b) @($a,$a) | Should -BeFalse
        Test-ExportInventory @($a) @($b) | Should -BeFalse
        Test-ExportInventory @() @() | Should -BeFalse
    }
    It 'rejects a duplicate in the source even when the backup matches' {
        Test-ExportInventory @($a,$a) @($a,$a) | Should -BeFalse
    }
    It 'stops on a malformed identifier' {
        { Test-ExportInventory @('bad-id') @($a) } | Should -Throw
    }
}

Describe 'Export folder state' {
    BeforeAll {
        # Stand-ins for the RSAT commands so the script runs without a domain.
        function Get-GPOReport { param($Domain, [switch]$All, $ReportType, $Path) }
        function Backup-GPO { param($Domain, [switch]$All, $Path) }
        function Get-ADDomain {}
        $script:export = Join-Path $PSScriptRoot '../scripts/Export-GPOReports.ps1'
    }
    BeforeEach {
        Mock Import-Module {}
        Mock Start-Transcript {}
        Mock Stop-Transcript {}
        Mock Get-ADDomain { [pscustomobject]@{ DNSRoot = 'example.test' } }
        Mock Get-GPOReport {
            if ($ReportType -eq 'Xml') {
                Set-Content -LiteralPath $Path -Value "<report><GPO><Identifier><Identifier>{00000000-0000-0000-0000-000000000001}</Identifier></Identifier><Name>Test</Name></GPO></report>"
            } else { Set-Content -LiteralPath $Path -Value '<html/>' }
        }
    }
    It 'removes the incomplete marker only after the IDs match' {
        Mock Backup-GPO { [pscustomobject]@{ GpoId = '{00000000-0000-0000-0000-000000000001}'; Id = [guid]::NewGuid(); DisplayName = 'Test'; CreationTime = Get-Date } }
        $root = Join-Path $TestDrive 'ok'
        & $script:export -OutputRoot $root -SiteName 'Lab'
        @(Get-ChildItem $root -Recurse -Filter 'EXPORT-INCOMPLETE.txt').Count | Should -Be 0
    }
    It 'leaves the marker when the backup fails partway' {
        Mock Backup-GPO { throw 'Simulated backup failure' }
        $root = Join-Path $TestDrive 'partial'
        { & $script:export -OutputRoot $root -SiteName 'Lab' } | Should -Throw
        @(Get-ChildItem $root -Recurse -Filter 'EXPORT-INCOMPLETE.txt').Count | Should -Be 1
    }
}
