# ---------------------------------------------------------
# SETUP SCRIPT FOR WSL, DOCKER, AND ESTATION COPERNICUS
# ---------------------------------------------------------

$ErrorActionPreference = "Stop"

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "   eStation Copernicus Environment Setup " -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# ---------------------------------------------------------
# 1. CHECK AND INSTALL WSL & UBUNTU (REVISED)
# ---------------------------------------------------------
Write-Host "[1/3] Checking Windows Subsystem for Linux (WSL)..." -ForegroundColor Yellow

# Run the command and silence both output and errors
wsl --list --quiet >$null 2>$null

# $LASTEXITCODE will be 0 if WSL is functional, and non-zero (like 0xffffffff) if not
if ($LASTEXITCODE -ne 0) {
    Write-Host "WSL is not activated or installed (Exit Code: $LASTEXITCODE)." -ForegroundColor Cyan
    Write-Host "Installing WSL and Ubuntu now..." -ForegroundColor Cyan
    
    wsl --install -d Ubuntu
    
    Write-Host ""
    Write-Host "=======================================================" -ForegroundColor Red
    Write-Host " ACTION REQUIRED: SYSTEM RESTART " -ForegroundColor Red
    Write-Host " WSL has been installed, but Windows needs to reboot."
    Write-Host " Please restart your computer and run this script again."
    Write-Host "=======================================================" -ForegroundColor Red
    Read-Host "Press Enter to exit..."
    Exit
} else {
    Write-Host "WSL is already installed and ready." -ForegroundColor Green
}

# ---------------------------------------------------------
# 2. CHECK AND INSTALL / START DOCKER DESKTOP
# ---------------------------------------------------------
Write-Host "`n[2/3] Checking Docker..." -ForegroundColor Yellow

$dockerCheck = Get-Command docker -ErrorAction SilentlyContinue

if (-not $dockerCheck) {
    # CASE 1: Docker is not installed at all
    Write-Host "Docker is not installed. Downloading Docker Desktop..." -ForegroundColor Cyan
    $installerPath = "$env:TEMP\DockerDesktopInstaller.exe"
    
    Invoke-WebRequest -Uri "https://desktop.docker.com/win/main/amd64/Docker%20Desktop%20Installer.exe" -OutFile $installerPath
    
    Write-Host "Installing Docker Desktop quietly..." -ForegroundColor Cyan
    Start-Process -FilePath $installerPath -ArgumentList "install", "--quiet", "--accept-license" -Wait -NoNewWindow
    
    Write-Host "Docker installation complete!" -ForegroundColor Green
} else {
    Write-Host "Docker is already installed." -ForegroundColor Green
}

# ---------------------------------------------------------
# 2.1 CHECK AND FORCE START DOCKER (Silent Checking)
# ---------------------------------------------------------
Write-Host "`n[2/3] Checking Docker..." -ForegroundColor Yellow

$dockerPath = "C:\Program Files\Docker\Docker\Docker Desktop.exe"

# Function to check if Docker is responsive without leaking red error text
function Test-DockerReady {
    # Wrapping the check in cmd.exe shields PowerShell from the native error output
    cmd.exe /c "docker info >NUL 2>&1"
    return ($LASTEXITCODE -eq 0)
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "Docker CLI not found. Please install Docker Desktop first." -ForegroundColor Red
    exit
}

if (Test-DockerReady) {
    Write-Host "Docker Engine is already running." -ForegroundColor Green
} else {
    Write-Host "Docker Engine is not responding. Attempting to start/restart..." -ForegroundColor Cyan
    
    # 1. Kill any hung Docker processes to ensure a clean start
    Stop-Process -Name "Docker Desktop" -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2

	# 2. Start Docker Desktop
    if (Test-Path $dockerPath) {
        Start-Process $dockerPath
        
        Write-Host "Waiting for Docker Engine to initialize (up to 2 minutes)..." -ForegroundColor Yellow
        $retryCount = 0
        $maxRetries = 24 
        $dockerStarted = $false # Track success status
        
        while ($retryCount -lt $maxRetries) {
            if (Test-DockerReady) {
                Write-Host "`nDocker is now up and running!" -ForegroundColor Green
                $dockerStarted = $true
                break 
            }
            Write-Host "." -NoNewline
            Start-Sleep -Seconds 5
            $retryCount++
        }
        
        # Only show the error if the loop finished without setting $dockerStarted to true
        if (-not $dockerStarted) {
            Write-Host "`n[ERROR] Docker failed to start in time." -ForegroundColor Red
            Write-Host "Please open the 'Docker Desktop' app manually from your Windows Start menu to see if it is stuck on a prompt." -ForegroundColor Yellow
        }
        
    } else {
        Write-Host "Docker Desktop executable not found at $dockerPath" -ForegroundColor Red
    }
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

# Switch to adminuser, check path using $HOME for reliability
echo "Checking repository and running installer as adminuser..."
su - adminuser -c '
    if [ -d "/home/adminuser/eStation-Copernicus-Installer" ]; then
        echo "Folder already exists. Skipping clone..."
    else
        echo "Folder not found. Cloning repository..."
        git clone https://github.com/eStation2/eStation-Copernicus-Installer.git /home/adminuser/eStation-Copernicus-Installer
    fi

    cd /home/adminuser/eStation-Copernicus-Installer
    chmod +x copernicus_install.sh
    ./copernicus_install.sh -p
'
"@

# Normalize line endings to Linux format (\n) to prevent execution errors
#$linuxCommands = $linuxCommands -replace "`r`n", "`n"
# 2. The Sledgehammer: Forcibly remove ALL carriage returns using .NET string manipulation
$linuxCommands = $linuxCommands.Replace("`r", "")

# 3. Send it to WSL securely
$linuxCommands | wsl -u root bash
















Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "   Installation Complete!                " -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green