# arch-install-script

A reusable Arch Linux installation script for quick system installs, now with **install profiles** for different machine roles and both **BIOS/MBR** and **UEFI/GPT** flows.

## Current scope

This repository currently provides:
- **BIOS/MBR single-disk install flow**
- **UEFI/GPT single-disk install flow**
- Base Arch system install
- Timezone/locale/hostname setup
- Root + normal user creation
- Profile-driven package selection
- Profile-driven service enablement
- Optional Docker enablement override

It is intentionally focused on **system install only**.

## Warning

This script is **destructive**. It wipes the selected disk.
Only use it on a disposable VM or a machine you intentionally want to reinstall.

## Profiles

The repository now ships with these profiles:

- `minimal` — lean base system for VMs and further customization
- `server` — headless/server-oriented packages like `ufw`, `fail2ban`, `tmux`
- `desktop-gnome` — GNOME-based desktop install
- `desktop-kde` — KDE Plasma-based desktop install
- `desktop-hyprland` — Hyprland-based Wayland desktop install
- `dev-workstation` — development-oriented packages such as Python, Node.js, Docker, and build tools

Profiles live under `profiles/` and can be extended with additional role-specific scripts later.

## Usage

Boot into an Arch ISO/live environment, then run:

```bash
curl -O https://raw.githubusercontent.com/liliya-von-roland/arch-install-script/main/install-arch.sh
chmod +x install-arch.sh
sudo DISK=/dev/sda \
  HOSTNAME=archvm \
  TIMEZONE=Asia/Shanghai \
  LOCALE=en_US.UTF-8 \
  ROOT_PASSWORD=changeme \
  USER_NAME=doge \
  USER_PASSWORD=changeme \
  BOOT_MODE=uefi \
  INSTALL_PROFILE=server \
  INSTALL_DOCKER=true \
  ./install-arch.sh
```

## Variables

- `DISK` default: `/dev/sda`
- `HOSTNAME` default: `archvm`
- `TIMEZONE` default: `Asia/Shanghai`
- `LOCALE` default: `en_US.UTF-8`
- `ROOT_PASSWORD` default: `changeme`
- `USER_NAME` default: `doge`
- `USER_PASSWORD` default: `changeme`
- `BOOT_MODE` default: `bios` (`bios` or `uefi`)
- `INSTALL_PROFILE` default: `minimal`
- `PROFILE_PATH` default: `./profiles/${INSTALL_PROFILE}.sh`
- `INSTALL_DOCKER` default: `false`

## Example scenarios

### Minimal BIOS VM

```bash
sudo DISK=/dev/vda HOSTNAME=arch-min BOOT_MODE=bios INSTALL_PROFILE=minimal ./install-arch.sh
```

### UEFI server node

```bash
sudo DISK=/dev/sda HOSTNAME=arch-srv BOOT_MODE=uefi INSTALL_PROFILE=server INSTALL_DOCKER=true ./install-arch.sh
```

### GNOME desktop machine

```bash
sudo DISK=/dev/nvme0n1 HOSTNAME=arch-gnome BOOT_MODE=uefi INSTALL_PROFILE=desktop-gnome ./install-arch.sh
```

### KDE desktop machine

```bash
sudo DISK=/dev/nvme0n1 HOSTNAME=arch-kde BOOT_MODE=uefi INSTALL_PROFILE=desktop-kde ./install-arch.sh
```

### Hyprland workstation

```bash
sudo DISK=/dev/nvme0n1 HOSTNAME=arch-hypr BOOT_MODE=uefi INSTALL_PROFILE=desktop-hyprland ./install-arch.sh
```

### Development workstation

```bash
sudo DISK=/dev/nvme0n1 HOSTNAME=arch-dev BOOT_MODE=uefi INSTALL_PROFILE=dev-workstation ./install-arch.sh
```

## Notes

- UEFI mode expects a standard EFI system partition mounted at `/boot`.
- The live environment should have `dosfstools` available for `mkfs.fat` in UEFI mode.
- Profiles are plain shell snippets so you can add your own role-specific setup without rewriting the main installer.
- Safer config-file driven input can still be added later if you want a less environment-variable-heavy workflow.
