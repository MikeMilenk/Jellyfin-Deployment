# Jellyfin-Deployment
This project documents how to set up a self-hosted media server using Ubuntu Server on Proxmox, with Jellyfin, Docker, and media automation tools.

This is a fairly extensive guide that requires time, patience, and some understanding of the process.

We will build our own Ubuntu Server VM in Proxmox, configure storage, install Jellyfin along with its media automation tools, and set up Docker containers for each of them. This will allow us to automate movie and TV show downloads instead of having to download everything manually every time.

We will also configure a VPN for selected tools to provide an additional layer of privacy.

As I add more tools and expand my media server setup, I will continue updating this guide with new configurations and instructions.










## 1. Creating new VM in Proxmox

If you need help creating and configuring a virtual machine in Proxmox, you can find it here: **[Deploying Linux Server](https://github.com/MikeMilenk/Deploying-Linux-Server)**.

Below, I'll highlight the key settings I used when creating and configuring my new Jellyfin server VM.

### 1.1 OS

- Storage: `local`
- ISO Image: `ubuntu-24.04.4-live-server-amd64.iso`
- Type: `Linux`
- Version: `Latest`

### 1.2 System

- Graphic Card: `Default`
- Machine: `q35`
- SCSI Controller: `VirtIO SCSI single`
- QEMU Agent: `Enabled`
- BIOS: `OVMF (UEFI)`
- Add EFI Disk: `Enabled`
- EFI Storage: `local-lvm`
- Pre-Enrolled Keys: `Disabled`
- Add TPM: `Disabled`

### 1.3 Disks

- Bus/Device: `SCSI 0`
- Storage: `local-lvm` (where the VM's virtual disk is stored)
- Disk Size: `32 GiB`
- Cache: `Default (No Cache)`
- Discard: `Enabled`
- IO Thread: `Enabled`

### 1.4 CPU

- Sockets: `1`
- Cores: `2`
- Type: `host`

## 1.5 Memory

- Memory: `4096 MiB` (4GB)

### 1.6 Network

- Bridge: `vmbr0`
- Model: `VirtIO (paravirtualized)`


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

[Routers DHCP Range](https://github.com/MikeMilenk/adguard/blob/4881549e8657d88b17f935b7cd6c496f851c9bbc/images/1.2.3%20-%20Routers%20DHCP%20Range.png) ([image](https://github.com/MikeMilenk/adguard/raw/4881549e8657d88b17f935b7cd6c496f851c9bbc/images/1.2.3%20-%20Routers%20DHCP%20Range.png))

### 2.2 Storage Configuration

- Use the entire 32 GB virtual disk.
- LVM group: `Disabled`

> **NOTE: The dedicated media HDD will be configured separately later. Do not format it during the Ubuntu installation!**

Then create a username and password and skip Ubuntu Pro option. Install OpenSSH server, snaps leave the default. Start the Ubuntu Server installation and reboot the virtual machine once the installation is complete.

After installation, remove the ISO image so the VM boots from its virtual disk instead:

```text
VM → Hardware → CD/DVD Drive → Do not use any media
```
