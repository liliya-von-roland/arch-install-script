#!/usr/bin/env bash

profile_init() {
  PROFILE_PACKAGES=(
    vim
    git
    networkmanager
    openssh
    curl
    wget
    htop
    tmux
    rsync
    ufw
    fail2ban
  )

  PROFILE_SERVICES=(
    NetworkManager
    sshd
    ufw
    fail2ban
  )

  PROFILE_USER_GROUPS=(wheel)
}
