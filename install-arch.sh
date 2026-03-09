#!/usr/bin/env bash
set -euo pipefail

# Reusable Arch Linux install script (system install only)
# Target: BIOS/MBR single-disk install by default
# Use ONLY on disposable/test machines unless you fully understand the disk settings.

DISK="${DISK:-/dev/sda}"
HOSTNAME="${HOSTNAME:-archvm}"
TIMEZONE="${TIMEZONE:-Asia/Shanghai}"
LOCALE="${LOCALE:-en_US.UTF-8}"
ROOT_PASSWORD="${ROOT_PASSWORD:-changeme}"
USER_NAME="${USER_NAME:-doge}"
USER_PASSWORD="${USER_PASSWORD:-changeme}"
INSTALL_DOCKER="${INSTALL_DOCKER:-false}"
BIOS_MODE="${BIOS_MODE:-true}"

log() {
  printf '\n>>> %s\n' "$*"
}

require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    echo "Please run as root." >&2
    exit 1
  fi
}

confirm_destructive() {
  echo "About to WIPE ${DISK} and install Arch Linux."
  read -r -p "Type YES to continue: " ans
  [[ "$ans" == "YES" ]]
}

check_environment() {
  command -v pacstrap >/dev/null || { echo "Run this from Arch ISO/live environment." >&2; exit 1; }
  command -v parted >/dev/null || { echo "Missing parted." >&2; exit 1; }
  command -v mkfs.ext4 >/dev/null || { echo "Missing mkfs.ext4." >&2; exit 1; }
  [[ -b "$DISK" ]] || { echo "Disk $DISK not found." >&2; exit 1; }
}

partition_disk_bios() {
  log "Partitioning ${DISK} for BIOS/MBR"
  umount -R /mnt 2>/dev/null || true
  wipefs -af "$DISK"
  parted -s "$DISK" mklabel msdos
  parted -s "$DISK" mkpart primary ext4 1MiB 100%
  mkfs.ext4 -F "${DISK}1"
  mount "${DISK}1" /mnt
}

install_base_system() {
  log "Installing base system"
  local packages=(base linux linux-firmware networkmanager openssh sudo grub vim git)
  if [[ "$INSTALL_DOCKER" == "true" ]]; then
    packages+=(docker)
  fi
  pacstrap -K /mnt "${packages[@]}"
  genfstab -U /mnt > /mnt/etc/fstab
}

configure_system() {
  log "Configuring system"
  arch-chroot /mnt /bin/bash <<EOF
set -euo pipefail
ln -sf /usr/share/zoneinfo/${TIMEZONE} /etc/localtime
hwclock --systohc
sed -i 's/^#${LOCALE} UTF-8/${LOCALE} UTF-8/' /etc/locale.gen || true
locale-gen
printf 'LANG=${LOCALE}\n' > /etc/locale.conf
printf 'KEYMAP=us\n' > /etc/vconsole.conf
printf '${HOSTNAME}\n' > /etc/hostname
cat > /etc/hosts <<HOSTS
127.0.0.1 localhost
::1 localhost
127.0.1.1 ${HOSTNAME}.localdomain ${HOSTNAME}
HOSTS
echo root:${ROOT_PASSWORD} | chpasswd
useradd -m -G wheel${INSTALL_DOCKER:+,docker} -s /bin/bash ${USER_NAME} || true
echo ${USER_NAME}:${USER_PASSWORD} | chpasswd
sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers
mkinitcpio -P
systemctl enable NetworkManager sshd
if [[ "${INSTALL_DOCKER}" == "true" ]]; then
  systemctl enable docker
fi
EOF
}

install_bootloader_bios() {
  log "Installing GRUB for BIOS"
  arch-chroot /mnt grub-install --target=i386-pc "$DISK"
  arch-chroot /mnt grub-mkconfig -o /boot/grub/grub.cfg
}

finish_message() {
  cat <<EOF

Install complete.
Disk: ${DISK}
Hostname: ${HOSTNAME}
User: ${USER_NAME}
Docker enabled: ${INSTALL_DOCKER}

Next steps:
1. umount -R /mnt
2. reboot
3. remove installation media
EOF
}

main() {
  require_root
  check_environment
  confirm_destructive

  if [[ "$BIOS_MODE" != "true" ]]; then
    echo "This initial script currently implements BIOS/MBR flow only." >&2
    exit 1
  fi

  partition_disk_bios
  install_base_system
  configure_system
  install_bootloader_bios
  finish_message
}

main "$@"
