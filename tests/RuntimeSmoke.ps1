[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ExecutablePath,
    [Parameter(Mandatory = $true)]
    [string]$ExpectedTitle,
    [int]$StartupTimeoutSeconds = 30
)

$ErrorActionPreference = 'Stop'
$repositoryRoot = Split-Path -Parent $PSScriptRoot
$evidenceFolder = Join-Path $repositoryRoot '.checks'
New-Item -ItemType Directory -Path $evidenceFolder -Force | Out-Null
$resultPath = Join-Path $evidenceFolder 'runtime-smoke-result.txt'
$errorPath = Join-Path $evidenceFolder 'runtime-smoke-error.txt'
$process = $null

function Get-AccessibleNames([IntPtr]$WindowHandle) {
    $root = [System.Windows.Automation.AutomationElement]::FromHandle($WindowHandle)
    if ($null -eq $root) { throw 'Windows UI Automation could not attach to the main application window.' }

    $elements = $root.FindAll(
        [System.Windows.Automation.TreeScope]::Descendants,
        [System.Windows.Automation.Condition]::TrueCondition
    )
    $names = [System.Collections.Generic.List[string]]::new()
    for ($index = 0; $index -lt $elements.Count; $index++) {
        try {
            $name = $elements.Item($index).Current.Name
            if (-not [string]::IsNullOrWhiteSpace($name) -and -not $names.Contains($name)) {
                [void]$names.Add($name)
            }
        }
        catch {
            # A control can be recreated while WPF updates its visual tree.
        }
    }
    return $names.ToArray()
}

function Find-AccessibleButton([IntPtr]$WindowHandle, [string]$Name) {
    $root = [System.Windows.Automation.AutomationElement]::FromHandle($WindowHandle)
    $condition = [System.Windows.Automation.PropertyCondition]::new(
        [System.Windows.Automation.AutomationElement]::ControlTypeProperty,
        [System.Windows.Automation.ControlType]::Button
    )
    $buttons = $root.FindAll([System.Windows.Automation.TreeScope]::Descendants, $condition)
    for ($index = 0; $index -lt $buttons.Count; $index++) {
        $button = $buttons.Item($index)
        if ($button.Current.Name -ceq $Name -and $button.Current.IsEnabled) {
            return $button
        }
    }
    return $null
}

function Wait-ForAccessibleName([IntPtr]$WindowHandle, [string]$Name, [int]$TimeoutSeconds = 10) {
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    do {
        $names = @(Get-AccessibleNames $WindowHandle)
        if ($names -contains $Name) { return $names }
        Start-Sleep -Milliseconds 250
    } while ((Get-Date) -lt $deadline)
    throw "UI Automation did not find '$Name' within $TimeoutSeconds seconds."
}

try {
    $resolvedExe = (Resolve-Path -LiteralPath $ExecutablePath).Path
    if (-not (Test-Path -LiteralPath $resolvedExe -PathType Leaf)) {
        throw "Published executable not found: $resolvedExe"
    }

    # InvokePattern works through Windows UI Automation; no simulated mouse or keyboard input is used.
    Add-Type -AssemblyName UIAutomationClient
    Add-Type -AssemblyName UIAutomationTypes

    $process = Start-Process -FilePath $resolvedExe -WorkingDirectory (Split-Path -Parent $resolvedExe) -PassThru
    $deadline = (Get-Date).AddSeconds($StartupTimeoutSeconds)
    $windowHandle = [IntPtr]::Zero

    do {
        $process.Refresh()
        if ($process.HasExited) {
            throw "The published application exited during startup (exit code $($process.ExitCode))."
        }
        $windowHandle = $process.MainWindowHandle
        if ($windowHandle -ne [IntPtr]::Zero) { break }
        Start-Sleep -Milliseconds 250
    } while ((Get-Date) -lt $deadline)

    if ($windowHandle -eq [IntPtr]::Zero) {
        throw "The published application did not create a main window within $StartupTimeoutSeconds seconds."
    }

    $process.Refresh()
    if ($process.MainWindowTitle -cne $ExpectedTitle) {
        throw "Unexpected main-window title. Expected '$ExpectedTitle', got '$($process.MainWindowTitle)'."
    }

    $homeNames = @(Get-AccessibleNames $windowHandle)
    $captureAction = Find-AccessibleButton $windowHandle 'Capture an area'
    if ($null -eq $captureAction) { $captureAction = Find-AccessibleButton $windowHandle 'Capture full screen' }
    $settings = Find-AccessibleButton $windowHandle 'Settings'
    if ($null -eq $captureAction) {
        throw "The home screen does not expose an enabled capture action. UI names: $($homeNames -join ' | ')"
    }
    if ($null -eq $settings) {
        throw "The home screen does not expose the enabled 'Settings' action. UI names: $($homeNames -join ' | ')"
    }

    $settingsInvokePattern = $settings.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
    $settingsInvokePattern.Invoke()
    $settingsNames = @(Wait-ForAccessibleName $windowHandle 'Screenshot folder')
    $settingsNames = @(Wait-ForAccessibleName $windowHandle 'Theme')
    $back = Find-AccessibleButton $windowHandle 'Back'
    if ($null -eq $back) {
        throw "The settings screen does not expose the enabled 'Back' action. UI names: $($settingsNames -join ' | ')"
    }

    $backInvokePattern = $back.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
    $backInvokePattern.Invoke()
    $homeNames = @(Wait-ForAccessibleName $windowHandle 'Capture an area')
    $process.Refresh()
    if ($process.HasExited) {
        throw 'The application exited after navigating between Home and Settings.'
    }

    @(
        'PASS: published self-contained EXE started and remained running.'
        "Application: $resolvedExe"
        "Main window: $ExpectedTitle"
        "PASS: Home exposes an enabled capture action ('$($captureAction.Current.Name)') and Settings."
        'PASS: Settings opens and exposes Screenshot folder and Theme.'
        'PASS: Back returns to Home without terminating the application.'
        "Home accessibility names: $($homeNames -join ' | ')"
        "Settings accessibility names: $($settingsNames -join ' | ')"
    ) | Set-Content -LiteralPath $resultPath -Encoding UTF8

    Write-Output "PASS: runtime startup and UI Automation smoke test ($ExpectedTitle)"
}
catch {
    $_ | Out-String | Set-Content -LiteralPath $errorPath -Encoding UTF8
    throw
}
finally {
    if ($null -ne $process) {
        try {
            $process.Refresh()
            if (-not $process.HasExited) {
                Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue
                [void]$process.WaitForExit(5000)
            }
        }
        catch {
            # Best-effort cleanup; the workflow's VM is ephemeral.
        }
    }
}
