# eStation for Copernicus Installer for Windows (WSL2)

This repository provides a automated "one-click" installer to set up the eStation for Copernicus application on a Windows machine using **Windows Subsystem for Linux (WSL2)** and **Docker Desktop**.

## 📋 Overview

The installer automates the following environment setup:
1.  **WSL2 Enablement:** Checks for and installs WSL2 and Ubuntu.
2.  **Docker Desktop:** Downloads and installs Docker Desktop with the WSL2 backend.
3.  **Linux Configuration:** Creates the `adminuser`, configures Docker group permissions, and installs Git.
4.  **Application Deployment:** Clones the `eStation-Copernicus-Installer` repository and executes the `./copernicus_install.sh -p` script.

## 🚀 Installation Instructions

### Prerequisites
* **Windows 10 (Version 1903 or higher)** or **Windows 11**.
* **Hardware Virtualization** must be enabled in your BIOS/UEFI settings (usually enabled by default on modern machines).
* An active internet connection.

### Steps to Run
1.  **Download this Repository:** * Click the green **Code** button and select **Download ZIP**, then extract it.
    * OR clone it using Git: `git clone https://github.com/eStation2/eStation-Copernicus-Installer.git`
2.  **Launch the Installer:**
    * Right-click `Run_Installer.bat` and select **Run as Administrator**.
3.  **The Reboot Phase (If Required):**
    * If WSL was not previously installed, the script will prompt you to **Restart your Computer**.
    * **After Restarting**, you MUST run `Run_Installer.bat` one more time to complete the Docker and eStation installation.
4.  **Follow On-Screen Prompts:**
    * The script will handle the Ubuntu setup and trigger the `copernicus_install.sh` script automatically. At the first time, it prompts you to change the .env file. If you are fine with default variable then just run `Run_Installer.bat` again.

## 📂 Project Structure

* `Run_Installer.bat`: The entry point. It bypasses Windows execution policies and requests administrative privileges.
* `Installer.ps1`: The main PowerShell logic that manages Windows features, Docker installation, and hands off commands to WSL.
* `Stop_eStation.bat`: The exit option. If you want to shutdowns whole eStation then double click on this. It will take care of whole process
* `Stop_eStation.ps1`: The main PowerShell logic that stop eStation as well as the docker desktop.
* `README.md`: This documentation file.

## 🛠️ Troubleshooting

* **Administrator Rights:** If the script closes immediately, ensure you are right-clicking and selecting "Run as Administrator".
* **Virtualization Errors:** If WSL fails to start, verify that "Virtual Machine Platform" is enabled in Windows Features and that Virtualization is enabled in your BIOS.
* **Docker Engine:** Ensure Docker Desktop is running. The script attempts to start it automatically, but you may need to manually open it if it fails to initialize.

## 🔗 Links
* Core Application: [eStation-Copernicus-Installer](https://github.com/eStation2/eStation-Copernicus-Installer)