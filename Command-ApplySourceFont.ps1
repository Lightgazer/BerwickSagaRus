Push-Location -LiteralPath $PSScriptRoot -ErrorAction Stop
try {
    $outputLanguage = Get-Content -LiteralPath 'config.txt' -ErrorAction Stop |
        Where-Object { $_.StartsWith('OutputLang=', [StringComparison]::Ordinal) } |
        Select-Object -Last 1
    if (-not $outputLanguage) {
        throw 'Set OutputLang in config.txt.'
    }
    & '.\CLIBSTool.exe' ApplySourceFont ($outputLanguage.Substring('OutputLang='.Length))
    $result = $LASTEXITCODE
}
catch {
    Write-Error -ErrorRecord $_ -ErrorAction Continue
    $result = 1
}
finally {
    Pop-Location
}

if (-not [Console]::IsInputRedirected) {
    [void](Read-Host 'Press Enter to close')
}
exit $result
