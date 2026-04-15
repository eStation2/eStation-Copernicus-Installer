# Define the path inside WSL
$wslPath = "/home/adminuser/eStation-Copernicus-Installer"

# Execute the stop command inside WSL
wsl -d Ubuntu -u root -- cd $wslPath `; ./copernicus_install.sh down

# Alternative (if you use the default distro):
# wsl sh -c "cd $wslPath && ./copernicus_install.sh down"

Write-Host "eStation stop command issued." -ForegroundColor Cyan

# 1. Stop the Docker Desktop GUI and main processes
Write-Host "Shutting down Docker Desktop..." -ForegroundColor Yellow

# Forcefully stop the primary Docker Desktop processes
Get-Process "Docker Desktop", "com.docker.backend" -ErrorAction SilentlyContinue | Stop-Process -Force

# 2. Stop the Docker Engine (Service)
# This ensures the background daemon and WSL integration are cleaned up
if (Get-Service "com.docker.service" -ErrorAction SilentlyContinue) {
    Write-Host "Stopping Docker Service..." -ForegroundColor Yellow
    Stop-Service "com.docker.service" -Force
}

# 3. Optional: Cleanup leftover WSL instances
# Sometimes Docker-WSL instances hang after the process is killed
if (Get-Command "wsl" -ErrorAction SilentlyContinue) {
    Write-Host "Terminating Docker WSL instances..." -ForegroundColor Gray
    wsl --terminate docker-desktop | Out-Null
    #wsl --terminate docker-desktop-data | Out-Null
}

Write-Host "Docker has been fully stopped." -ForegroundColor Green