# arch-install-script

A reusable Arch Linux installation script for quick system installs, now with **install profiles** for different machine roles.

## Current scope

This repository currently provides:
- **BIOS/MBR single-disk install flow**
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
- `desktop` — a GNOME-based graphical desktop install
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
- `INSTALL_PROFILE` default: `minimal`
- `PROFILE_PATH` default: `./profiles/${INSTALL_PROFILE}.sh`
- `INSTALL_DOCKER` default: `false`
- `BIOS_MODE` default: `true`

## Example scenarios

### Minimal VM

```bash
sudo DISK=/dev/vda HOSTNAME=arch-min INSTALL_PROFILE=minimal ./install-arch.sh
```

### Server node

```bash
sudo DISK=/dev/sda HOSTNAME=arch-srv INSTALL_PROFILE=server INSTALL_DOCKER=true ./install-arch.sh
```

### Desktop machine

```bash
sudo DISK=/dev/nvme0n1 HOSTNAME=arch-desktop INSTALL_PROFILE=desktop ./install-arch.sh
```

### Development workstation

```bash
sudo DISK=/dev/nvme0n1 HOSTNAME=arch-dev INSTALL_PROFILE=dev-workstation ./install-arch.sh
```

## Notes

- Current implementation is still tuned for **BIOS/MBR** installs.
- UEFI/GPT support can be added later as another path.
- Safer config-file driven input can also be added later.
- Profiles are plain shell snippets so you can add your own role-specific setup without rewriting the main installer.
