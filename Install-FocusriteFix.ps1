#Requires -RunAsAdministrator
# Install-FocusriteFix.ps1
# One-time setup: copies scripts to Program Files, creates scheduled task and desktop shortcut.
# Must be run as Administrator.

$ErrorActionPreference = 'Stop'

$taskName = 'Fix-Focusrite-Audio'
$installDir = "$env:ProgramFiles\Fix-Focusrite-Audio"
$sourceDir = Split-Path -Parent $PSCommandPath
$sourceScript = Join-Path $sourceDir 'Fix-Focusrite.ps1'

if (-not (Test-Path $sourceScript)) {
    Write-Host "ERROR: Fix-Focusrite.ps1 not found in $sourceDir" -ForegroundColor Red
    exit 1
}

# Verify a Focusrite device is connected
$focusrite = Get-PnpDevice -Class 'Focusrite Audio' -ErrorAction SilentlyContinue |
    Where-Object { $_.InstanceId -match '^USB\\' }
if (-not $focusrite) {
    Write-Host "WARNING: No Focusrite USB device detected. Make sure it is plugged in." -ForegroundColor Yellow
}

# Copy scripts to Program Files
if (-not (Test-Path $installDir)) {
    New-Item -ItemType Directory -Path $installDir -Force | Out-Null
}
Copy-Item $sourceScript -Destination $installDir -Force
Copy-Item $PSCommandPath -Destination $installDir -Force
$installedScript = Join-Path $installDir 'Fix-Focusrite.ps1'
Write-Host "Scripts installed to $installDir" -ForegroundColor Green

# Create scheduled task (runs elevated, no UAC when triggered)
$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$installedScript`" -RunFix"

$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 1)

$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" `
    -RunLevel Highest -LogonType S4U

try {
    Register-ScheduledTask -TaskName $taskName -Action $action -Settings $settings `
        -Principal $principal -Force | Out-Null
    Write-Host "Scheduled task '$taskName' created." -ForegroundColor Green
} catch {
    Write-Host "ERROR creating scheduled task: $_" -ForegroundColor Red
    exit 1
}

# Create desktop shortcut
$desktop = [Environment]::GetFolderPath('Desktop')
$WshShell = New-Object -ComObject WScript.Shell
$shortcut = $WshShell.CreateShortcut("$desktop\Fix Focusrite.lnk")
$shortcut.TargetPath = 'powershell.exe'
$shortcut.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$installedScript`""
$shortcut.WorkingDirectory = $installDir
$shortcut.WindowStyle = 7  # minimized
$shortcut.Save()

Write-Host "Desktop shortcut 'Fix Focusrite' created." -ForegroundColor Green
Write-Host ""
Write-Host "Setup complete! Double-click 'Fix Focusrite' on your desktop when audio is stuck." -ForegroundColor Cyan

Start-Sleep -Seconds 3
