<#
.SYNOPSIS
Installs and repairs the Apple mobile device stack used for IPA sideloading on Windows.

.DESCRIPTION
Installs Apple Mobile Device Support, iTunes, and Sideloadly. Then it scans for
drivers, restarts the Apple services, and keeps retrying until a connected
iPhone or iPad is detected. Safe to run repeatedly.

.PARAMETER Attempts
How many repair rounds to run before giving up. Default: 8.

.PARAMETER CheckOnly
Only report what is installed and whether a device is visible. Installs nothing.

.PARAMETER NoPause
Do not pause before exiting (useful for automation).

.EXAMPLE
powershell -ExecutionPolicy Bypass -File .\Sideload-Setup.ps1

.EXAMPLE
powershell -ExecutionPolicy Bypass -File .\Sideload-Setup.ps1 -CheckOnly
#>
[CmdletBinding()]
param(
    [ValidateRange(1, 50)]
    [int]$Attempts = 8,
    [switch]$CheckOnly,
    [switch]$NoPause
)

$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"
$script:LogPath = Join-Path $env:TEMP "sideload-setup.log"
$script:NeedsReboot = $false

function Write-Step {
    param([string]$Message)
    Write-Host "[sideload] $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([string]$Message)
    Write-Host "[sideload] ok: $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "[sideload] warning: $Message" -ForegroundColor Yellow
}

function Test-Admin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-Command {
    param([string]$Name)
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Get-AppleDevice {
    $patterns = "Apple Mobile Device|Apple iPhone|Apple iPad|iPhone|iPad"
    try {
        return @(Get-PnpDevice -PresentOnly -ErrorAction Stop |
            Where-Object { $_.FriendlyName -match $patterns -and $_.Status -eq "OK" })
    } catch {
        return @()
    }
}

function Test-UsbDevice {
    return ((Get-AppleDevice).Count -gt 0)
}

function Get-IdeviceId {
    $candidates = @(
        (Get-Command idevice_id.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue),
        (Join-PathSafe ${env:ProgramFiles} "libimobiledevice\idevice_id.exe"),
        (Join-PathSafe ${env:ProgramFiles(x86)} "libimobiledevice\idevice_id.exe")
    ) | Where-Object { $_ -and (Test-Path $_) }
    return ($candidates | Select-Object -First 1)
}

function Join-PathSafe {
    param([string]$Base, [string]$Child)
    if ([string]::IsNullOrWhiteSpace($Base)) { return $null }
    return (Join-Path $Base $Child)
}

function Get-ConnectedUdid {
    $tool = Get-IdeviceId
    if (-not $tool) {
        return @()
    }
    try {
        return @(& $tool -l 2>$null | Where-Object { $_ -and $_.Trim() })
    } catch {
        return @()
    }
}

function Show-Status {
    Write-Step "Installed components"
    $packages = @(
        @{ Name = "Apple Mobile Device Support"; Id = "Apple.AppleMobileDeviceSupport" },
        @{ Name = "iTunes"; Id = "Apple.iTunes" },
        @{ Name = "Sideloadly"; Id = "iOSGods.Sideloadly" }
    )
    foreach ($package in $packages) {
        $found = $false
        try {
            $winget = Get-Command winget -ErrorAction SilentlyContinue
            if ($winget) {
                $null = & winget list --id $package.Id --exact --source winget --accept-source-agreements 2>$null
                $found = ($LASTEXITCODE -eq 0)
            }
        } catch {
            $found = $false
        }
        if ($found) { Write-Ok $package.Name } else { Write-Host "[sideload] missing: $($package.Name)" }
    }

    $service = Get-Service -Name "Apple Mobile Device Service" -ErrorAction SilentlyContinue
    if ($service) {
        Write-Ok "Apple Mobile Device Service ($($service.Status))"
    } else {
        Write-Host "[sideload] missing: Apple Mobile Device Service"
    }

    if (Test-UsbDevice) {
        Write-Ok "Apple USB device is present"
        Get-AppleDevice | ForEach-Object { Write-Host "  $($_.FriendlyName) [$($_.Status)]" }
    } else {
        Write-Host "[sideload] no Apple USB device detected"
    }
}

function Install-WingetPackage {
    param(
        [string]$Id,
        [string]$Name
    )
    if (-not (Test-Command winget)) {
        Write-Warn "winget is unavailable; cannot install $Name automatically."
        return $false
    }
    Write-Step "Installing $Name ($Id)"
    & winget install --id $Id --exact --silent `
        --accept-package-agreements --accept-source-agreements `
        --disable-interactivity --source winget 2>&1 |
        ForEach-Object { Add-Content -Path $script:LogPath -Value $_ }
    if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq -1978335189) {
        # -1978335189 is APPINSTALLER_CLI_ERROR_UPDATE_NOT_APPLICABLE
        Write-Ok "$Name is installed"
        return $true
    }
    Write-Warn "$Name install exited with code $LASTEXITCODE (it may already be installed)."
    return $false
}

function Install-ItunesFallback {
    if ((Get-AppleDevice).Count -gt 0 -or (Get-Service "Apple Mobile Device Service" -ErrorAction SilentlyContinue)) {
        return
    }
    if (-not (Test-Command winget)) {
        Write-Warn "Install iTunes and Apple Mobile Device Support manually from https://www.apple.com/itunes/download/win64"
        return
    }
    $installer = Join-Path $env:TEMP "iTunes64Setup.exe"
    try {
        Write-Step "Downloading the Apple iTunes bundle as a driver fallback"
        Invoke-WebRequest -UseBasicParsing -Uri "https://www.apple.com/itunes/download/win64" -OutFile $installer -TimeoutSec 120
        Write-Step "Running the Apple installer quietly"
        Start-Process -FilePath $installer -ArgumentList "/quiet", "/norestart" -Wait
        $script:NeedsReboot = $true
    } catch {
        Write-Warn "iTunes fallback failed: $($_.Exception.Message)"
    }
}

function Repair-Drivers {
    param([int]$Round)

    if (Test-Command pnputil) {
        Write-Step "Scanning for hardware changes"
        & pnputil /scan-devices 2>&1 | Out-Null
    }

    $driverDirs = @(
        (Join-PathSafe ${env:ProgramFiles} "Common Files\Apple\Mobile Device Support\Drivers"),
        (Join-PathSafe ${env:ProgramFiles(x86)} "Common Files\Apple\Mobile Device Support\Drivers")
    ) | Where-Object { $_ -and (Test-Path $_) }

    foreach ($dir in $driverDirs) {
        $inf = Get-ChildItem -Path $dir -Filter "*.inf" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($inf -and (Test-Command pnputil)) {
            Write-Step "Installing Apple USB driver from $dir"
            & pnputil /add-driver $inf.FullName /install 2>&1 |
                ForEach-Object { Add-Content -Path $script:LogPath -Value $_ }
        }
    }

    foreach ($name in @("Apple Mobile Device Service", "iPod Service")) {
        $service = Get-Service -Name $name -ErrorAction SilentlyContinue
        if ($service) {
            try {
                if ($service.Status -ne "Running") {
                    Start-Service -Name $name -ErrorAction Stop
                } else {
                    Restart-Service -Name $name -Force -ErrorAction Stop
                }
                Write-Ok "$name is running"
            } catch {
                Write-Warn "Could not restart $name`: $($_.Exception.Message)"
            }
        }
    }

    if ($Round % 3 -eq 0) {
        Write-Warn "Unlock the iPhone/iPad, tap Trust, and reconnect the USB cable."
    }
}

function Wait-ForDevice {
    for ($round = 1; $round -le $Attempts; $round++) {
        $udid = Get-ConnectedUdid
        if ((Test-UsbDevice) -or ($udid.Count -gt 0)) {
            Write-Ok "Device detected on attempt $round."
            if ($udid.Count -gt 0) {
                Write-Host "  UDID: $($udid -join ', ')"
            } else {
                Get-AppleDevice | ForEach-Object { Write-Host "  $($_.FriendlyName) [$($_.Status)]" }
            }
            return $true
        }
        Write-Step "Attempt $round/$Attempts`: no device yet; repairing the stack."
        Repair-Drivers -Round $round
        Start-Sleep -Seconds 5
    }
    return $false
}

function Start-Elevated {
    $arguments = @(
        "-NoProfile",
        "-ExecutionPolicy", "Bypass",
        "-File", "`"$PSCommandPath`"",
        "-Attempts", "$Attempts"
    )
    if ($NoPause) { $arguments += "-NoPause" }
    Write-Step "Requesting administrator rights for driver installation."
    try {
        $process = Start-Process -FilePath "powershell.exe" -Verb RunAs -Wait -PassThru -ArgumentList $arguments
        exit $process.ExitCode
    } catch {
        Write-Warn "Elevation was cancelled. Driver installation needs administrator rights."
        exit 1
    }
}

try {
    Start-Transcript -Path $script:LogPath -Append | Out-Null
} catch {
    # Transcript is best effort.
}

Write-Host ""
Write-Host "  cubething app - sideload setup" -ForegroundColor White
Write-Host "  Apple mobile support, Sideloadly, and driver repair" -ForegroundColor DarkGray
Write-Host ""

if (-not $CheckOnly -and -not (Test-Admin)) {
    Start-Elevated
}

if (-not (Test-Command winget)) {
    Write-Warn "winget is missing. Install App Installer from the Microsoft Store for automatic setup."
}

if ($CheckOnly) {
    Show-Status
    if ((Test-UsbDevice) -or ((Get-ConnectedUdid).Count -gt 0)) {
        Write-Ok "Ready to sideload."
        $code = 0
    } else {
        Write-Warn "Apple support may be installed, but no device is visible."
        $code = 1
    }
    try { Stop-Transcript | Out-Null } catch {}
    if (-not $NoPause) { Read-Host "Press Enter to close" | Out-Null }
    exit $code
}

Write-Step "Installing Apple mobile support, iTunes, and Sideloadly."
Install-WingetPackage -Id "Apple.AppleMobileDeviceSupport" -Name "Apple Mobile Device Support" | Out-Null
Install-WingetPackage -Id "Apple.iTunes" -Name "iTunes" | Out-Null
Install-ItunesFallback
Install-WingetPackage -Id "iOSGods.Sideloadly" -Name "Sideloadly" | Out-Null

Write-Step "Starting driver repair loop (up to $Attempts attempts)."
$ready = Wait-ForDevice

if ($ready) {
    Write-Host ""
    Write-Ok "The Apple mobile stack is working."
    Write-Host "  1. Open Sideloadly."
    Write-Host "  2. Drag cubething*.ipa into the window."
    Write-Host "  3. Enter your Apple ID and click Start."
    $code = 0
} else {
    Write-Host ""
    Write-Warn "No iPhone/iPad became visible."
    Write-Host "Checklist:"
    Write-Host "  1. Use a data-capable USB cable and a direct USB port."
    Write-Host "  2. Unlock the device and tap Trust on the Trust This Computer prompt."
    Write-Host "  3. Install iTunes and Apple Mobile Device Support from Apple, not the Microsoft Store."
    Write-Host "  4. Reboot Windows if the Apple installer asked for it, then rerun this script."
    Write-Host "  5. Log: $script:LogPath"
    $code = 1
}

if ($script:NeedsReboot) {
    Write-Warn "A reboot is recommended before sideloading."
}

try { Stop-Transcript | Out-Null } catch {}
if (-not $NoPause) { Read-Host "Press Enter to close" | Out-Null }
exit $code
