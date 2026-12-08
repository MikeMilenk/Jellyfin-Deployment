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
- ISO Image `ubuntu-24.04.4-live-server-amd64.iso`
- Type `Linux`
- Version `Latest`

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

