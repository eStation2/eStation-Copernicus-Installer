# eStation 4 Copernicus - Python 3.12 in Docker 
## Introduction

This installation contains the **eStation 4 Copernicus** code converted to Python 3.12.
For the database, PostgreSQL 17 is used.

## Software requirements
The eStation 4 Copernicus installer needs the following software packages to be installed on the host machine: 

* **Docker engine** (version 28.03+)
* **Git** (version 2.22+)

---

# PREPARATION OF THE INSTALLATION
## User Definition
The user on the host machine that installs the software requirements must have privileges for this. This can be done in two ways:

1. Have your system administrator install these requirements as root.
2. Give `sudo` (super user do) rights to install the requirements to the user created on the host machine.

On the host machine, it is considered best practice to not use the “root” user for installing an application, but to create a dedicated user with “sudo” rights.

Create a user (e.g., `adminuser`) and give this user sudo rights:

```bash
$ adduser adminuser sudo
$ usermod -aG sudo adminuser
````

## Installation of Docker

Install all packages as a user with `sudo` rights.

### Docker Engine

Please follow the installation instructions for the OS on your host machine:  
[https://docs.docker.com/engine/install/](https://docs.docker.com/engine/install/)

Once the installation is completed, verify it by checking the version:

```bash
$ docker --version 
Docker version 28.3.3, build 980b856 
```

> **Important\!** \> The user created in the previous step (e.g., `adminuser`) needs to be able to run Docker without `sudo`. To do so, add the user to the docker group:

```bash
$ su - adminuser  
$ sudo groupadd docker 
$ sudo usermod -aG docker adminuser 
$ newgrp docker
```

 

## Installation of GIT

The installation package is available via Git. For Debian-based distributions (like Ubuntu):

```bash
$ sudo apt update && sudo apt install git
```

Verify the installation:

```bash
$ git --version
git version 1.8.3.1
```

## Cloning the eStation for Copernicus code from Github

To download the code, clone the repository to your local machine.

1.  Move to the directory where you want to create the clone (e.g., `/opt` or `/home/adminuser`):

<!-- end list -->

```bash
$ cd <installation_dir>
```

2.  Execute git-clone:

<!-- end list -->

```bash
$ git clone https://github.com/eStation2/eStation-Copernicus-Installer.git
```

3.  Check the content of the directory:

<!-- end list -->

```bash
$ cd eStation-Copernicus-Installer
$  ls -sla
0	drwxrwxr-x 	8 	adminuser adminuser 	321 	May 	4	11:39	.
4	drwx------	14 	adminuser adminuser 	4096	May 	5 	16:07 	..
20	-rwxrwxr-x 	1 	adminuser adminuser	20341	May 	4 	1:39 	copernicus_install.sh
4	-rw-rw-r-- 	1 	adminuser adminuser 	3466 	May 	4 	11:39 	docker-compose.yml
4	-rw-rw-r-- 	1 	adminuser adminuser 	897 	May 	4 	10:02 	.env.template
 
```

The directory should contain `copernicus_install.sh`, `docker-compose.yml`, and `.env.template`.

-----

# INSTALLATION OF ESTATION 4 COPERNICUS

## Checking the Current Installation And Settings

Running the command below for the first time will check the current installation version and settings. **Make sure your internet connection is stable.**

```bash
$cd <eStation-Copernicus-Installer_dir>
$ ./copernicus_install.sh -p 
```

*(Do not run this as root/sudo)*

You will be prompted to change settings in the `.env` file if necessary.

## Customize User Settings

Important definitions (working directories, proxy settings, etc.) are defined in the `.env` file. This file is created after you run the install script for the first time.
You can use `vi`, `nano`, or `gedit` to modify it.

```bash
$ vi .env
```

### Key Parameters:

  * **DATA\_VOLUME**: Base directory for data and datasets (default `/data`).
  * **TMP\_VOLUME**: Working directory for temporary files (default `/tmp/climatestation`).
  * **PROXY settings**: (`HTTP_PROXY`, `HTTPS_PROXY`, etc.) Use these if your host is behind a firewall.
  * **CS\_PGPORT**: Database port (default `5431`).
  * **CS\_WEBPORT**: Web interface port (default `8080`).

## Building and Starting

Once settings are verified:

```bash
$ ./copernicus_install.sh -p
```

*Note: The first build may take up to 20 minutes.*

-----

# POST INSTALLATION OPERATIONS

## Check the Web Interface

Open a web browser and go to:
[http://localhost:8080](https://www.google.com/search?q=http://localhost:8080)

## Historical archives

You can download historical archives here:
[JRC Historical Archives](https://jeodpp.jrc.ec.europa.eu/ftp/private/zyWYcab3a/mv8byUkTRKjsA3JG/Shared/Archives-CS/)

## Controlling the Application

**Stopping:**

```bash
$ ./copernicus_install.sh down
```

**Starting:**

```bash
$ ./copernicus_install.sh up
```

-----

# UPGRADING

To upgrade, pull the latest changes from Git and re-run the installation script:

```bash
$ git pull
$ ./copernicus_install.sh -p
```

