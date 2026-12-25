# Jellyfin Deployment

This project documents how to set up a self-hosted media server using Ubuntu Server on Proxmox, with Jellyfin, Docker, and media automation tools.

This is a fairly extensive guide that requires time, patience, and some understanding of the process.

We will build our own Ubuntu Server VM in Proxmox, configure storage, install Jellyfin along with its media automation tools, and set up Docker containers for each of them. This will allow us to automate movie and TV show downloads instead of having to download everything manually every time.

We will also configure a VPN for selected tools to provide an additional layer of privacy.

As I add more tools and expand my media server setup, I will continue updating this guide with new configurations and instructions.

## Table of Contents

- [**1. Creating a New VM in Proxmox**](#1-creating-new-vm-in-proxmox)
- [**2. Installing Ubuntu Server**](#2-installing-ubuntu-server)
  - [2.1 Network Configuration](#21-network-configuration)
  - [2.2 Storage Configuration](#22-storage-configuration)
- [**3. Attach and Configure the Media HDD**](#3-attach-and-configure-the-media-hdd)
  - [3.1 Prepare the HDD on the Proxmox Host](#31-prepare-the-hdd-on-the-proxmox-host)
  - [3.2 Attach a Disk Partition to the VM](#32-attach-a-disk-partition-to-the-vm)
  - [3.3 Create a New Mount Point](#33-create-a-new-mount-point)
  - [3.4 Configure Automatic Mounting](#34-configure-automatic-mounting)
  - [3.5 Configure VM Automatic Startup in Proxmox](#35-configure-vm-automatic-startup-in-proxmox)
- [**4. Jellyfin Installation**](#4-jellyfin-installation)
  - [4.1 Preparing for the Installation](#41-preparing-for-the-installation)
  - [4.2 Download and Install Jellyfin](#42-download-and-install-jellyfin)
  - [4.3 Start and Enable the Service](#43-start-and-enable-the-service)
  - [4.4 Initial Web Interface Configuration](#44-initial-web-interface-configuration)
  - [4.5 Creating the Media Folder Structure](#45-creating-the-media-folder-structure)
  - [4.6 Adding Media Libraries to Jellyfin](#46-adding-media-libraries-to-jellyfin)
  - [4.7 Checking the Libraries](#47-checking-the-libraries)
- [**5. Installing Docker**](#5-installing-docker)
  - [5.1 Installing Docker and Docker Compose](#51-installing-docker-and-docker-compose)
  - [5.2 Enabling Docker](#52-enabling-docker)
  - [5.3 Verifying the Installation](#53-verifying-the-installation)
- [**6. Media Automation Tools Deployment**](#6-media-automation-tools-deployment)
  - [6.1 Sonarr Deployment](#61-sonarr-deployment)
    - [6.1.1 Creating Sonarr Configuration Directory](#611-creating-sonarr-configuration-directory)
    - [6.1.2 Creating Sonarr Docker Compose File](#612-creating-sonarr-docker-compose-file)
    - [6.1.3 Starting the Sonarr Container](#613-starting-the-sonarr-container)
    - [6.1.4 Accessing the Sonarr Web Interface](#614-accessing-the-sonarr-web-interface)
    - [6.1.5 Initial Authentication Setup](#615-initial-authentication-setup)
  - [6.2 Radarr Deployment](#62-radarr-deployment)
    - [6.2.1 Creating Radarr Configuration Directory](#621-creating-radarr-configuration-directory)
    - [6.2.2 Creating Radarr Docker Compose File](#622-creating-radarr-docker-compose-file)
    - [6.2.3 Starting the Radarr Container](#623-starting-the-radarr-container)
    - [6.2.4 Accessing the Radarr Web Interface](#624-accessing-the-radarr-web-interface)
  - [6.3 Prowlarr Deployment (Basic Setup)](#63-prowlarr-deployment-basic-setup)
    - [6.3.1 Creating Prowlarr Configuration Directory](#631-creating-prowlarr-configuration-directory)
    - [6.3.2 Creating Prowlarr Docker Compose File](#632-creating-prowlarr-docker-compose-file)
    - [6.3.3 Starting the Prowlarr Container](#633-starting-the-prowlarr-container)
    - [6.3.4 Accessing the Prowlarr Web Interface](#634-accessing-the-prowlarr-web-interface)
  - [6.4 qBittorrent Deployment](#64-qbittorrent-deployment)
    - [6.4.1 Creating qBittorrent Configuration Directory](#641-creating-qbittorrent-configuration-directory)
    - [6.4.2 Creating qBittorrent Docker Compose File](#642-creating-qbittorrent-docker-compose-file)
    - [6.4.3 Starting the qBittorrent Container](#643-starting-the-qbittorrent-container)
    - [6.4.4 Accessing the qBittorrent Web Interface](#644-accessing-the-qbittorrent-web-interface)
    - [6.4.5 Configuring New Credentials and Download Paths](#645-configuring-new-credentials-and-download-paths)
  - [6.5 Routing qBittorrent Through a VPN (Optional Advanced Setup)](#65-routing-qbittorrent-through-a-vpn-optional-advanced-setup)
    - [6.5.1 Creating Gluetun Configuration Directory](#651-creating-gluetun-configuration-directory)
    - [6.5.2 Configuring WireGuard](#652-configuring-wireguard)
    - [6.5.3 Updating the Docker Compose File](#653-updating-the-docker-compose-file)
    - [6.5.4 Starting Updated qBittorrent Container](#654-starting-updated-qbittorrent-container)
    - [6.5.5 Verifying the VPN Connection](#655-verifying-the-vpn-connection)
    - [6.5.6 Testing the Kill Switch](#656-testing-the-kill-switch)
    - [6.5.7 Troubleshooting: No Internet Access After Restarting Gluetun](#657-troubleshooting-no-internet-access-after-restarting-gluetun)
  - [6.6 FlareSolverr Deployment](#66-flaresolverr-deployment)
    - [6.6.1 Option 1: Separate Compose Project](#661-option-1-deploy-flaresolverr-in-a-separate-docker-compose-project)
    - [6.6.2 Option 2: Existing qBittorrent Compose Project](#662-option-2-deploy-flaresolverr-in-existing-qbittorrent-compose-project)
  - [6.7 Prowlarr Deployment (VPN-Routed Setup)](#67-prowlarr-deployment-vpn-routed-setup)
    - [6.7.1 Creating the Configuration Directory](#671-create-the-configuration-directory)
    - [6.7.2 Adding Prowlarr to qBittorrent Docker Compose](#672-adding-prowlarr-to-qbittorrent-docker-compose)
    - [6.7.3 Starting the Prowlarr Container](#673-start-the-prowlarr-container)
    - [6.7.4 Accessing the Prowlarr Web Interface](#674-accessing-the-prowlarr-web-interface)
- [**7. Integrating the Media Automation Stack**](#7-integrating-the-media-automation-stack)
  - [7.1 Sonarr Configuration](#71-sonarr-configuration)
    - [7.1.1 Add Root Folder](#711-add-root-folder)
    - [7.1.2 Add Download Client](#712-add-download-client)
    - [7.1.3 Connect Sonarr to Prowlarr](#713-connect-sonarr-to-prowlarr)
  - [7.2 Radarr Configuration](#72-radarr-configuration)
    - [7.2.1 Add Root Folder](#721-add-root-folder)
    - [7.2.2 Add Download Client](#722-add-download-client)
    - [7.2.3 Connect Radarr to Prowlarr](#723-connect-radarr-to-prowlarr)
  - [7.3 Prowlarr Configuration](#73-prowlarr-configuration)
    - [7.3.1 Add Indexers](#731-add-indexers)
    - [7.3.2 Add FlareSolverr](#732-add-flaresolverr)
- [**8. Downloading Movies and TV Shows**](#8-downloading-movies-and-tv-shows)
- [**9. Remote Access with Tailscale**](#9-remote-access-with-tailscale)
  - [9.1 Install Tailscale on the Jellyfin VM](#91-install-tailscale-on-the-jellyfin-vm)
  - [9.2 Accessing Services Remotely](#92-accessing-services-remotely)
  - [9.3 Connecting Other Devices](#93-connecting-other-devices)
- [**10. What's Next?**](#10-whats-next)

## 1. Creating new VM in Proxmox

If you need help creating and configuring a virtual machine in Proxmox, you can find it here: **[Deploying Linux Server](https://github.com/MikeMilenk/Deploying-Linux-Server)**.

Below are the settings I used for my Jellyfin VM. Click each section to see the details.

<details>
<summary><strong>OS</strong></summary>

| Setting | Value |
|---|---|
| Storage | `local` |
| ISO Image | `ubuntu-24.04.4-live-server-amd64.iso` |
| Type | `Linux` |
| Version | `Latest` |

</details>

<details>
<summary><strong>System</strong></summary>

| Setting | Value |
|---|---|
| Graphic Card | `Default` |
| Machine | `q35` |
| SCSI Controller | `VirtIO SCSI single` |
| QEMU Agent | `Enabled` |
| BIOS | `OVMF (UEFI)` |
| Add EFI Disk | `Enabled` |
| EFI Storage | `local-lvm` |
| Pre-Enrolled Keys | `Disabled` |
| Add TPM | `Disabled` |

</details>

<details>
<summary><strong>Disks</strong></summary>

| Setting | Value |
|---|---|
| Bus/Device | `SCSI 0` |
| Storage | `local-lvm` |
| Disk Size | `64 GiB` |
| Cache | `Default (No Cache)` |
| Discard | `Enabled` |
| IO Thread | `Enabled` |

</details>

<details>
<summary><strong>CPU</strong></summary>

| Setting | Value |
|---|---|
| Sockets | `1` |
| Cores | `2` |
| Type | `host` |

</details>

<details>
<summary><strong>Memory</strong></summary>

| Setting | Value |
|---|---|
| Memory | `4096 MiB` (4 GB) |

</details>

<details>
<summary><strong>Network</strong></summary>

| Setting | Value |
|---|---|
| Bridge | `vmbr0` |
| Model | `VirtIO (paravirtualized)` |

</details>

After reviewing these settings, I created the VM and proceeded with the Ubuntu Server installation.

## 2. Installing Ubuntu Server

After creating the VM, the next step is to install Ubuntu Server. I initially used _Ubuntu Server 24.04.4 LTS_ because that was the ISO image I had available. I upgraded to Ubuntu Server 26 a little later.
1. Update to the new installer.
2. Keyboard layout: `English (US)`.
3. Installation type: `Ubuntu Server` (only).

As with the previous section, you can find a detailed step-by-step guide **[there](https://github.com/MikeMilenk/Deploying-Linux-Server)**. I've included the most important information here.

### 2.1 Network Configuration

- Proxy: `Default` (leave empty).
- Mirror: Auto-detect, then select **Done**.
- DHCPv4 address: `192.168.1.229/24` (entered manually). I assigned a static IP address to the future Jellyfin server: `192.168.1.229`.

> Before choosing the address, I opened my router's web interface and checked its DHCP range. My router assigns addresses from `192.168.1.100` to `192.168.1.249`. Addresses from `192.168.1.1` to `192.168.1.99` are outside this range and are not automatically assigned by DHCP.

![Routers DHCP Range](https://github.com/MikeMilenk/Adguard-Home-Deployment/blob/4881549e8657d88b17f935b7cd6c496f851c9bbc/images/1.2.3%20-%20Routers%20DHCP%20Range.png)

### 2.2 Storage Configuration

- Use the entire 64 GB virtual disk.
- LVM group: `Disabled`

> [!CAUTION]
> The dedicated media HDD will be configured separately later. Do not format it during the Ubuntu installation!

Then create a username and password and skip Ubuntu Pro option. Install OpenSSH server, snaps leave the default. Start the Ubuntu Server installation and reboot the virtual machine once the installation is complete.

After installation, remove the ISO image so the VM boots from its virtual disk instead: **VM** → **Hardware** → **CD/DVD Drive** → **Remove**

## 3. Attach and Configure the Media HDD

My media server uses a dedicated physical HDD instead of storing movies and TV shows on the virtual system disk.

You can add the disk: **VM** → **Add** → **Hard Disk** → select **Storage** and **Size**

> My setup was a little more complicated because I had one physical 8 TB HDD that I wanted to share between multiple VMs. I decided to split the drive into 3 separate partitions, each intended for a different purpose and VM.

### 3.1 Prepare the HDD on the Proxmox Host

Before making any changes, identify the correct physical disk on the Proxmox host. Check its model, capacity, filesystem, and UUID:

```bash
lsblk -f
```

Since I wanted to use one physical HDD across multiple VMs, I first had to back up its existing data and partition the drive into separate partitions. Each partition could then be assigned to a different VM.

### 3.2 Attach a Disk Partition to the VM

The process of adding a physical disk or an individual partition to a VM is essentially the same. You just need to identify the correct device path, whether it refers to the entire disk or a specific partition.

First, identify the partition you want to assign to the VM:

```bash
lsblk -o NAME,SIZE,FSTYPE,LABEL,MODEL
```

![Identifying Disk ID](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/5ca901424e53eb0c0ddad609af520a1ffb9acf33/images/3.2.1%20-%20Identify%20partition.png)

In the screenshot above, we can see the disk model (WDC WD8002...), which helps us identify the correct drive.

Since our HDD is split into multiple partitions, we also need to identify which specific partition we want to assign to the Jellyfin VM:

```bash
ls -l /dev/disk/by-id/ | grep WDC
```

This filters the list of disk identifiers using `grep` and displays entries containing `WDC`, the first few characters of our disk model.

Look for the entry corresponding to the partition you want to use. Partition identifiers typically end with `-part1`, `-part2`, and so on. My partition is `-part2`.

![Identify Disk Partition](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/5ca901424e53eb0c0ddad609af520a1ffb9acf33/images/3.2.2%20-%20Identify%20partition.png)

To pass your physical disk or an individual partition to a VM, use a stable identifier from `/dev/disk/by-id/` rather than relying on a device name such as `/dev/sde`. For example, to attach a partition to VM `113`, use:

```bash
qm set 113 --scsi1 /dev/disk/by-id/<disk-id>-partX,backup=0
```

Replace `<disk-id>-partX` with the actual identifier of your HDD partition.

In my case, the command was:

```bash
qm set 113 --scsi1 /dev/disk/by-id/ata-WDC_WD8002FZWX-00BKUA0_WD-AC07HXLL-part2,backup=0
```

> [!TIP]
> `scsi1` was the next available SCSI slot, so I used it to attach the additional partition. The existing system disk remains connected through `scsi0`.
>
> You can check which SCSI slots are already in use by opening your VM → Hardware. Look for existing Hard Disk entries (such as `scsi0`, `scsi1`, etc.). Use the next available SCSI slot when attaching an additional disk or partition.

![Verifying available SCSI slots](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/3e366f22550303773f6223662f4aeceb14aa113a/images/3.2.3%20-%20Verifying%20available%20SCSI%20slots.png)

After attaching the partition, start the VM and verify that Ubuntu detects the new device.

```bash
lsblk -f
```

![Detecting new disk on VM](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/f95987a30635674026c55dace2ecd67ee89c3ef5/images/3.2.4%20-%20Detecting%20new%20HDD.png)

In my actual deployment, the media disk appeared inside Ubuntu as `/dev/sdb`.

> [!NOTE]
> `/dev/sdb` is the device name observed inside my VM. Always check your own output before running disk commands. In my setup, the Ubuntu system disk appeared as `/dev/sda`, while the attached media disk appeared as `/dev/sdb`. Your device names may be different.

### 3.3 Create a new Mount Point

Create a directory that will be used as the mount point:

```bash
sudo mkdir -p /mnt/jellyfin
```

### 3.4 Configure Automatic Mounting

To make sure the media disk is mounted automatically whenever Ubuntu starts, we need to add an entry to `/etc/fstab`.

First, find the **UUID** of your media disk. We can find it using `lsblk -f`, just as we did earlier, where our UUID was also visible.

However, I prefer to filter the output to show only the info I need instead of cluttering the terminal with unnecessary details. That's why I used:

```bash
lsblk -o NAME,LABEL,FSTYPE,UUID
```

![Finding Disk UUID](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/1857f41aef67cac7f258051755fda86fcdf6330b/images/3.4.1%20-%20Find%20Disk%20UUID.png)

Open the `fstab` file:

```bash
sudo nano /etc/fstab
```

Add the following line, replacing <your disk UUID> with the actual UUID of your media disk:

```text
UUID=<your disk UUID> /mnt/jellyfin ext4 defaults,nofail 0 2
```

In my case, the entry looks like this:

```text
UUID=4bfaa8e7-5863-440c-970f-3508d8d18a57 /mnt/jellyfin ext4 defaults,nofail 0 2
```

![Adding UUID to fstab](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/6e626fa6aefe51473858d972d1ffbb0587e5622d/images/3.4.2%20-%20Adding%20UUID%20to%20fstab.png)

Save the file and exit the editor.

Now test the configuration without rebooting:

```bash
sudo mount -a
```

If the command produces no output, it means no errors were reported, which is a good sign.

Verify that the disk is mounted:

```bash
findmnt /mnt/jellyfin
```

If the command shows the media disk mounted at `/mnt/jellyfin`, the configuration is working.

![Verifying disk mount](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/21b12e65a4958d23d6ca69b786140618e284a522/images/3.4.3%20-%20Verifying%20disk%20mount.png)

### 3.5 Configure VM Automatic Startup in Proxmox

Finally, make sure the Jellyfin VM starts automatically whenever the Proxmox host reboots.

In the Proxmox interface:

**VM 113 → Options → Start at boot:** `Yes`

![Start at Boot option](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/482b1732fa0bb3a46ee1a2bde3522675353a8b20/images/3.5%20-%20Start%20at%20Boot.png)

## 4. Jellyfin Installation

I'll install Jellyfin directly on Ubuntu Server rather than running it inside a Docker container. Both installation methods are perfectly fine, so choose whichever approach works best for your setup.

I chose this approach because Jellyfin is the main media server, and running it as a native system service keeps its installation and management straightforward. Docker is used separately for the **"ARR"** media automation  tools (Prowlarr, Radarr, Sonarr).

> I configured SSH access to my VM in advance, so you'll notice that all terminal screenshots in this guide were taken on my iMac.
>
> The reason is simple: Proxmox doesn't allow me to copy and paste commands directly into its VM console, so I decided to work around this by using SSH instead.
>
> I also find it much more convenient to troubleshoot and manage my systems from my phone using Termius rather than the Proxmox web interface.
>
>I won't cover SSH setup in this guide, but once I publish a separate guide about it, I'll add a link here.

### 4.1 Preparing for the Installation

> I followed the [official installation guide](https://jellyfin.org/docs/general/installation/linux/) for Ubuntu.

First, lets update the package list and install **curl**, which we'll use to download the installation script:

```bash
sudo apt update
sudo apt install curl
```

We'll also use **sha256sum** to verify its integrity. It's included with Ubuntu by default as part of the `coreutils` package. Check whether it's installed by running:

```bash
sha256sum --version
```

![my SHAsum version](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/f92782921cb8182e832e4ad6a6241ffdde43554d/images/4.1%20-%20shasum%20version.png)

If it's missing, install it:

```bash
sudo apt install coreutils
```

### 4.2 Download and Install Jellyfin

Download Jellyfin installation script and its checksum file, then verify the download:

```bash
curl -s https://repo.jellyfin.org/install-debuntu.sh -O && \
curl -s https://repo.jellyfin.org/install-debuntu.sh.sha256sum -O && \
sha256sum -c install-debuntu.sh.sha256sum
```

If everything is correct, you should see: `install-debuntu.sh: OK`

Run the script with administrator privileges. It will configure the official Jellyfin repository and install Jellyfin along with its required packages:

```bash
sudo bash install-debuntu.sh
```

> [!TIP]
> After verifying the checksum and completing the installation, I removed the downloaded installation files to keep my home directory clean. This step is optional and does not affect Jellyfin:
>
> ```bash
> rm install-debuntu.sh install-debuntu.sh.sha256sum
> ```

### 4.3 Start and Enable the Service

Enable **Jellyfin** to start automatically at boot and start the service:

```bash
sudo systemctl enable --now jellyfin
```

Check its status:

```bash
sudo systemctl status jellyfin
```

In my case, Jellyfin was active and running successfully, and I could access its Web Interface using my local IP address and port `8096`.

![Jellyfin Status](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/f1eafa90921e8cf1844a72b387b7dc1c0f71726c/images/4.3%20-%20Jellyfin%20Status.png)

### 4.4 Initial Web Interface Configuration

> You can find a more detailed walkthrough of the Setup Wizard in the [official Jellyfin guide](https://jellyfin.org/docs/general/post-install/setup-wizard/).

Open a web browser on another device connected to your LAN by typing given IP and port `8096` which is default one. In my case it was: `192.168.1.229:8096`

On the first visit, Jellyfin will display a welcome screen and launch the initial Setup Wizard. This setup consists a few simple steps (click each section to see the details):

<details>
<summary><strong>1. Display Language</strong></summary>

Select your preferred language for the rest of the setup.
   
![Jellyfin Welcome Window](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/f1eafa90921e8cf1844a72b387b7dc1c0f71726c/images/4.4.1%20-%20Jellyfin%20Welcome%20Window.png)

</details>

<details>
<summary><strong>2. Administrator Account</strong></summary>

Create your administrator username and password.

![Jellyfin Admin Creds Setup](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/f1eafa90921e8cf1844a72b387b7dc1c0f71726c/images/4.4.2%20-%20Jellyfin%20Admin%20Creds%20Setup.png)

</details>

<details>
<summary><strong>3. Media Libraries</strong></summary>

Skip this step for now. We will create the required media folder structure and add the libraries manually in the next section.

![Jellyfin Media Libraries Setup](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/f1eafa90921e8cf1844a72b387b7dc1c0f71726c/images/4.4.3%20-%20Jellyfin%20Media%20Libraries%20Setup.png)

</details>

<details>
<summary><strong>4. Medatada Language</strong></summary>

Select a preferred language and region for metadata fetching as the server-wide default.

![Jellyfin Metadata Language](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/bb7b276e7bb2d4cac51ea424fba717cb8e217ff4/images/4.4.4%20-%20Jellyfin%20Metadata%20Language.png)

</details>

<details>
<summary><strong>5. Networking</strong></summary>

I left all settings at their default values. This section includes port mapping and additional network configuration options. For remote access, I'll install Tailscale directly on this Ubuntu Server which is simpler and more secure way to access Jellyfin remotely.

![Jellyfin Networking Settings](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/bb7b276e7bb2d4cac51ea424fba717cb8e217ff4/images/4.4.5%20-%20Jellyfin%20Networking%20Settings.png)

</details>

Once you've done, you can sign in using your administrator credentials.

![Jellyfin Login Page](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/2c1e25f9537b11c7fb5cb1946b1443380718fcf5/images/4.4.4%20-%20Jellyfin%20Login%20Page.png)

### 4.5 Creating the Media Folder Structure

In my setup, I created the following directory structure on the media drive:

```text
/mnt/jellyfin/
├── downloads/
│   ├── complete/
│   └── incomplete/
├── media/
│   ├── movies/
│   ├── music/
│   ├── tv/
```

![Media Libraries Structure](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/1f0578efe0a84ae09cd0237f327888f97dceba1d/images/4.5%20-%20Media%20Libraries%20Structure.png)
 
To create these directories, run:

```bash
sudo mkdir -p /mnt/jellyfin/{downloads/{complete,incomplete},media/{movies,music,tv}}
```

This command creates the same directory structure as mine.

> **Setting Folder Permissions**
>
> To ensure **Jellyfin** and the automation tools can access the media folders, run:
>
> ```bash
> sudo chown -R mike:1000 /mnt/jellyfin
> sudo find /mnt/jellyfin -type d -exec chmod 2775 {} \;
> sudo find /mnt/jellyfin -type f -exec chmod 664 {} \;
> ```
>
> This sets you as the owner and grants group `1000` read and write access to the media files and folders.


### 4.6 Adding Media Libraries to Jellyfin

Open the Jellyfin Web Interface and log in. You'll see an empty page.

![Jellyfin Empty Page](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/cd7a176ab9d6c0012ba456298394aaf916f77a23/images/4.6%20-%20Jellyfin%20Empty%20Page.png)

Go to `Dashboard` → Open `Libraries` → Click `Add Media Library`.

![Jellyfin Libraries](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/93c610b5ed22449b4f9b7badda9fc7cf2048d23a/images/4.6.2%20-%20Jellyfin%20Libraries.png)

| Setting | Value |
|---|---|
Content Type: | `Movies`
Display Name: | I named as `Movies`

Click the **`+`** button and enter the media folder path: `/mnt/jellyfin/media/movies`

![Adding Movies Media Folder](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/93c610b5ed22449b4f9b7badda9fc7cf2048d23a/images/4.6.3%20-%20Adding%20Movies%20Media%20Folder.png)

Jellyfin will now scan the selected folders and add any available media files to your libraries.

Repeat the same process for the TV Shows:
| Setting | Value |
|---|---|
Content Type: | `Shows`
Display Name: | I named as `Shows`
Media folder path: | `/mnt/jellyfin/media/tv`

### 4.7 Checking the Libraries

Open the Jellyfin home page and make sure that your newly created libraries are visible.

At this stage, the libraries will be empty because we haven't added any movies or TV shows yet. This is expected.

## 5. Installing Docker

Before deploying the media automation tools, we need to install Docker and Docker Compose.


### 5.1 Installing Docker and Docker Compose

```bash
sudo apt update
sudo apt install docker.io docker-compose-v2 -y
```

### 5.2 Enabling Docker

Enable Docker to start automatically at boot and start the service:

```bash
sudo systemctl enable --now docker
```

### 5.3 Verifying the Installation

Check the installed versions:

```bash
sudo docker --version
sudo docker compose version
```

![Docker Version](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/5e25e8f9405128993f3b0c4d52a777a740a7ac7d/images/5.3.1%20-%20Docker%20Version.png)

Check that Docker is running:

```bash
sudo systemctl status docker
```

![Docker Status](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/5e25e8f9405128993f3b0c4d52a777a740a7ac7d/images/5.3.2%20-%20Docker%20Status.png)

If the service shows `enabled` and `active (running)`, Docker is configured to start automatically at boot and is currently running correctly.

## 6. Media Automation Tools Deployment

Here we'll  deploy and configure the ***ARR** media automation tools (**Radarr**, **Sonarr**, and **Prowlarr**) and connect them with **Jellyfin** and later with **qBittorrent**. This will allow the tools to work together to automate media downloads and organize your library.

The basic deployment process is identical for all these tools. I'll cover the differences later, when configuring some of them to run through the VPN.

> I chose `/opt` directory to keep all application files and configs organized in one place, separate from the OS and media storage.

### 6.1 Sonarr Deployment

**Sonarr** is a media management tool that automates the process of finding, downloading, and organizing **TV shows**. I'll run **Sonarr** in a Docker container.

#### 6.1.1 Creating Sonarr Configuration Directory

First, create a directory for Sonarr and its configuration files under `/opt`:

```bash
sudo mkdir -p /opt/sonarr/config
```

#### 6.1.2 Creating Sonarr Docker Compose File

Navigate to the Sonarr directory and edit `docker-compose.yml` using nano:

```bash
cd /opt/sonarr
sudo nano /opt/sonarr/docker-compose.yml
```

Add the following configuration:

```yaml
services:
  sonarr:
    image: lscr.io/linuxserver/sonarr:latest
    container_name: sonarr
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=Etc/UTC
    volumes:
      - /opt/sonarr/config:/config
      - /mnt/jellyfin:/data
    ports:
      - 8989:8989
    restart: unless-stopped
```

![Sonarr Docker Compose File](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/039564adae0c984cda3fcd746f093989107070db/images/6.1.2.1%20-%20Sonarr%20-%20Create%20Docker%20Compose%20file.png)

Save and exit the configuration file..

<details>
<summary><strong>Source</strong></summary>

[LinuxServer.io - Sonarr Docker Compose Guide](https://docs.linuxserver.io/images/docker-sonarr/#docker-compose-recommended-click-here-for-more-info)

![Sonarr Docker Compose File Documentation](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/039564adae0c984cda3fcd746f093989107070db/images/6.1.2.2%20-%20Sonarr%20-%20Docker%20Compose%20file%20documentation.png)
</details>

#### 6.1.3 Starting the Sonarr Container

You should currently be in the Sonarr directory `/opt/sonarr`. If not, navigate to it and start the container in detached mode (`-d`):

```bash
cd /opt/sonarr && sudo docker compose up -d
```

![Start Sonarr Docker Container](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/85904174b34f10f414bf9d75843c87264a0b817b/images/6.1.3%20-%20Start%20Sonarr%20container.png)

> [!TIP]
> `docker compose up` creates and starts the container using the configuration in `docker-compose.yml`. `-d` runs the container in the background, allowing it to continue running after you close the terminal. Docker will automatically download the Sonarr image if it is not already available locally.

#### 6.1.4 Accessing the Sonarr Web Interface

All media automation tools are accessible using the same server IP address (`192.168.1.229` in my case). Only the port number changes depending on which application you want to access.

Sonarr uses port **`8989`** by default, as specified in its Docker Compose configuration:

![Sonarr Default Port](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/31701f9273d0d1aadf1c159920ac92a73c83b498/images/6.1.4.1%20-%20Sonarr%20default%20port.png)

Open a browser and go to `http://{your_ip_here}:8989`
My Sonarr is accessible at `http://192.168.1.229:8989`

#### 6.1.5 Initial Authentication Setup

On the first launch, Sonarr may prompt you to configure authentication.

Choose `Forms` as the Authentication Method, then create a **username** and **password** to secure access to the Sonarr Web UI. After completing auth setup, the Sonarr Web UI will open. It looks similar to the screenshot below.

![Sonar Web UI](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/ecd7d9fc44c3ff5ba70feb95b0bdcb565f0e8043/images/6.1.4.2%20-%20Sonarr%20Web%20UI.png)

> At this stage, **Sonarr** has been successfully deployed. We'll now move on to deploying the remaining ***ARR** tools.

Once all containers are deployed and running properly, we will proceed with configuring each application and integrating them with one another.

### 6.2 Radarr Deployment

**Radarr** is another media management tool that helps automate movie downloads and keeps your movie library organized. 


#### 6.2.1 Creating Radarr Configuration Directory

Create a directory for Radarr configuration files:

```bash
sudo mkdir -p /opt/radarr/config
```

#### 6.2.2 Creating Radarr Docker Compose File

```bash
cd /opt/radarr
sudo nano docker-compose.yml
```

Add the following configuration:

```yaml
services:
  radarr:
    image: lscr.io/linuxserver/radarr:latest
    container_name: radarr
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=Etc/UTC
    volumes:
      - /opt/radarr/config:/config
      - /mnt/jellyfin:/data
    ports:
      - 7878:7878
    restart: unless-stopped
```

> As we can see, **Radarr** is configured to use port `7878` by default.

![Radarr Docker Compose File](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/210dbeeac829df99d6f4cc2402b5b051e62e7202/images/6.2.2.1%20-%20Radarr%20-%20%20Create%20Docker%20Compose%20file.png)

<details>
<summary><strong>Source</strong></summary>

[LinuxServer.io - Radarr Docker Compose Guide](https://docs.linuxserver.io/images/docker-radarr/#docker-compose-recommended-click-here-for-more-info)

![Radarr Docker Compose File Documentation](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/210dbeeac829df99d6f4cc2402b5b051e62e7202/images/6.2.2.2%20-%20Radarr%20-%20Docker%20Compose%20file%20documentation.png)
</details>

#### 6.2.3 Starting the Radarr Container

Before starting the Radarr container, make sure you are in the `/opt/radarr` directory. If not, navigate there first.

```bash
cd /opt/radarr && sudo docker compose up -d
```

![Start Radarr Docker Container](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/655671215c1e07855b226d776b58e21c17a183d3/images/6.2.3%20-%20Start%20Radarr%20Container.png)

> Docker will automatically download the **Radarr** image if it's not already available locally.

#### 6.2.4 Accessing the Radarr Web Interface

As mentioned earlier, **Radarr** uses port **`7878`** by default.

Open a browser and go to `http://{your_ip_here}:7878`
My Radarr is accessible at `http://192.168.1.229:7878`

Similar to **Sonarr**, you'll be greeted with an initial authentication setup screen. The process is identical: choose `Forms` as the Authentication Method, create a **username** and **password** that you'll use for future logins to the Radarr Web UI.

![Radarr Authentication Setup](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/138b9d13ec23babb2c3825be113a0dee2109a8d1/images/6.2.4.1%20-%20Radarr%20Auth%20Setup.png)

After completing the authentication setup, the Radarr Web UI should open.

![Radarr Web UI](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/348de08061011c04b82b248c2fe37f46aea9b285/images/6.2.4.2%20-%20Radarr%20Welcome%20page.jpg)

### 6.3 Prowlarr Deployment (Basic Setup)

**Prowlarr** manages indexers (torrent trackers and other sources) and connects them to **Sonarr** and **Radarr**. Instead of configuring indexers separately in each application, we manage them centrally through **Prowlarr**.

**Prowlarr** can be deployed in 2 ways:

| Deployment Method | Description |
|---|---|
| [**1. Deploy Prowlarr in a separate Docker Compose project**](#631-creating-prowlarr-configuration-directory)| Create a dedicated directory, such as `/opt/prowlarr`, and manage it using its own `docker-compose.yml`, just like Sonarr and Radarr. **Prowlarr** runs in its own container without routing its traffic through a VPN. |
| [**2. Deploy Prowlarr in existing qBittorrent Compose Project**](#67-prowlarr-deployment-vpn-routed-setup) | Add **Prowlarr** as another service to `/opt/qbittorrent/docker-compose.yml`. **Prowlarr** runs alongside **qBittorrent** and routes its network traffic through the VPN. |

> [!IMPORTANT]
> This section describes Option 1 – the standalone Prowlarr deployment, which runs in its own Docker container without a VPN.
>
> If you plan to route your entire media automation stack through a VPN (which is highly recommended), you can skip this section.
>
> I chose Option 2 and will deploy Prowlarr inside the existing qBittorrent Docker Compose project later in this guide. First, we need to configure the VPN and connect qBittorrent to it. We will do this in the next section. Once everything is set up, we can then add Prowlarr and route its traffic through the same VPN.

#### 6.3.1 Creating Prowlarr Configuration Directory

<details>
<summary><strong>Show Prowlarr installation instructions</strong></summary>
  
```bash
sudo mkdir -p /opt/prowlarr/config
```

#### 6.3.2 Creating Prowlarr Docker Compose File

```bash
cd /opt/prowlarr
sudo nano docker-compose.yml
```

Add the following configuration:

```yaml
services:
  prowlarr:
    image: lscr.io/linuxserver/prowlarr:latest
    container_name: prowlarr
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=Etc/UTC
    volumes:
      - /opt/prowlarr/config:/config
    ports:
      - 9696:9696
    restart: unless-stopped
```

> **Prowlarr** is configured to use port `9696` by default.

![Prowlarr Docker Compose File](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/b0652d7401497987df6c6fd5626774778bb35bcc/images/6.3.2.1%20-%20Prowlarr%20-%20Create%20Docker%20Compose%20file.png)

<details>
<summary><strong>Source</strong></summary>

[LinuxServer.io - Prowlarr Docker Compose Guide](https://docs.linuxserver.io/images/docker-prowlarr/#docker-compose-recommended-click-here-for-more-info)

![Prowlarr Docker Compose File Documentation](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/b0652d7401497987df6c6fd5626774778bb35bcc/images/6.3.2.2%20-%20Prowlarr%20-%20Docker%20Compose%20file%20documentation.png)
</details>

#### 6.3.3 Starting the Prowlarr Container

Again, make sure you are in the `/opt/prowlarr` directory. If not, navigate there first.

```bash
cd /opt/prowlarr
sudo docker compose up -d
```

![Start Prowlarr Docker Container](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/66e7c4959057c172c138f8f2560fdd483e0d17b2/images/6.3.3%20-%20Start%20Prowlarr%20Docker%20Container.png)

> Docker Compose will automatically pull the **Prowlarr** image if it isn't already available locally.

#### 6.3.4 Accessing the Prowlarr Web Interface

We know that **Prowlarr** uses port **`9696`** by default.

Go to `http://{your_ip_here}:9696`
My Prowlarr is accessible at `http://192.168.1.229:9696`

The initial authentication setup when accessing the **Prowlarr** Web UI is identical to the previous tools.

![Prowlarr Authentication Setup](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/f1747f775fb0a5cd341a4f9c87ed5df5be6048c8/images/6.3.4%20-%20Prowlarr%20Auth%20Setup.png)

</details>

### 6.4 qBittorrent Deployment

**qBittorrent** is a torrent client that downloads movies, TV shows, and other files from the internet using torrent links through the BitTorrent peer-to-peer (P2P) network.

> This section covers the basic setup without a VPN based on the [official documentation](https://docs.linuxserver.io/images/docker-qbittorrent/) and configure access to its Web UI.
>
> In the next chapter, we will introduce **Gluetun** and will move on to a more customized setup of our infrastructure, focusing on protecting our public IP address.

#### 6.4.1 Creating qBittorrent Configuration Directory

```bash
sudo mkdir -p /opt/qbittorrent/config
```

#### 6.4.2 Creating qBittorrent Docker Compose File

```bash
cd /opt/qbittorrent
sudo nano docker-compose.yml
```

Add the following configuration:

```yaml
services:
  qbittorrent:
    image: lscr.io/linuxserver/qbittorrent:latest
    container_name: qbittorrent

    environment:
      - PUID=1000
      - PGID=1000
      - UMASK=002
      - TZ=Etc/UTC
      - WEBUI_PORT=8080
      - TORRENTING_PORT=6881

    volumes:
      - /opt/qbittorrent/config:/config
      - /mnt/jellyfin:/data

    ports:
      - "8080:8080/tcp"
      - "6881:6881/tcp"
      - "6881:6881/udp"

    restart: unless-stopped
```

Here **qBittorrent** uses its own network and connects directly to the internet without VPN.

> **qBittorrent** is configured to use port `8080` by default.
>
> `6881` – port for incoming BitTorrent connections.
>
> `/opt/qbittorrent/config` – stores container configuration.
>
> `/mnt/jellyfin:/data` – provides access to the media HDD.
>
> `PUID` and `PGID` – specify the user and group IDs (1000).

![qBittorrent Docker Compose File](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/6c39365c2caec822cceeacc90694c30a62f5df0e/images/6.4.2.1%20-%20qBittorent%20-%20Create%20Docker%20Compose%20file.png)

<details>
<summary><strong>Source</strong></summary>

[LinuxServer.io - qBittorrent Docker Compose Guide](https://docs.linuxserver.io/images/docker-qbittorrent/#docker-compose-recommended-click-here-for-more-info)

![qBittorrent Docker Compose File Documentation](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/caf6adb6facb422dd2c168bb46a7a28629c8b864/images/6.4.2.2%20-%20qBittorrent%20-%20Docker%20Compose%20file%20documentation.png)
</details>

#### 6.4.3 Starting the qBittorrent Container

```bash
cd /opt/qbittorrent && sudo docker compose up -d
```

![Start qBittorrent Docker Container](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/128133326edd1b45adce94a07f68ac3d2bc68b2f/images/6.4.3%20-%20Start%20qBittorrent%20Container.png)

#### 6.4.4 Accessing the qBittorrent Web Interface

Since **qBittorrent** uses port **`8080`** by default.

Go to `http://{your_ip_here}:8080`
My qBittorrent is accessible at `http://192.168.1.229:8080`

Even on your first access to the qBittorrent Web UI, you'll be prompted to enter a username and password.

![qBittorrent Login Page](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/16d3519620a3e9a4d48ae679fb4a68fe8aed6941/images/6.4.4.1%20-%20qBittorrent%20Login%20Page.png)

To retrieve the temporary credentials, run:

```bash
docker logs qbittorrent
```

At the bottom of the output, look for the `administrator username` and `administrator password`. Use the displayed credentials to log in to the Web UI.

![qBittorent temp credentials](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/16d3519620a3e9a4d48ae679fb4a68fe8aed6941/images/6.4.4.2%20-%20qBittorent%20temp%20credentials.png)

#### 6.4.5 Configuring New Credentials and Download Paths

First, change the temporary Web UI credentials to your own username and password.

Navigate to `Tools` → `Options` → `Web UI` → `Authentication` → `User` and update the `Username` and `Password`.

Next, configure the download paths to match our directory structure:

- Default Save Path: `/data/downloads/complete`
- Keep incomplete torrents in: `/data/downloads/incomplete`

![qBittorrent Download and Auth settings](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/b387dcdfeb8db415a3d3068763ace4e449b38383/images/6.4.4.3%20-%20qBittorrent%20-%20download%20and%20auth%20settings.png)

Don't forget to click `Save` to apply the changes.

The basic setup is now complete. However, for a more private and secure setup, I'll also provide my custom configuration, which includes: **Gluetun**, **FlareSolver**, and **WireGuard**.

### 6.5 Routing qBittorrent Through a VPN (Optional Advanced Setup)

In my configuration, **qBittorrent**, **Prowlarr**, and **FlareSolverr** share **Gluetun's** network stack, routing their traffic through the VPN connection.

#### 6.5.1 Creating Gluetun Configuration Directory

```bash
sudo mkdir -p /opt/gluetun
cd /opt/gluetun
```

#### 6.5.2 Configuring WireGuard

For this setup, I'll be using **Mullvad VPN** as my VPN provider.

> [!NOTE]
> One thing worth mentioning is that Mullvad doesn't support port forwarding. This may affect torrenting, as some peers may not be able to establish incoming connections to qBittorrent.
>
> However, this has not been a major issue in my setup. After approximately 1 month of use, I haven't noticed any significant problems. I don't really need port forwarding, as I can access the qBittorrent Web UI remotely, even outside my local network, using Tailscale.
>
> I may switch to a VPN provider that supports port forwarding in the future and update this guide accordingly.

First, we need to generate and download a **WireGuard configuration file** from our VPN provider.

<details>
<summary><strong>For those who use Mullvad, here's how I generated WireGuard configuration file.</strong></summary>

I performed this setup on a separate computer, since it has a graphical interface and a regular web browser, which makes the process more convenient.

1. Open the [Mullvad website](https://mullvad.net/).
2. Navigate to `Downloads` → `WireGuard configuration`.
   
  ![Mullvad Account page](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/0ec4d5281506586217fe2bdda937844436844a60/images/6.5.2.1%20-%20Mullvad%20-%20Generate%20WireGuard%20config.png)

4. Select `Linux` as the OS and click `Generate Key`.

  A WireGuard key will be generated, and additional configuration options will appear below it.
  
  ![Mullvad WireGuard config file generator](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/0ec4d5281506586217fe2bdda937844436844a60/images/6.5.2.2%20-%20Mullvad%20-%20Generate%20WireGuard%20config.png)

  > The private key shown in the screenshot is for demo purposes only. It's not a real production key and isn't used in an actual VPN connection.

6. Select an `exit location`.

   I chose a server in Romania. This was simply my personal preference based on the server location and its privacy reputation.
  
![Configuring Mullvad WireGuard file](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/0ec4d5281506586217fe2bdda937844436844a60/images/6.5.2.3%20-%20Mullvad%20-%20Generate%20WireGuard%20config.png)

8. Configure Content Blocking.

   I enabled only the **Malware** filter but left other filters disabled. While these options can block unwanted content, they may also interfere with certain websites and services by blocking domains that some applications rely on. Since I already use [AdGuard Home](https://github.com/MikeMilenk/Adguard-Home-Deployment.git) for DNS-level ad and tracker blocking in my homelab, I decided not to enable these additional filters here.

9. Once everything is configured, download the WireGuard configuration file.

   We'll use this file to configure Gluetun on our Jellyfin VM.

</details>

Once downloaded, transfer the file to your Linux server and place it in `/opt/gluetun/`. I transferred the file from my local computer to the server using SSH. Once I create a separate guide on how to set up SSH access I'll add a link to it here.

The downloaded WireGuard configuration file is saved in the `Downloads` folder on my Mac. To transfer it to the Linux server, I use `scp` over SSH:

```bash
scp /path/to/wireguard.conf username@server-ip:/home/username/
```

> My config file was named `ro-buh-wg-012.conf` and was saved in the `~/Downloads` folder on my Mac. Your file may have a different name or location, so adjust the command accordingly. This is what my command looked like:
> ```bash
> scp ~/Downloads/ro-buh-wg-012.conf mike@jellyfin:/home/mike/
> ```
> ![Transfer WireGuard file to Linux Server](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/defd68de1f1924e8fd279ee20e853054e98df2ae/images/6.5.2.4%20-%20Transfer%20WireGuard%20file%20to%20Linux%20Server.png)

Once transferred, move the WireGuard configuration file to the Gluetun `/opt` configuration directory and rename it to `wireguard.conf`:

```bash
sudo mv /home/mike/ro-buh-wg-012.conf /opt/gluetun/wireguard.conf
```

This file contains the WireGuard connection settings that **Gluetun** will use to establish the VPN connection. Set restrictive file permissions to ensure that only the file owner (`root`) can read and modify the WireGuard configuration file:

```bash
sudo chmod 600 /opt/gluetun/wireguard.conf
```

#### 6.5.3 Updating the Docker Compose File

Next, we'll update the existing qBittorrent Docker Compose configuration to add Gluetun and route qBittorrent's network traffic through the VPN. Navigate to the qBittorrent directory and open the existing Docker Compose file:

```bash
cd /opt/qbittorrent
nano docker-compose.yml
```

Before replacing the configuration, we'll make a backup of the current file just in case:

```bash
sudo cp docker-compose.yml docker-compose.yml.bak
```

![Backing up qBittorrent docker compose file](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/482d143fa0645d25c1aa37018fb6ebdaf1f5d85c/images/6.5.3.1%20-%20Backing%20up%20qBittorrent%20docker%20compose%20file.png)

Replace the existing contents of `docker-compose.yml` with the following configuration:

```yaml
services:
  gluetun:
    image: qmcgaw/gluetun:latest
    container_name: gluetun

    cap_add:
      - NET_ADMIN

    devices:
      - /dev/net/tun:/dev/net/tun

    volumes:
      - /opt/gluetun/wireguard.conf:/gluetun/wireguard/wg0.conf:ro

    environment:
      - VPN_SERVICE_PROVIDER=custom
      - VPN_TYPE=wireguard
      - TZ=Etc/UTC
      - FIREWALL=on
      - FIREWALL_INPUT_PORTS=8080

    ports:
      - "8080:8080/tcp"

    restart: unless-stopped

  qbittorrent:
    image: lscr.io/linuxserver/qbittorrent:latest
    container_name: qbittorrent

    network_mode: "service:gluetun"

    depends_on:
      gluetun:
        condition: service_healthy

    environment:
      - PUID=1000
      - PGID=1000
      - UMASK=002
      - TZ=Etc/UTC
      - WEBUI_PORT=8080
      - TORRENTING_PORT=6881

    volumes:
      - /opt/qbittorrent/config:/config
      - /mnt/jellyfin:/data

    restart: unless-stopped
```

Save and exit.

Here all **qBittorrent** network traffic routes through **Gluetun** using **WireGuard VPN**. **Gluetun** also acts as a kill switch, blocking traffic if the VPN connection drops.


<details>
<summary><strong>What Changed in this qBittorrent Configuration</strong></summary>

For clarity, each service is highlighted in a different color in the screenshots.

We added the **Gluetun** service (pink) to handle the VPN connection.

In the **qBittorrent** configuration (blue), we removed its port settings and moved the `8080/tcp` port mapping to **Gluetun**. We also added `network_mode: "service:gluetun"` so **qBittorrent** uses **Gluetun's** network and routes its traffic through the VPN.


![Changes in the qBittorrent docker compose file](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/19632abf31f79e793a71335a6d6a90ff26d8040b/images/6.5.3.2%20-%20New%20changes%20in%20the%20qBittorrent%20docker%20compose%20file.png)

</details>

<details>
<summary><strong>Documentation Sources</strong></summary>

This setup is a combination of several guides and official documentation and was adapted to fit my own infrastructure and requirements:

| Documentation | Purpose |
|---|---|
[Custom WireGuard Configuration](https://github.com/qdm12/gluetun-wiki/blob/main/setup/providers/custom.md) | Configuring a custom WireGuard VPN connection. |
[WireGuard Options](https://github.com/qdm12/gluetun-wiki/blob/main/setup/options/wireguard.md) | Configuring the WireGuard configuration file path. |
[Firewall Options](https://github.com/qdm12/gluetun-wiki/blob/main/setup/options/firewall.md) | Configuring firewall rules and network access. |
[Docker Compose Guide](https://gluetun.org/guides/docker-compose/) | Routing other Docker containers through Gluetun. |
[qBittorrent Docker Documentation](https://docs.linuxserver.io/images/docker-qbittorrent/) | Configuring the qBittorrent container, environment variables, ports, and volume mappings. |

</details>

Before starting the containers, validate the Compose file:

```bash
docker compose config
```

If the configuration is valid, Docker Compose will display the parsed configuration without reporting any errors.

#### 6.5.4 Starting updated qBittorrent Container

```bash
sudo docker compose up -d
```

> If you started the qBittorrent container in the previous step, running this command again will update its configuration based on the modified `docker-compose.yml` file. Docker Compose will recreate the container if necessary.

![Verifying containers status](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/bffdd6f7bf37d514cdbe6b539b708fc47eb754f0/images/6.5.4%20-%20Verifying%20containers%20status.png)

As you can see, Docker Compose has started 2 containers: **qBittorrent** and **Gluetun**. Gluetun was automatically deployed alongside qBittorrent because it is defined as a separate service in the same Docker Compose file. qBittorrent depends on Gluetun and uses its network stack to route all network traffic through the VPN connection.

> In my case, the containers have already been running for about a week. The main thing you have to see is that their status is **UP**.

### 6.5.5 Verifying the VPN Connection

Lets check the **Gluetun** logs to verify that the VPN connection was established successfully and identify any potential errors.

To avoid displaying the entire log, use `--tail 20` to show only the last 20 lines:

```bash
sudo docker logs --tail 20 gluetun
```

![Gluetun logs](﻿https://github.com/MikeMilenk/Jellyfin-Deployment/blob/3c250e30c63f76be3095daef1ada16520e708252/images/6.5.5.1%20-%20Gluetun%20logs.png)

As we can see, WireGuard successfully established a connection to Mullvad VPN through port **51820** and was assigned the public IP address **135.136.63.121**.

We can also check the external IP address from inside the Gluetun container. The returned IP should belong to the Mullvad VPN connection, not your regular home internet connection.

```bash
sudo docker exec gluetun wget -qO- https://am.i.mullvad.net/ip
```

![Gluetun external IP](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/9ec23f701b4826d04081d52a0ab09ce4db337423/images/6.5.5.2%20-%20Gluetun%20external%20IP.png)

#### 6.5.6 Testing the Kill Switch

A **Kill Switch** is a security feature that prevents network traffic from reaching the internet outside the VPN connection. If the VPN connection drops or becomes unavailable, the firewall blocks internet traffic to prevent the real public IP address from being exposed.

In our setup, it's built into Gluetun and was enabled automatically when we added the following environment variable to the Docker Compose configuration:

```yaml
- FIREWALL=on
```

This enables Gluetun's built-in firewall, which acts as a Kill Switch by preventing traffic from bypassing the VPN tunnel.

![Gluetun's Kill Switch](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/430b407b0e22d40d24a6019413dfcd3ac830ced7/images/6.5.5.3%20-%20Gluetun's%20Kill%20Switch.png)

We will now test whether the **Kill Switch** prevents **qBittorrent** from accessing the internet when **Gluetun** is stopped.

1. **Stop Gluetun to simulate a VPN connection interruption:**

   ```bash
   sudo docker stop gluetun
   ```

2. **Test internet connectivity from qBittorrent:**

    ```bash
    sudo docker exec qbittorrent ping -c 3 1.1.1.1
    ```
    or
    ```bash
    sudo docker exec qbittorrent wget -T 5 -qO- https://google.com
    ```

    If the Kill Switch is working correctly, the request should fail or time out. This confirms that qBittorrent cannot access the internet without the VPN connection.

   You can verify that Gluetun has stopped by running:

   ```bash
   sudo docker ps -a
   ```

   ![Stopped Gluetun container](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/87d3f1bc74913d86f000818431585b03938ce562/images/6.5.6.1%20-%20Stop%20Gluetun%20container.png)

   You may also notice that the qBittorrent Web UI is no longer accessible.

4. **Restore the VPN connection and verify that qBittorrent can access the internet again**

   ```bash
   sudo docker start gluetun
   ```

   Once Gluetun is healthy, verify the connection from inside qBittorrent:

   ```bash
    sudo docker exec qbittorrent ping -c 3 1.1.1.1
    ```
    ...or check your public IP address: 
    ```bash
    sudo docker exec qbittorrent wget -qO- https://api.ipify.org
    ```

    ![Started Gluetun Container](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/87d3f1bc74913d86f000818431585b03938ce562/images/6.5.6.2%20-%20Start%20Gluetun%20Container.png)

    If the command returns your public VPN IP address, qBittorrent is successfully accessing the internet through Gluetun, and the connection has been restored.

> P.S. If you experience internet connectivity issues in qBittorrent even after restarting Gluetun and its being up, the dependent containers may still be attached to the old network namespace. To restore connectivity, recreate the dependent containers:
> ```bash
> sudo docker compose up -d --force-recreate --no-deps qbittorrent prowlarr flaresolverr
> ```
> This reconnects the dependent containers to Gluetun's current network namespace without restarting Gluetun itself.
>
> Next, I'll explain the issue in more detail and show how to fix it using an automation script, so you don't have to manually recreate the dependent containers every time Gluetun restarts.

#### 6.5.7 Troubleshooting: No Internet Access After Restarting Gluetun

<details>
<summary><strong>Show Troubleshooting Steps</strong></summary>

**Automatic Recovery After Gluetun Restart**

Even though I restarted the Gluetun container and all containers showed a `healthy` status, internet access was still unavailable.

I used the following commands to check the network namespace IDs of my containers:

```bash
sudo readlink /proc/$(sudo docker inspect -f '{{.State.Pid}}' gluetun)/ns/net
sudo readlink /proc/$(sudo docker inspect -f '{{.State.Pid}}' qbittorrent)/ns/net
```

![Internet Access Issue](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/a018dccb4a4c1eb4798da1c3eace6c6e06e9fd26/images/6.5.6.3%20-%20Internet%20Access%20Issue.png)

As we can see, the network namespace IDs are different, which indicates a problem.

**The problem:**
All dependent containers use: `network_mode: "service:gluetun"`. This means they share Gluetun's network namespace. When Gluetun restarts, Docker creates a new network namespace for it. However, the dependent containers may remain attached to the old namespace. As a result, Gluetun can be healthy and connected to the VPN while the other containers have no internet access.

**The solution:**
I created a Bash script and a **systemd** service to automate this recovery process. The script listens for Gluetun start events, waits until its health status becomes healthy, and automatically recreates qBittorrent, Prowlarr, and FlareSolverr.

**1. Create the recovery script:**
```bash
sudo nano /usr/local/sbin/gluetun-reconnect.sh
```
Add the following content:

```bash
#!/bin/bash

set -Eeuo pipefail

COMPOSE_DIR="/opt/qbittorrent"

while true; do
    echo "Listening for Gluetun start events..."

    docker events \
        --filter type=container \
        --filter container=gluetun \
        --filter event=start \
        --format '{{.Action}}' |
    while read -r event; do

        echo "Gluetun started. Waiting for healthy status..."

        for attempt in {1..60}; do
            status=$(docker inspect \
                -f '{{.State.Health.Status}}' gluetun 2>/dev/null || true)

            if [[ "$status" == "healthy" ]]; then
                break
            fi

            sleep 2
        done

        if [[ "$status" != "healthy" ]]; then
            echo "Gluetun did not become healthy. Skipping recreation."
            continue
        fi

        echo "Gluetun is healthy. Recreating dependent containers..."

        cd "$COMPOSE_DIR"

        docker compose up -d --force-recreate --no-deps \
            qbittorrent prowlarr flaresolverr

        echo "Dependent containers recreated successfully."
    done

    echo "Docker Events disconnected. Reconnecting..."
    sleep 2
done
```

Make the script executable:

```bash
sudo chmod +x /usr/local/sbin/gluetun-reconnect.sh
```

**2. Create the systemd service:**

```bash
sudo nano /etc/systemd/system/gluetun-reconnect.service
```
Add:

```ini
[Unit]
Description=Reconnect Docker containers after Gluetun restart
Requires=docker.service
After=docker.service

[Service]
Type=simple
ExecStart=/usr/local/sbin/gluetun-reconnect.sh
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
```

**3. Enable and start the service:**

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now gluetun-reconnect.service
```

**4. Check the service status:**

```bash
sudo systemctl status gluetun-reconnect.service --no-pager
```

The expected status is: `Active: active (running)`

The recovery script will now run automatically in the background and reconnect the dependent containers whenever Gluetun starts.

</details>

### 6.6 FlareSolverr Deployment

**FlareSolverr** is a proxy server designed to help bypass Cloudflare protection and other anti-bot challenges that may prevent automated applications from accessing certain websites.

> [!WARNING]
> FlareSolverr DOES NOT guarantee access to every protected website. Some indexers may still be inaccessible.

**Deployment options**

It can be deployed in 2 ways:

| Option | Description |
|---|---|
| [**1. Deploy FlareSolverr in a separate Docker Compose project**](#661-option-1-deploy-flaresolverr-in-a-separate-docker-compose-project) | Create a dedicated directory, such as `/opt/flaresolverr`, and manage FlareSolverr using its own `docker-compose.yml`, just like Sonarr, Radarr, and Prowlarr. |
| [**2. Deploy FlareSolverr in Existing qBittorrent Compose Project**](#662-option-2-deploy-flaresolverr-in-existing-qbittorrent-compose-project) | Add FlareSolverr as another service to `/opt/qbittorrent/docker-compose.yml`, alongside qBittorrent and Gluetun. |

I chose the 2nd option because **FlareSolverr**, **qBittorrent**, and **Prowlarr** use **Gluetun's** network namespace to route their traffic through the VPN. Keeping these services in the same Compose project makes the network configuration easier to manage and keeps related containers together.

If you don't want **FlareSolverr's** traffic to go through the VPN, you can deploy it in a separate Docker Compose project, just like we did with **Sonarr**, **Radarr**, and **Prowlarr**.

I'll cover both deployment methods. However, the separate deployment instructions are provided as an optional section below.

### 6.6.1 Option 1: Deploy FlareSolverr in a separate Docker Compose project

<details>
<summary><strong>Show FlareSolverr installation instructions</strong></summary>

#### 6.6.1.1 Creating FlareSolverr Directory

```bash
sudo mkdir -p /opt/flaresolverr/config
```

#### 6.6.1.2 Creating FlareSolverr Docker Compose File

```bash
cd /opt/flaresolverr
sudo nano docker-compose.yml
```

In my case the following configuration looks like:

```yaml
services:
  flaresolverr:
    image: ghcr.io/flaresolverr/flaresolverr:latest
    container_name: flaresolverr
    environment:
      - LOG_LEVEL=info
      - LOG_HTML=false
      - CAPTCHA_SOLVER=none
      - TZ=Etc/UTC
    ports:
      - "192.168.1.229:8191:8191"
    volumes:
      - /dev/shm:/dev/shm
    restart: unless-stopped

```

> Don't forget to replace the IP address with your own.

<details>
<summary><strong>Source</strong></summary>

[GitHub - FlareSolverr Docker Compose Guide](https://github.com/FlareSolverr/FlareSolverr/blob/master/docker-compose.yml)

![FlareSolverr Docker Compose File Documentation](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/a3e1ee3d26e8e3206d0d082284fc83952005436c/images/6.6.0.1%20-%20FlareSolverr%20-%20Docker%20Compose%20file%20documentation.png)

</details>

#### 6.6.1.3 Starting the FlareSolverr Container

```bash
cd /opt/flaresolverr && sudo docker compose up -d
```

#### 6.6.1.4 Verify the container:

Check whether FlareSolverr is running:

```bash
sudo docker ps
```

Check the API response:

```bash
curl http://192.168.1.229:8191/
```

You should receive a response indicating that **FlareSolverr** is running.

</details>

### 6.6.2 Option 2: Deploy FlareSolverr in existing qBittorrent Compose project

In my setup, **FlareSolverr** will be added as another service to the existing `/opt/qbittorrent/docker-compose.yml`, alongside **qBittorrent**, **Gluetun** and .

#### 6.6.2.1 Open the existing Docker Compose file

```bash
sudo nano /opt/qbittorrent/docker-compose.yml
```

Add **FlareSolverr** service under services:

```yaml
flaresolverr:
    image: ghcr.io/flaresolverr/flaresolverr:latest
    container_name: flaresolverr

    network_mode: "service:gluetun"

    depends_on:
      gluetun:
        condition: service_healthy
        restart: true

    environment:
      - LOG_LEVEL=info
      - TZ=America/Regina

    tmpfs:
      - /tmp:size=256M,mode=1777

    restart: unless-stopped
```

![More changes in the qBittorrent docker compose file](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/b3612e3be635216875259a3ee59c2bac598f6614/images/6.6.2.1%20-%20More%20%D0%A1hanges%20in%20the%20qBittorrent%20docker%20compose%20file.png)

**Gluetun changes:**

- Add `FIREWALL_OUTBOUND_SUBNETS=<your Jellyfin VM IP>/32` to the `environment` section to allow containers using **Gluetun's** network to access the Jellyfin VM over the local network.
- Add port `9696` to `FIREWALL_INPUT_PORTS`, alongside the existing `8080`, to allow access to the **Prowlarr** Web UI through **Gluetun**.
- Add `9696:9696/tcp` to the `ports` section to publish the **Prowlarr** Web UI port.

As you can see, the only changes to the existing Docker configuration are the **Gluetun** adjustments listed above and the addition of the **FlareSolverr** service. The existing **qBittorrent** configuration remains unchanged.

Validate the Docker Compose configuration:

```bash
sudo docker compose -f /opt/qbittorrent/docker-compose.yml config
```

This will display your configuration output. Make sure there are no configuration errors.

#### 6.6.2.2 Starting FlareSolverr

Start **FlareSolverr** from the existing Compose project:

```bash
cd /opt/qbittorrent
sudo docker compose up -d flaresolverr
```

Check that **FlareSolverr** is running:

```bash
sudo docker ps
```

![FlareSolverr Docker is Running](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/8280fd051f80b56b24b1066c6d391457b8c5ec93/images/6.6.2.2%20-%20FlareSolverr%20Docker%20is%20Running.png)

**FlareSolverr** should now be running alongside Gluetun and qBittorrent, with its network traffic routed through the VPN.

### 6.7 Prowlarr Deployment (VPN-Routed Setup)

#### 6.7.1 Create the configuration directory

```bash
sudo mkdir -p /opt/prowlarr/config
```

Set directory ownership:

```bash
sudo chown 1000:1000 /opt/prowlarr/config
```
This command changes the directory owner to user `1000` and group `1000`, allowing the **Prowlarr** container to access, modify, and save its configuration files.

These IDs (`1000`) match the `PUID` and `PGID` settings that we'll add to the **Prowlarr service** in the Docker Compose file.

On the screenshot below, you can see where these settings will be added.

![Prowlarr Service in qBittorrent Docker Compose File](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/af32c1aef72df84807cc78bcc7429ab3ef1e4699/images/6.7.2%20-%20Prowlarr%20Service%20in%20qBittorrent%20Docker%20Compose%20File.png)

#### 6.7.2 Adding Prowlarr to qBittorrent Docker Compose

Open the existing Docker Compose file:

```bash
sudo nano /opt/qbittorrent/docker-compose.yml
````

Add the following service:

```yaml
  prowlarr:
    image: lscr.io/linuxserver/prowlarr:latest
    container_name: prowlarr

    network_mode: "service:gluetun"

    depends_on:
      gluetun:
        condition: service_healthy

    environment:
      - PUID=1000
      - PGID=1000
      - TZ=Etc/UTC

    volumes:
      - /opt/prowlarr/config:/config

    restart: unless-stopped
```

![Added Prowlarr service to existing qBittorrent Docker Compose File](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/d9d53a6fe5e9f9589c0b58aa6c6c97de428f96d3/images/6.7.3%20-%20New%20changes%20in%20the%20qBittorrent%20docker%20compose%20file.png)

> As you can see, only **Gluetun** has a `ports` section because **Prowlarr** shares its network namespace. Therefore, there is no need to specify `ports` under **Prowlarr**.

Save the file and validate the configuration:

```bash
sudo docker compose -f /opt/qbittorrent/docker-compose.yml config
```

This command validates the YAML file and displays the resulting Docker Compose configuration. If no configuration errors are reported, the configuration is valid.

#### 6.7.3 Start the Prowlarr container

```bash
cd /opt/qbittorrent
sudo docker compose up -d prowlarr
```

This command will start **Prowlarr** as part of the existing Compose project. **Gluetun** should already be running and have a `healthy` status.

Check the container status:

```bash
sudo docker ps
```

![Prowlarr Container Status](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/77499a18428b20f23751fdba992059241d8d57a6/images/6.7.4%20-%20Prowlarr%20Container%20Status.png)

You should see the **Prowlarr** container running with an `Up` status, along with the other containers.

#### 6.7.4 Accessing the Prowlarr Web Interface

We know that **Prowlarr** uses port **`9696`** by default.

Go to `http://{your_ip_here}:9696`
My **Prowlarr** is accessible at `http://192.168.1.229:9696`

The initial authentication setup when accessing the **Prowlarr** Web UI is identical to the **Radarr** or **Sonarr** tools.

![Prowlarr Authentication Setup](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/f1747f775fb0a5cd341a4f9c87ed5df5be6048c8/images/6.3.4%20-%20Prowlarr%20Auth%20Setup.png)

## 7. Integrating the Media Automation Stack

Let's now bring all these tools together into a single, interconnected media automation stack via Web UI and API.

### 7.1 Sonarr Configuration

#### 7.1.1 Add Root Folder

**Root Folder** tells **Sonarr** where to organize and store TV shows after they have been downloaded.

* Open `Settings` → `Media Management`
* Scroll down to the `Root Folders` section
* Click `Add Root Folder`
* Select your root folder directory

![Add Sonarr Root Folder](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/62529b7214fa9e4cdb569c8b92de047738939a66/images/7.1.1.1%20-%20Sonarr%20-%20add%20root%20folder.png)

In our setup, the Root Folder Directory is `/data/media/tv`.

![Added Sonarr Root Folder](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/62529b7214fa9e4cdb569c8b92de047738939a66/images/7.1.1.2%20-%20Sonarr%20-%20add%20root%20folder.png)

<details>
<summary><strong>Why use <code>/data</code> instead of <code>/mnt/jellyfin</code>?</strong></summary>
  
I <a href="https://github.com/MikeMilenk/Jellyfin-Deployment#45-creating-the-media-folder-structure" target="_blank">previously configured</a> my TV shows to be stored in `/mnt/jellyfin/media/tv` on the host. So why are we using `/data/media/tv` in Sonarr?

The reason is that our Docker Compose configuration maps `/mnt/jellyfin` on the host to `/data` inside the container. This means that `/data/media/tv` inside the Sonarr container points to `/mnt/jellyfin/media/tv` on the host.

![Sonarr Docker Volume Mapping](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/1ae55f6526f95463209410906688e15dc39d1e3c/images/6.1.5.1%20-%20Sonarr%20-%20Docker%20Volume%20Mapping.png)
</details>

#### 7.1.2 Add Download Client

A **Download Client** is an application responsible for downloading files from the internet.

In our setup, **qBittorrent** is the **Download Client**. **Sonarr** manages what to download, while **qBittorrent** handles the actual downloading. Without a **Download Client**, **Sonarr** can search for episodes but cannot download them automatically.

* Open `Settings` → `Download Clients`
* Click **`+`**
* Select `qBittorrent`

![Sonarr - add download client (QBittorrent)](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/c3dfc2556afce4eba401452f396c490bc86bb57c/images/7.1.2.1%20-%20Sonarr%20-%20add%20download%20client%20(QBittorrent).png)

![Sonarr - added download client (QBittorrent)](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/c3dfc2556afce4eba401452f396c490bc86bb57c/images/7.1.2.2%20-%20Sonarr%20-%20add%20download%20client%20(QBittorrent).png)

Configure the following settings:

| Field | Value |
|---|---|
| Name | `qBittorrent` |
| Host | `192.168.1.229` (Your Jellyfin VM's LAN IP) |
| Port | `8080` |
| Use SSL | `Disabled` |
| URL Base | Leave Empty |
| API Keys | Leave Empty |
| Username | Your qBittorrent Web UI username |
| Password | Your qBittorrent Web UI password |
| Category | `tv-sonarr` |
| Post-Import Category | Leave empty |

Leave all other settings at their default values.

> [!IMPORTANT]
> Use the VM's LAN IP address and port `8080`, which is exposed through Gluetun. DO NOT use `localhost`, as Sonarr runs in a separate container.

Click **Test** to verify the connection. If successful, click **Save**.

![Sonarr - add new download client](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/ebb0194f3f358c9690156d5c6e4e3460c33580a1/images/7.1.2.3%20-%20Sonarr%20-%20add%20new%20download%20client%20(QBittorrent).png)

You should now see **qBittorrent** listed under **Download Clients**.

![Sonarr - added download client](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/e2bdb2eacbb7e0134444cb795d55cc84f88313f1/images/7.1.2.4%20-%20Sonarr%20-%20new%20download%20client%20(QBittorrent).png)

The `tv-sonarr` category allows **Sonarr** to identify and manage its own downloads in qBittorrent.

#### 7.1.3 Connect Sonarr to Prowlarr

We connect **Prowlarr** to **Sonarr** so that **Sonarr** automatically gets its indexers from **Prowlarr**.

**In Sonarr Web UI:**
* Open `Settings` → `General`
* Scroll down to the `Security` section
* Find and copy `API Key`

![Sonarr's API key location](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/629ec8db8ead9bbb2f606f327b70d85a4f368356/images/7.1.3.1%20-%20Finding%20Sonarr%20API.png)

**In Prowlarr Web UI:**
* Open `Settings` → `Apps`
* Click **`+`**
* Select `Sonarr`

![Prowlarr - add Sonarr app](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/229fd3f31f4fdc498a5a52ea1cd8dc7e27239daa/images/7.1.3.2%20-%20Prowlarr%20-%20adding%20app%20(Sonarr).png)

| Field | Value |
|---|---|
| Name | `Sonarr` |
| Sync Level | `Full Sync` |
| Prowlarr Server | Leave default |
| Sonarr Server | `http://192.168.1.229:8989` (Jellyfin VM's LAN IP and Sonarr's port) |
| API Key | _Paste the API Key copied from Sonarr_ |

Leave all other settings at their default values.

Click **Test** to check the connection. If successful, click **Save**.

![Prowlarr - add Sonarr's API and IP](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/f9bf575547951d927223532c72d2553e24ff0028/images/7.1.3.3%20-%20Prowlarr%20-%20add%20app%20(Sonarr).png)

### 7.2 Radarr Configuration

**Radarr** is a movie management tool that automatically searches for, downloads, and organizes movies in your media library.

**Radarr** configuration is almost identical to what we did earlier with **Sonarr**. Simply repeat the same steps in the Radarr Web UI. The process is the same, so I won't go into too much detail here.

#### 7.2.1 Add Root Folder

**Root Folder** tells **Radarr** where to organize and store movies after they have been downloaded.

* Open `Settings` → `Media Management`
* Scroll down to the `Root Folders` section
* Click `Add Root Folder`
* Select your root folder directory

![Add Radarr Root Folder](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/a06e619e7897b55af38c98fa52649b68a003ad71/images/7.2.1.1%20-%20Radarr%20-%20add%20root%20folder.png)

In my setup, the Root Folder Directory is `/data/media/movies`.

![Added Radarr Root Folder](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/e9be13fc2d32e62568e4b53f05f4ff69e71762e6/images/7.2.1.2%20-%20Radarr%20-%20add%20root%20folder.png)

#### 7.2.2 Add Download Client

Just like in **Sonarr**, **qBittorrent** is also configured as the **Download Client** in **Radarr**.

* Open `Settings` → `Download Clients`
* Click **`+`**
* Select `qBittorrent`

![Radarr - add download client (QBittorrent)](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/e760a7d3d19669448e8f64482647925d0d43eee5/images/7.2.2.1%20-%20Radarr%20-%20add%20download%20client%20(QBittorrent).png)

Configure the following settings:

| Field | Value |
|---|---|
| Name | `qBittorrent` |
| Host | `192.168.1.229` (Your Jellyfin VM's LAN IP) |
| Port | `8080` |
| Use SSL | `Disabled` |
| URL Base | Leave Empty |
| API Keys | Leave Empty |
| Username | Your qBittorrent Web UI username |
| Password | Your qBittorrent Web UI password |
| Category | `radarr` |
| Post-Import Category | Leave empty |

Leave all other settings at their default values.

> [!IMPORTANT]
> Use the VM's LAN IP address and port `8080`, which is exposed through Gluetun. DO NOT use `localhost`, as Sonarr runs in a separate container.

Click **Test** to verify the connection. If successful, click **Save**.

![Radarr - added download client (QBittorrent)](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/e760a7d3d19669448e8f64482647925d0d43eee5/images/7.2.2.2%20-%20Radarr%20-%20add%20download%20client%20(QBittorrent).png)

You should now see **qBittorrent** listed under **Download Clients**.

![Radarr - added download client](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/cf9d23829fdee7962334ad9819d479fb234421a8/images/7.2.2.3%20-%20Radarr%20-%20new%20download%20client%20(QBittorrent).png)

#### 7.2.3 Connect Radarr to Prowlarr

**In Radarr Web UI:**
* Open `Settings` → `General`
* Scroll down to the `Security` section
* Find and copy `API Key`

![Radarr's API key location](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/2d7c5bf80948b0ad7d12951b78c89943e79a30e7/images/7.2.3.1%20-%20Prowlarr%20-%20add%20app%20(Radarr%20API).png)

**In Prowlarr Web UI:**
* Open `Settings` → `Apps`
* Click **`+`**
* Select `Radarr`

![Prowlarr - adding app (Radarr)](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/fde58e23b5c03bb5382978c9c70eead216f0a8cb/images/7.2.3.3%20-%20Prowlarr%20-%20adding%20app%20(Radarr).png)

> As you might have noticed, since we added **Sonarr**, it has already been successfully synced with Prowlarr.

| Field | Value |
|---|---|
| Name | `Radarr` |
| Sync Level | `Full Sync` |
| Prowlarr Server | Leave default |
| Radarr Server | `http://192.168.1.229:7878` (Jellyfin VM's LAN IP and Radarr's port) |
| API Key | _Paste the API Key copied from Radarr_ |

Leave all other settings at their default values.

Click **Test** to check the connection. If successful, click **Save**.

![Prowlarr - add Radarr's API and IP](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/2d7c5bf80948b0ad7d12951b78c89943e79a30e7/images/7.2.3.2%20-%20Prowlarr%20-%20add%20app%20%20(Radarr%20API).png)

Both **Sonarr** and **Radarr** have already been successfully synced with **Prowlarr**.

![Prowlarr - Added apps (Radarr and Sonarr)](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/a2df3280c86894303a317773cdea89b3e7fc8269/images/7.2.3.4%20-%20Prowlarr%20-%20Added%20apps%20(Radarr%20and%20Sonarr).png)

### 7.3 Prowlarr Configuration

#### 7.3.1 Add Indexers

**Indexers** are websites that help **Prowlarr** find available movies and TV shows. They provide information about torrents, such as titles, quality, size, and download links.

**Prowlarr** manages these indexers and shares them with **Sonarr** and **Radarr**, so both applications can search for content automatically.

* Open **Prowlarr Web UI**: `http://<your_prowlarr_ip>:9696` (`http://192.168.1.229:9696` in my case)
* Navigate to `Indexers` → `Add New Indexer`
* Browse the available indexers and select the ones you want to use.
![Add indexers to Prowlarr](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/935112b316d381f333d54d0557b9f4930e8e5693/images/7.3.1.1%20-%20Prowlarr%20-%20Add%20indexers.png)
![Prowlarr Indexers](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/935112b316d381f333d54d0557b9f4930e8e5693/images/7.3.1.2%20-%20Prowlarr%20-%20Add%20indexers.png)

  As you might have noticed, indexers tagged in 3 privacy levels:
    - **Public** — anyone can use them with no registration required
    - **Semi-Private** — кequire registration, just like a regular website.
    - **Private** — require an invitation from an existing member. Registration alone is not enough.

* Configure indexer you choosed according to its requirements.

  The configuration process may vary slightly depending on the indexer type.

  **Public Indexers**
    - Select the website from the **Base URL** dropdown (usually there is only one option).
    - Click **Test**. If a green checkmark appears, the indexer is working. Click **Save**.
    - If the test fails, the error reason will appear in a red box at the top. In that case, it is usually easier to try another indexer.
    ![Add public indexers](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/07d1c5b9e00458e04a565d0a5fc9f7bbee7de10f/images/7.3.1.3%20-%20Prowlarr%20-%20Add%20public%20indexers.png)

  **Semi-Private Indexers**
    - First, register on the website. You can usually find its registration page through the **Base URL** dropdown.
    - Enter your website **username** and **password** in the indexer's settings.
    ![Add semi-private indexers](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/51bb7527de856171038f7b10210fe24dfa6b4019/images/7.3.1.4%20-%20Prowlarr%20-%20Add%20semi-private%20indexers.png)

    - Some indexers require **cookies** instead of login credentials. The blue information box explains how to obtain them. However, I'll show the process below.
    ![Add semi-private indexers with cookies](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/2013ffab9b6bec4630d1bc437f48c3435087de3e/images/7.3.1.5%20-%20Prowlarr%20-%20Add%20semi-private%20indexers%20with%20cookies.png)

  <details>
  <summary><strong>How to Get Cookies</strong></summary>

  - Open the indexer website and **log in** to your account first
  - Open Developer Tools (press `F12`)
  - Go to the `Network` tab
  - Click on the `Doc` (Chrome) or `HTML` (Firefox) button.
  - Refresh the page to see new entries and click the 1st one.
  - Select the `Headers` on the right panel and expand `Request Headers` tab.
  - Find the `cookie` tab and copy all the cookie names and values after `cookie:`
  - Paste these values while configuring Indexer.
  ![Find Indexer Cookies](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/5d2e5fe791d6c8ab6547a4c1dc012b4cfcb011c5/images/7.3.1.6%20-%20Find%20Indexer%20Cookies.png)

  > [!CAUTION]
  > Keep your cookies private. They provide access to your account, just like a password.

  </details>

  **Private Indexers**
    The configuration process is similar to **Semi-Private** Indexers. However, you cannot register without an invitation from an existing member.
  
  
#### 7.3.2 Add FlareSolver

**FlareSolverr** helps **Prowlarr** access indexer websites protected by Cloudflare. When Cloudflare blocks an automated request, FlareSolverr attempts to solve the challenge (such as CAPTCHAs or "_Verify you are human_" checks) and return the page to **Prowlarr**.

Open **Prowlarr Web UI**: http://<your_prowlarr_ip>:9696

* Open `Settings` → `Indexers` → `Indexer Proxies`
* Click **`+`**
* Select `FlareSolverr`
![Prowlarr - add Flaresolver](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/dcec7952f046f63a49020fcd45deb979d33b6d59/images/7.3.2.1%20-%20Prowlarr%20-%20add%20Flaresolverr.png)

|---|---|
| Field |	Value |
| Name | FlareSolverr |
| Tags |	flaresolverr |
| Host |	http://localhost:8191 |

![Adding Flaresolverr to Prowlarr](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/dcec7952f046f63a49020fcd45deb979d33b6d59/images/7.3.2.2%20-%20Prowlarr%20-%20add%20Flaresolverr.png)

![Added Flaresolverr](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/024c20ab0e67171a054563e8668b8623b8c99df5/images/7.3.2.3%20-%20Prowlarr%20-%20added%20Flaresolverr.png)

> [!IMPORTANT]
> In our setup, Prowlarr and FlareSolverr share Gluetun's network namespace, so `localhost:8191` is the correct address.

After saving, you can assign the flaresolverr tag to any indexer that requires Cloudflare bypass. This enables FlareSolverr for that indexer.

![Prowlarr - link Flaresolverr to Indexers](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/1e33a9fd50692211034960a4841fe5f0e2be6cf4/images/7.3.2.4%20-%20Prowlarr%20-%20link%20Flaresolverr%20to%20Indexers.png)

<details>
<summary><strong>Source</strong></summary>

[Servarr Wiki - Prowlarr Quick Start Guide](https://wiki.servarr.com/prowlarr/quick-start-guide?utm_source=chatgpt.com)

</details>

Once you add indexers to **Prowlarr**, they should automatically appear in both **Sonarr** and **Radarr**. You don't need to add them manually to each application.

![Linked Indexers across all ARR tools](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/1568f15902bb3a615afa17134268f7599f63157b/images/7.3.2.5%20-%20Linked%20Indexers%20across%20all%20ARR%20tools.png)

## 8. Downloading Movies and TV Shows

Now that everything is connected, we can start downloading content.

I'll use "**Suits**" TV Show as an example, but the same process applies to movies in **Radarr**.

> [!NOTE]
> For music, the equivalent application is Lidarr, which I haven't deployed because I don't really need music automation.

Open **Sonarr** and navigate to `Series` → `Add New`. Search for the desired TV show and select it from the results.

![Sonarr - adding TV Shows](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/0e1d241bae219e832b2fe6ba4d28bdc63511c12f/images/8.1%20-%20Adding%20TV%20Shows.png)

Configure the options if needed and click `Add Series`. The show will now appear in your Series list. Click the show's poster to open its details page.

![Sonarr - added TV Shows](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/0e1d241bae219e832b2fe6ba4d28bdc63511c12f/images/8.2%20-%20Added%20TV%20Shows.png)

Click `Search Monitored`. **Sonarr** will search your configured indexers for the monitored episodes. If it finds a suitable release, it will automatically send it to **qBittorrent** and add it to the download queue. Once a download is complete, **Sonarr** automatically imports it into your TV library.

![Status of the TV Show](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/0e1d241bae219e832b2fe6ba4d28bdc63511c12f/images/8.3%20-%20Status%20of%20the%20TV%20Show.png)

**Sonarr** uses different colors to show the status of each episode:
* Green — Successfully downloaded and imported.
* Purple — Currently downloading.
* Red — No suitable release was found on the configured indexers.

For example, Sonarr couldn't find any episodes for **Our Planet**, so they are displayed in red.

![Error Status of the TV Show](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/0e1d241bae219e832b2fe6ba4d28bdc63511c12f/images/8.4%20-%20Error%20Status%20of%20the%20TV%20Show.png)

## 9. Remote Access with Tailscale

### 9.1 Install Tailscale on the Jellyfin VM

**Tailscale** allows you to securely access your Jellyfin server and other ***ARR** services from outside your home network without opening ports on your router.

> I'll quickly go over the basic commands here. If you need a more detailed walkthrough, check out my [Tailscale Deployment Guide](https://github.com/MikeMilenk/Installing-Tailscale-on-Proxmox.git).

Install **Tailscale** on the Jellyfin VM:

```bash
curl -fsSL https://tailscale.com/install.sh | sh
```

Start **Tailscale** and connect the VM to your account:

```bash
sudo tailscale up
```

Follow the authentication link shown in the terminal and log in to your **Tailscale** account.

### 9.2 Accessing Services Remotely

Once connected to **Tailscale**, you can access your services using the VM's Tailscale IP and the corresponding port.

For example, if your Tailscale IP is 100.x.x.x:

- Jellyfin: http://100.x.x.x:8096
- Sonarr: http://100.x.x.x:8989
- Radarr: http://100.x.x.x:7878
- Prowlarr: http://100.x.x.x:9696
- qBittorrent: http://100.x.x.x:8080

> Make sure Tailscale is installed and connected on both the server and the device you are using.
>
> **Tailscale** is available for Windows, macOS, Linux, Android, iOS, and even some smart TVs. [**Download**](tailscale.com/download) the Tailscale app on your device. Sign in using the same Tailscale account as your server.

### 9.3 Connecting Other Devices

[Download](https://jellyfin.org/downloads) the Jellyfin app for your device.

Open a browser or the relevant application and connect using the server's Tailscale IP address.

For example, you can install the Jellyfin app on your phone, laptop, or supported TV device and connect it to your server remotely.

For Jellyfin clients, use the server address: `http://100.x.x.x:8096` For Jellyfin clients, use the server address: `http://100.x.x.x:8096` Replace the example IP with your actual Tailscale IP address.

![Login Window](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/bc994833c828e9e734dc5ea816b3605453ae2e7f/images/9.3.1%20-%20Login%20Window.png)

![Windows App](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/bc994833c828e9e734dc5ea816b3605453ae2e7f/images/9.3.2%20-%20Windows%20App.png)

As you can see, I have the apps installed on my laptopб mobile devices, and TV.

![Smart TV App](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/fd034a331c4478460b57b03ee79aee3fc9ca09e2/images/9.3.3%20-%20Smart%20TV%20App.JPG)

![iPhone App](https://github.com/MikeMilenk/Jellyfin-Deployment/blob/fd034a331c4478460b57b03ee79aee3fc9ca09e2/images/9.3.4%20-%20iPhone%20App.PNG)

## 10. What's Next?

And that's pretty much it! This has probably been the longest and most challenging guide I've created so far. It took quite a bit of time to configure everything, troubleshoot issues, and document the entire process.

There are still a few tools I'd like to deploy and integrate into this setup:
* Seerr — Provides a simple interface for requesting movies and TV shows, integrating with Jellyfin, Sonarr, and Radarr.
* Authelia — Adds centralized authentication and access control for web applications.
* Bazarr — Automatically downloads subtitles for movies and TV shows.
* Tdarr — Automates media file processing and transcoding to optimize file sizes and formats.
* Traefik — A reverse proxy that routes requests to different services. It can also handle HTTPS and custom domains. It's optional for now, since Tailscale already provides secure remote access.

I'll deploy these tools as I go and update this guide with new sections and configurations.
