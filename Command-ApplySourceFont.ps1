Push-Location -LiteralPath $PSScriptRoot -ErrorAction Stop
try {
    & '.\CLIBSTool.exe' ApplySourceFont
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
