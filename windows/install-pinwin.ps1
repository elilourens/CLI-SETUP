# Install PinWin - Pin any window to always stay on top
# https://github.com/Bluegrams/PinWin

$ErrorActionPreference = "Stop"

Write-Host "Installing PinWin..." -ForegroundColor Cyan

# Try winget first
$wingetAvailable = Get-Command winget -ErrorAction SilentlyContinue

if ($wingetAvailable) {
    $pinwinPackage = winget search "Bluegrams.PinWin" 2>$null | Select-String "Bluegrams.PinWin"
    if ($pinwinPackage) {
        Write-Host "Installing via winget..." -ForegroundColor Green
        winget install Bluegrams.PinWin --accept-package-agreements --accept-source-agreements
        exit 0
    }
}

# Fallback: Download from GitHub releases
Write-Host "Downloading from GitHub releases..." -ForegroundColor Yellow

$releasesUrl = "https://api.github.com/repos/Bluegrams/PinWin/releases/latest"
$release = Invoke-RestMethod -Uri $releasesUrl -UseBasicParsing

# Find the portable zip asset
$asset = $release.assets | Where-Object { $_.name -like "*portable*.zip" -or $_.name -like "*.zip" } | Select-Object -First 1

if (-not $asset) {
    Write-Host "No suitable download found. Please download manually from:" -ForegroundColor Red
    Write-Host "https://github.com/Bluegrams/PinWin/releases" -ForegroundColor White
    exit 1
}

$downloadUrl = $asset.browser_download_url
$fileName = $asset.name
$tempPath = Join-Path $env:TEMP $fileName
$installPath = Join-Path $env:LOCALAPPDATA "PinWin"

Write-Host "Downloading $fileName..."
Invoke-WebRequest -Uri $downloadUrl -OutFile $tempPath -UseBasicParsing

# Create install directory
if (-not (Test-Path $installPath)) {
    New-Item -ItemType Directory -Path $installPath -Force | Out-Null
}

# Extract
Write-Host "Extracting to $installPath..."
Expand-Archive -Path $tempPath -DestinationPath $installPath -Force

# Clean up temp file
Remove-Item $tempPath -Force

# Find the exe
$exe = Get-ChildItem -Path $installPath -Recurse -Filter "PinWin.exe" | Select-Object -First 1

if ($exe) {
    Write-Host "`nPinWin installed to: $($exe.FullName)" -ForegroundColor Green

    # Offer to add to startup
    $startup = [System.IO.Path]::Combine($env:APPDATA, "Microsoft\Windows\Start Menu\Programs\Startup")
    $shortcutPath = Join-Path $startup "PinWin.lnk"

    $addToStartup = Read-Host "Add PinWin to startup? (y/n)"
    if ($addToStartup -eq "y") {
        $shell = New-Object -ComObject WScript.Shell
        $shortcut = $shell.CreateShortcut($shortcutPath)
        $shortcut.TargetPath = $exe.FullName
        $shortcut.Save()
        Write-Host "Added to startup." -ForegroundColor Green
    }

    # Launch it
    $launch = Read-Host "Launch PinWin now? (y/n)"
    if ($launch -eq "y") {
        Start-Process $exe.FullName
        Write-Host "PinWin is running in your system tray." -ForegroundColor Green
    }
} else {
    Write-Host "Installation complete. Check $installPath for the executable." -ForegroundColor Yellow
}

Write-Host "`nDone!" -ForegroundColor Cyan
