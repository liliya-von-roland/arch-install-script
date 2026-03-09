#!/usr/bin/env bash
set -euo pipefail

# Reusable Arch Linux install script (system install only)
# Supports BIOS/MBR and UEFI/GPT single-disk install flows.
# Use ONLY on disposable/test machines unless you fully understand the disk settings.

DISK="${DISK:-/dev/sda}"
HOSTNAME="${HOSTNAME:-archvm}"
TIMEZONE="${TIMEZONE:-Asia/Shanghai}"
LOCALE="${LOCALE:-en_US.UTF-8}"
ROOT_PASSWORD="${ROOT_PASSWORD:-changeme}"
USER_NAME="${USER_NAME:-doge}"
USER_PASSWORD="${USER_PASSWORD:-changeme}"
INSTALL_DOCKER="${INSTALL_DOCKER:-false}"
BOOT_MODE="${BOOT_MODE:-bios}"
INSTALL_PROFILE="${INSTALL_PROFILE:-minimal}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_PATH="${PROFILE_PATH:-${SCRIPT_DIR}/profiles/${INSTALL_PROFILE}.sh}"
ROOT_PARTITION=""
EFI_PARTITION=""
PROFILE_PACKAGES=()
PROFILE_SERVICES=()
PROFILE_USER_GROUPS=(wheel)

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
  echo "Boot mode: ${BOOT_MODE}"
  echo "Install profile: ${INSTALL_PROFILE}"
  read -r -p "Type YES to continue: " ans
  [[ "$ans" == "YES" ]]
}

check_environment() {
  command -v pacstrap >/dev/null || { echo "Run this from Arch ISO/live environment." >&2; exit 1; }
  command -v parted >/dev/null || { echo "Missing parted." >&2; exit 1; }
  command -v mkfs.ext4 >/dev/null || { echo "Missing mkfs.ext4." >&2; exit 1; }
  [[ -b "$DISK" ]] || { echo "Disk $DISK not found." >&2; exit 1; }
  [[ -f "$PROFILE_PATH" ]] || { echo "Profile file not found: $PROFILE_PATH" >&2; exit 1; }
  case "$BOOT_MODE" in
    bios|uefi) ;;
    *) echo "BOOT_MODE must be either 'bios' or 'uefi'." >&2; exit 1 ;;
  esac
}

load_profile() {
  log "Loading profile ${INSTALL_PROFILE}"
  # shellcheck disable=SC1090
  source "$PROFILE_PATH"
  if declare -F profile_init >/dev/null; then
    profile_init
  fi

  if [[ "$INSTALL_DOCKER" == "true" ]]; then
    PROFILE_PACKAGES+=(docker)
    PROFILE_SERVICES+=(docker)
    PROFILE_USER_GROUPS+=(docker)
  fi

  mapfile -t PROFILE_PACKAGES < <(printf '%s\n' "${PROFILE_PACKAGES[@]}" | awk 'NF && !seen[$0]++')
  mapfile -t PROFILE_SERVICES < <(printf '%s\n' "${PROFILE_SERVICES[@]}" | awk 'NF && !seen[$0]++')
  mapfile -t PROFILE_USER_GROUPS < <(printf '%s\n' "${PROFILE_USER_GROUPS[@]}" | awk 'NF && !seen[$0]++')
}

partition_disk_bios() {
  log "Partitioning ${DISK} for BIOS/MBR"
  umount -R /mnt 2>/dev/null || true
  wipefs -af "$DISK"
  parted -s "$DISK" mklabel msdos
  parted -s "$DISK" mkpart primary ext4 1MiB 100%
  ROOT_PARTITION="${DISK}1"
  mkfs.ext4 -F "$ROOT_PARTITION"
  mount "$ROOT_PARTITION" /mnt
}

partition_disk_uefi() {
  log "Partitioning ${DISK} for UEFI/GPT"
  command -v mkfs.fat >/dev/null || { echo "Missing mkfs.fat (install dosfstools in live env)." >&2; exit 1; }
  umount -R /mnt 2>/dev/null || true
  wipefs -af "$DISK"
  parted -s "$DISK" mklabel gpt
  parted -s "$DISK" mkpart ESP fat32 1MiB 513MiB
  parted -s "$DISK" set 1 esp on
  parted -s "$DISK" mkpart primary ext4 513MiB 100%
  EFI_PARTITION="${DISK}1"
  ROOT_PARTITION="${DISK}2"
  mkfs.fat -F32 "$EFI_PARTITION"
  mkfs.ext4 -F "$ROOT_PARTITION"
  mount "$ROOT_PARTITION" /mnt
  mkdir -p /mnt/boot
  mount "$EFI_PARTITION" /mnt/boot
}

partition_disk() {
  case "$BOOT_MODE" in
    bios) partition_disk_bios ;;
    uefi) partition_disk_uefi ;;
  esac
}

install_base_system() {
  log "Installing base system"
  local packages=(base linux linux-firmware sudo grub)
  if [[ "$BOOT_MODE" == "uefi" ]]; then
    packages+=(efibootmgr)
  fi
  packages+=("${PROFILE_PACKAGES[@]}")
  mapfile -t packages < <(printf '%s\n' "${packages[@]}" | awk 'NF && !seen[$0]++')
  pacstrap -K /mnt "${packages[@]}"
  genfstab -U /mnt > /mnt/etc/fstab
}

configure_system() {
  log "Configuring system"
  local group_csv service_csv
  group_csv="$(IFS=,; echo "${PROFILE_USER_GROUPS[*]}")"
  service_csv="$(IFS=,; echo "${PROFILE_SERVICES[*]}")"

  arch-chroot /mnt /usr/bin/env \
    TIMEZONE="$TIMEZONE" \
    LOCALE="$LOCALE" \
    HOSTNAME="$HOSTNAME" \
    ROOT_PASSWORD="$ROOT_PASSWORD" \
    USER_NAME="$USER_NAME" \
    USER_PASSWORD="$USER_PASSWORD" \
    PROFILE_GROUPS="$group_csv" \
    PROFILE_SERVICES="$service_csv" \
    /bin/bash <<'EOF'
set -euo pipefail
ln -sf "/usr/share/zoneinfo/${TIMEZONE}" /etc/localtime
hwclock --systohc
sed -i "s/^#${LOCALE} UTF-8/${LOCALE} UTF-8/" /etc/locale.gen || true
locale-gen
printf 'LANG=%s\n' "$LOCALE" > /etc/locale.conf
printf 'KEYMAP=us\n' > /etc/vconsole.conf
printf '%s\n' "$HOSTNAME" > /etc/hostname
cat > /etc/hosts <<HOSTS
127.0.0.1 localhost
::1 localhost
127.0.1.1 ${HOSTNAME}.localdomain ${HOSTNAME}
HOSTS
echo "root:${ROOT_PASSWORD}" | chpasswd
if ! id -u "$USER_NAME" >/dev/null 2>&1; then
  useradd -m -G "$PROFILE_GROUPS" -s /bin/bash "$USER_NAME"
fi
echo "${USER_NAME}:${USER_PASSWORD}" | chpasswd
sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers
mkinitcpio -P
IFS=',' read -r -a services <<< "$PROFILE_SERVICES"
for service in "${services[@]}"; do
  [[ -n "$service" ]] || continue
  systemctl enable "$service"
done
EOF
}

install_bootloader_bios() {
  log "Installing GRUB for BIOS"
  arch-chroot /mnt grub-install --target=i386-pc "$DISK"
  arch-chroot /mnt grub-mkconfig -o /boot/grub/grub.cfg
}

install_bootloader_uefi() {
  log "Installing GRUB for UEFI"
  arch-chroot /mnt grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
  arch-chroot /mnt grub-mkconfig -o /boot/grub/grub.cfg
}

install_bootloader() {
  case "$BOOT_MODE" in
    bios) install_bootloader_bios ;;
    uefi) install_bootloader_uefi ;;
  esac
}

finish_message() {
  cat <<EOF

Install complete.
Disk: ${DISK}
Boot mode: ${BOOT_MODE}
Hostname: ${HOSTNAME}
User: ${USER_NAME}
Profile: ${INSTALL_PROFILE}
Docker enabled: ${INSTALL_DOCKER}
Packages added by profile: ${PROFILE_PACKAGES[*]}
Services enabled: ${PROFILE_SERVICES[*]}

Next steps:
1. umount -R /mnt
2. reboot
3. remove installation media
EOF
}

main() {
  require_root
  check_environment
  load_profile
  confirm_destructive
  partition_disk
  install_base_system
  configure_system
  install_bootloader
  finish_message
}

main "$@"
