param(
    [switch]$SelfContained = $true,
    [ValidateSet('self-test', 'escape-check', 'window-check', 'tray-check', 'text-check', 'editable-text-check', 'visual-check', 'redesign-check', 'capture-preview-check', 'security-primitives-check')]
    [string[]]$Checks = @('self-test', 'escape-check', 'window-check', 'tray-check', 'text-check', 'editable-text-check', 'visual-check', 'redesign-check', 'capture-preview-check', 'security-primitives-check')
)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
& (Join-Path $PSScriptRoot 'assets/build-icons.ps1')

$publishSelfContained = $SelfContained.IsPresent.ToString().ToLowerInvariant()
dotnet build SnipCanvas.csproj -c Release -r win-x64 --self-contained $publishSelfContained -p:EnableDiagnostics=true
if ($LASTEXITCODE -ne 0) { throw 'Diagnostic build failed.' }

$testExe = Join-Path $PSScriptRoot 'bin/Release/net8.0-windows10.0.19041.0/win-x64/SnapFlows.exe'
$checkFolder = Join-Path $PSScriptRoot '.checks'
if (Test-Path -LiteralPath $checkFolder) {
    Remove-Item -LiteralPath $checkFolder -Recurse -Force
}
New-Item -ItemType Directory -Path $checkFolder -Force | Out-Null

$results = [System.Collections.Generic.List[string]]::new()
try {
    foreach ($check in $Checks) {
        $process = Start-Process -FilePath $testExe -ArgumentList "--$check" -WorkingDirectory $checkFolder -WindowStyle Hidden -PassThru
        if (!$process.WaitForExit(45000)) {
            $process.Kill()
            [void]$results.Add("FAIL: $check timed out after 45 seconds")
            throw "$check timed out. See .checks for details."
        }
        if ($process.ExitCode -ne 0) {
            [void]$results.Add("FAIL: $check (exit code $($process.ExitCode))")
            Get-ChildItem -LiteralPath $checkFolder -Filter '*.txt' -File | Sort-Object Name | ForEach-Object {
                Write-Output ("=== " + $_.Name + " ===")
                Get-Content -LiteralPath $_.FullName
            }
            throw "$check failed. See .checks for details."
        }
        if ($check -eq 'window-check') {
            $windowResult = Get-Content -LiteralPath (Join-Path $checkFolder 'window-test-result.txt') -Raw
            if ($windowResult -match 'SKIP: Windows Graphics Capture') {
                [void]$results.Add("SKIP: $check (Windows Graphics Capture unavailable on this runner)")
                Write-Output "SKIP: $check (Windows Graphics Capture unavailable on this runner)"
            }
            elseif ($windowResult -match 'SKIP: the hosted desktop') {
                [void]$results.Add("PASS WITH SKIP: $check (desktop pixel probe unavailable; window-capture assertions passed)")
                Write-Output "PASS WITH SKIP: $check (desktop pixel probe unavailable; window-capture assertions passed)"
            }
            else {
                [void]$results.Add("PASS: $check")
                Write-Output "PASS: $check"
            }
        }
        else {
            [void]$results.Add("PASS: $check")
            Write-Output "PASS: $check"
        }
    }
}
finally {
    if ($results.Count -eq 0) { [void]$results.Add('FAIL: no diagnostic checks completed') }
    $results | Set-Content -LiteralPath (Join-Path $checkFolder 'test-summary.txt') -Encoding UTF8
}
