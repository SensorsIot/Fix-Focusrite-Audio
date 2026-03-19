# Fix-Focusrite.ps1
# Silent one-click fix for Focusrite Scarlett USB audio stuck state
#
# Usage:
#   Fix-Focusrite.ps1             (triggers the fix silently, no UAC)
#   Fix-Focusrite.ps1 -RunFix     (called internally by the scheduled task)
#   Fix-Focusrite.ps1 -Uninstall  (removes scheduled task and desktop shortcut)

param(
    [switch]$RunFix,
    [switch]$Uninstall
)

$TaskName = "Fix-Focusrite-Audio"

if ($Uninstall) {
    # Remove scheduled task
    $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($task) {
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
        Write-Host "Scheduled task removed." -ForegroundColor Green
    } else {
        Write-Host "Scheduled task not found." -ForegroundColor Yellow
    }

    # Remove desktop shortcut
    $desktop = [Environment]::GetFolderPath('Desktop')
    $shortcut = Join-Path $desktop "Fix Focusrite.lnk"
    if (Test-Path $shortcut) {
        Remove-Item $shortcut -Force
        Write-Host "Desktop shortcut removed." -ForegroundColor Green
    }

    # Remove installed files from Program Files
    $installDir = "$env:ProgramFiles\Fix-Focusrite-Audio"
    if (Test-Path $installDir) {
        Remove-Item $installDir -Recurse -Force
        Write-Host "Removed $installDir" -ForegroundColor Green
    }

    Write-Host "Uninstall complete." -ForegroundColor Green
    exit 0
}

if ($RunFix) {
    # Find the Focusrite USB device automatically
    $device = Get-PnpDevice -Class 'Focusrite Audio' -ErrorAction SilentlyContinue |
        Where-Object { $_.InstanceId -match '^USB\\' -and $_.Status -eq 'OK' } |
        Select-Object -First 1

    if (-not $device) {
        exit 1
    }

    Disable-PnpDevice -InstanceId $device.InstanceId -Confirm:$false -ErrorAction Stop
    Start-Sleep -Seconds 3
    Enable-PnpDevice -InstanceId $device.InstanceId -Confirm:$false -ErrorAction Stop
    exit 0
}

# Default: trigger the scheduled task silently
schtasks /run /tn $TaskName 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Task not installed. Run Install-FocusriteFix.ps1 as Administrator first." -ForegroundColor Red
    exit 1
}
