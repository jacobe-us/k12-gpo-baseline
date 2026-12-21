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
