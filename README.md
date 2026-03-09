# arch-install-script

A reusable Arch Linux installation script for quick system installs.

## Current scope

This repository currently provides:
- **BIOS/MBR single-disk install flow**
- Base Arch system install
- Timezone/locale/hostname setup
- Root + normal user creation
- SSH + NetworkManager enablement
- Optional Docker enablement

It is intentionally focused on **system install only**.

## Warning

This script is **destructive**. It wipes the selected disk.
Only use it on a disposable VM or a machine you intentionally want to reinstall.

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
- `INSTALL_DOCKER` default: `false`
- `BIOS_MODE` default: `true`

## Notes

- Current implementation is tuned for the same kind of **BIOS virtual machine** we just installed today.
- UEFI/GPT support can be added later as another path.
- Safer config-file driven input can also be added later.
