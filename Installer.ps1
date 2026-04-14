# ---------------------------------------------------------
# SETUP SCRIPT FOR WSL, DOCKER, AND ESTATION COPERNICUS
# ---------------------------------------------------------

$ErrorActionPreference = "Stop"

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "   eStation Copernicus Environment Setup " -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# ---------------------------------------------------------
# 1. CHECK AND INSTALL WSL & UBUNTU
# ---------------------------------------------------------
Write-Host "[1/3] Checking Windows Subsystem for Linux (WSL)..." -ForegroundColor Yellow

$wslStatus = wsl --list --quiet 2>$null

if (-not $wslStatus) {
    Write-Host "WSL is not installed. Installing WSL and Ubuntu now..." -ForegroundColor Cyan
    wsl --install -d Ubuntu
    
    Write-Host ""
    Write-Host "=======================================================" -ForegroundColor Red
    Write-Host " ACTION REQUIRED: SYSTEM RESTART " -ForegroundColor Red
    Write-Host " WSL has been installed, but Windows needs to reboot."
    Write-Host " Please restart your computer. Once logged back in,"
    Write-Host " double-click 'Run_Installer.bat' again to continue."
    Write-Host "=======================================================" -ForegroundColor Red
    Read-Host "Press Enter to exit and restart your computer later"
    Exit
} else {
    Write-Host "WSL is already installed and ready." -ForegroundColor Green
}

# ---------------------------------------------------------
# 2. CHECK AND INSTALL DOCKER DESKTOP
# ---------------------------------------------------------
Write-Host "`n[2/3] Checking Docker..." -ForegroundColor Yellow

$dockerCheck = Get-Command docker -ErrorAction SilentlyContinue

if (-not $dockerCheck) {
    Write-Host "Docker is not installed. Downloading Docker Desktop..." -ForegroundColor Cyan
    $installerPath = "$env:TEMP\DockerDesktopInstaller.exe"
    
    Invoke-WebRequest -Uri "https://desktop.docker.com/win/main/amd64/Docker%20Desktop%20Installer.exe" -OutFile $installerPath
    
    Write-Host "Installing Docker Desktop quietly (this will take a few minutes)..." -ForegroundColor Cyan
    Start-Process -FilePath $installerPath -ArgumentList "install", "--quiet", "--accept-license" -Wait -NoNewWindow
    
    Write-Host "Docker installation complete!" -ForegroundColor Green
    Write-Host "Starting Docker Desktop..." -ForegroundColor Cyan
    Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    
    Write-Host "Waiting 30 seconds for Docker Engine to start up..." -ForegroundColor Yellow
    Start-Sleep -Seconds 30
} else {
    Write-Host "Docker is already installed." -ForegroundColor Green
}

# ---------------------------------------------------------
# 3. CONFIGURE UBUNTU AND RUN COPERNICUS INSTALLER
# ---------------------------------------------------------
Write-Host "`n[3/3] Setting up Ubuntu and running Copernicus Installer..." -ForegroundColor Yellow

# Define the exact bash commands to run inside WSL
$linuxCommands = @"
# Ensure adminuser exists; if not, create it with a default home directory and bash shell
if ! id -u adminuser > /dev/null 2>&1; then
    echo "Creating adminuser..."
    useradd -m -s /bin/bash adminuser
fi

# Set up docker group and add adminuser
echo "Configuring Docker groups..."
groupadd docker || true
usermod -aG docker adminuser

# Update apt and install git
echo "Installing Git..."
apt-get update -y && apt-get install -y git

# Switch to adminuser, clone the repository, and execute the install script
echo "Cloning repository and running installer as adminuser..."
su - adminuser -c "
    rm -rf ~/eStation-Copernicus-Installer
    git clone https://github.com/eStation2/eStation-Copernicus-Installer.git ~/eStation-Copernicus-Installer
    cd ~/eStation-Copernicus-Installer
    chmod +x copernicus_install.sh
    ./copernicus_install.sh -p
"
"@

# Normalize line endings to Linux format (\n) to prevent execution errors
$linuxCommands = $linuxCommands -replace "`r`n", "`n"

# Pipe the commands directly into WSL as the root user
$linuxCommands | wsl -d Ubuntu -u root bash

Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "   Installation Complete!                " -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green